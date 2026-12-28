import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'dio_client.dart';

/// Client REST API terpadu untuk Backend Next.js + PostgreSQL Docker (`/api/*`).
/// Digunakan bersama oleh aplikasi Flutter Mobile, React Web, dan Game Godot.
class ByteBaseApiService {
  static const String _kLastResolvedApiUrl = 'last_resolved_api_base_url';
  final DioClient dioClient;
  bool _endpointResolved = false;

  ByteBaseApiService(this.dioClient);

  Dio get _dio => dioClient.dio;

  Future<bool> _probeCandidate(Dio probe, String candidate) async {
    try {
      final res = await probe.get<Map<String, dynamic>>('$candidate/health');
      if (res.statusCode == 200 && res.data?['status'] == 'ok') {
        _dio.options.baseUrl = candidate;
        AppConstants.setResolvedApiBaseUrl(candidate);
        _endpointResolved = true;
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kLastResolvedApiUrl, candidate);
        } catch (_) {}
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Menemukan host Next.js Backend yang aktif (USB `adb reverse` 127.0.0.1,
  /// Wi-Fi LAN IP `192.168.1.3`, auto-scan subnet `/24` Wi-Fi, atau Emulator `10.0.2.2`).
  Future<void> ensureReachableEndpoint({bool force = false}) async {
    if (_endpointResolved && !force) return;
    final probe = Dio(
      BaseOptions(
        connectTimeout: const Duration(milliseconds: 1500),
        receiveTimeout: const Duration(milliseconds: 1500),
      ),
    );

    final candidates = <String>[];
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_kLastResolvedApiUrl);
      if (savedUrl != null && savedUrl.isNotEmpty) {
        candidates.add(savedUrl);
      }
    } catch (_) {}
    for (final c in AppConstants.apiBaseUrlCandidates) {
      if (!candidates.contains(c)) candidates.add(c);
    }

    for (final candidate in candidates) {
      if (await _probeCandidate(probe, candidate)) return;
    }

    // Fallback otomatis: pindai subnet Wi-Fi aktif perangkat (mis. 192.168.1.1..254)
    if (!kIsWeb) {
      try {
        final interfaces = await NetworkInterface.list(
          type: InternetAddressType.IPv4,
          includeLoopback: false,
        );
        final prefixes = <String>{};
        for (final iface in interfaces) {
          for (final addr in iface.addresses) {
            final parts = addr.address.split('.');
            if (parts.length == 4 &&
                (parts[0] == '192' || parts[0] == '10' || parts[0] == '172')) {
              prefixes.add('${parts[0]}.${parts[1]}.${parts[2]}');
            }
          }
        }
        final fastProbe = Dio(
          BaseOptions(
            connectTimeout: const Duration(milliseconds: 650),
            receiveTimeout: const Duration(milliseconds: 650),
          ),
        );
        for (final prefix in prefixes) {
          const batchSize = 32;
          for (int start = 1; start <= 254; start += batchSize) {
            final end = (start + batchSize - 1).clamp(1, 254);
            final futures = <Future<String?>>[];
            for (int host = start; host <= end; host++) {
              final url = 'http://$prefix.$host:3005/api';
              if (candidates.contains(url)) continue;
              futures.add(
                fastProbe
                    .get<Map<String, dynamic>>('$url/health')
                    .then(
                      (r) => (r.statusCode == 200 && r.data?['status'] == 'ok')
                          ? url
                          : null,
                    )
                    .catchError((_) => null),
              );
            }
            final results = await Future.wait(futures);
            final found = results.firstWhere(
              (u) => u != null,
              orElse: () => null,
            );
            if (found != null) {
              await _probeCandidate(probe, found);
              return;
            }
          }
        }
      } catch (_) {}
    }
  }

  Future<Map<String, dynamic>> checkHealth() async {
    await ensureReachableEndpoint(force: !_endpointResolved);
    final res = await _dio.get<Map<String, dynamic>>('/health');
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'identifier': identifier, 'password': password},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name,
        'username': username,
        'email': email,
        'password': password,
      },
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchDashboard(
    int userId, {
    bool checkIn = false,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/dashboard',
      queryParameters: {
        'userId': userId,
        if (checkIn) 'checkin': '1',
      },
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchDailyMissions(int userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/missions/daily',
      queryParameters: {'userId': userId},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> completeDailyMission({
    required String missionId,
    required int userId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/missions/$missionId/complete',
      queryParameters: {'userId': userId},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchStreak(
    int userId, {
    bool checkIn = false,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/users/me/streak',
      queryParameters: {
        'userId': userId,
        if (checkIn) 'checkin': '1',
      },
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchNotifications(int userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: {'userId': userId, 'limit': 50},
    );
    return res.data ?? const {};
  }

  Future<void> markNotificationRead({
    required String notificationId,
    required int userId,
  }) async {
    await _dio.patch<Map<String, dynamic>>(
      '/notifications/$notificationId/read',
      queryParameters: {'userId': userId},
    );
  }

  Future<void> markAllNotificationsRead(int userId) async {
    await _dio.post<Map<String, dynamic>>(
      '/notifications/read-all',
      queryParameters: {'userId': userId},
    );
  }

  Future<Map<String, dynamic>> fetchLeaderboard(int userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/leaderboard',
      queryParameters: {'userId': userId},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchLearning(int userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/learning',
      queryParameters: {'userId': userId},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> runLessonQuery({
    required String lessonId,
    required String query,
    required int userId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/lessons/$lessonId/run',
      queryParameters: {'userId': userId},
      data: {'query': query},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> completeLessonRemote({
    required String lessonId,
    required int userId,
    int timeSpentSeconds = 120,
    bool hasExecutedQuery = true,
    bool hasPassedQuiz = true,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/lessons/$lessonId/complete',
      queryParameters: {'userId': userId},
      data: {
        'time_spent_seconds': timeSpentSeconds,
        'has_executed_query': hasExecutedQuery,
        'has_passed_quiz': hasPassedQuiz,
      },
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchSettings(int userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/settings',
      queryParameters: {'userId': userId},
    );
    return res.data ?? const {};
  }

  Future<void> saveSettings({
    required int userId,
    required Map<String, dynamic> payload,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      '/settings',
      data: {...payload, 'userId': userId},
    );
  }

  // ---------------------------------------------------------------------------
  // Godot SQL Battle Endpoints
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> fetchGodotLevels(int userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/game/levels',
      queryParameters: {'userId': userId},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchGodotQuestions({int? levelId}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/game/questions',
      queryParameters: levelId != null ? {'level': levelId} : null,
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchGodotProgress(int userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/game/progress',
      queryParameters: {'userId': userId},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> saveGodotProgress({
    required int userId,
    required List<int> completedLevels,
    required int maxUnlockedLevel,
    int? selectedLevel,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/game/progress',
      data: {
        'user_id': userId,
        'completed_levels': completedLevels,
        'max_unlocked_level': maxUnlockedLevel,
        if (selectedLevel != null) 'selected_level': selectedLevel,
      },
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> resetGodotProgress(int userId) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/game/progress',
      data: {'user_id': userId, 'action': 'reset'},
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> evaluateGodotAnswer({
    required String questionId,
    int? choiceIndex,
    String? query,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/game/evaluate',
      data: {
        'question_id': questionId,
        'choice_index': ?choiceIndex,
        'query': ?query,
      },
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> submitGodotBattleResult({
    required int userId,
    required int levelId,
    required bool won,
    required int totalAsked,
    required int totalCorrect,
    required int totalWrong,
    required int noHintHits,
    required int bestStreak,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/game/battle-result',
      data: {
        'user_id': userId,
        'level_id': levelId,
        'won': won,
        'total_asked': totalAsked,
        'total_correct': totalCorrect,
        'total_wrong': totalWrong,
        'no_hint_hits': noHintHits,
        'best_streak': bestStreak,
        'source': 'mobile',
      },
    );
    return res.data ?? const {};
  }
}
