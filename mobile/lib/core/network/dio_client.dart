import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'secure_token_storage.dart';

/// Bagian 14 & 30: Dio client, interceptor auth, retry, dan Idempotency-Key
class DioClient {
  final Dio dio;
  final SecureTokenStorage tokenStorage;
  bool _isRefreshing = false;

  DioClient({
    required this.tokenStorage,
    Dio? customDio,
  }) : dio = customDio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.apiBaseUrl,
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.getAccessToken();
          final isRealJwt = token != null &&
              token.isNotEmpty &&
              !token.startsWith('jwt_access_') &&
              !token.startsWith('jwt_google_') &&
              token.split('.').length == 3;
          if (isRealJwt) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final storedUserId = await tokenStorage.getUserId();
          int? parsedUserId = int.tryParse(storedUserId ?? '');
          try {
            final prefs = await SharedPreferences.getInstance();
            final prefUid = prefs.getInt('auth_backend_user_id');
            if ((parsedUserId == null || parsedUserId <= 0) &&
                prefUid != null &&
                prefUid > 0) {
              parsedUserId = prefUid;
            }
            final prefUsername = prefs.getString('auth_user_username') ?? '';
            final prefEmail = prefs.getString('auth_user_email') ?? '';
            final identifier = prefUsername.trim().isNotEmpty
                ? prefUsername.trim()
                : prefEmail.trim();
            if (identifier.isNotEmpty) {
              options.headers['X-User-Identifier'] = identifier;
            }
          } catch (_) {}
          options.headers['X-User-Id'] =
              (parsedUserId != null && parsedUserId > 0)
                  ? '$parsedUserId'
                  : '${AppConstants.defaultBackendUserId}';
          // Add Idempotency-Key for POST requests that award XP (Section 30)
          if (options.method.toUpperCase() == 'POST' &&
              !options.headers.containsKey('Idempotency-Key')) {
            options.headers['Idempotency-Key'] =
                'idem_${DateTime.now().microsecondsSinceEpoch}';
          }
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          // AC-02 & Bagian 36: Refresh token otomatis sekali saat 401
          if (error.response?.statusCode == 401 &&
              !_isRefreshing &&
              !error.requestOptions.path.contains('/auth/refresh') &&
              !error.requestOptions.path.contains('/auth/login')) {
            _isRefreshing = true;
            try {
              final refreshToken = await tokenStorage.getRefreshToken();
              if (refreshToken != null) {
                final refreshRes = await dio.post(
                  '/auth/refresh',
                  data: {'refresh_token': refreshToken},
                );
                final data = refreshRes.data['data'] as Map<String, dynamic>?;
                if (data != null && data['access_token'] != null) {
                  final newAccess = data['access_token'] as String;
                  final newRefresh =
                      (data['refresh_token'] as String?) ?? refreshToken;
                  final userId = await tokenStorage.getUserId() ?? '';
                  await tokenStorage.saveTokens(
                    accessToken: newAccess,
                    refreshToken: newRefresh,
                    userId: userId,
                  );
                  error.requestOptions.headers['Authorization'] =
                      'Bearer $newAccess';
                  _isRefreshing = false;
                  final retryResponse = await dio.fetch(error.requestOptions);
                  return handler.resolve(retryResponse);
                }
              }
            } catch (_) {
              await tokenStorage.clearTokens();
            } finally {
              _isRefreshing = false;
            }
          }
          handler.next(error);
        },
      ),
    );
  }
}

