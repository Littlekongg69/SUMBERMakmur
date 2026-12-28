import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/bytebase_api_service.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/secure_token_storage.dart';
import '../../core/utils/sql_sandbox_engine.dart';
import 'app_models.dart';
import 'seed_data.dart';

class AppState {
  final bool isInitialized;
  final bool isAuthenticated;
  final int backendUserId;
  final bool isBackendConnected;
  final int? remoteAccuracyPercent;
  final List<LeaderboardEntryModel> remoteLeaderboard;
  final UserProfileModel user;
  final List<LearningPathModel> paths;
  final List<SqlChallengeModel> challenges;
  final List<DailyMissionModel> dailyMissions;
  final List<AchievementModel> achievements;
  final List<AppNotificationModel> notifications;
  final List<XpTransactionModel> xpTransactions;
  final List<AnalyticsEventModel> analyticsEvents;
  final Set<String> cachedLessonIds;
  final String lastAccessedLessonId;
  final ScreenSimulatedState simulatedState;
  final int failedLoginAttempts;
  final DateTime? loginLockoutUntil;
  final bool soundEnabled;
  final bool fcmPermissionRequested;
  final bool fcmEnabled;

  const AppState({
    this.isInitialized = false,
    this.isAuthenticated = false,
    this.backendUserId = AppConstants.defaultBackendUserId,
    this.isBackendConnected = false,
    this.remoteAccuracyPercent,
    this.remoteLeaderboard = const [],
    required this.user,
    required this.paths,
    required this.challenges,
    required this.dailyMissions,
    required this.achievements,
    required this.notifications,
    required this.xpTransactions,
    required this.analyticsEvents,
    this.cachedLessonIds = const {'les-1', 'les-2', 'les-3', 'les-4', 'les-5'},
    this.lastAccessedLessonId = 'les-5',
    this.simulatedState = ScreenSimulatedState.normal,
    this.failedLoginAttempts = 0,
    this.loginLockoutUntil,
    this.soundEnabled = true,
    this.fcmPermissionRequested = false,
    this.fcmEnabled = false,
  });

  AppStrings get strings => AppStrings(user.language);

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  LearningPathModel get activePath {
    return paths.firstWhere(
      (p) => p.id == user.recommendedPathId,
      orElse: () => paths.first,
    );
  }

  LessonModel? findLessonById(String lessonId) {
    for (final p in paths) {
      for (final m in p.modules) {
        for (final l in m.lessons) {
          if (l.id == lessonId) return l;
        }
      }
    }
    return null;
  }

  LessonModel get continueLearningLesson {
    final last = findLessonById(lastAccessedLessonId);
    if (last != null && last.status != 'completed') return last;
    for (final m in activePath.modules) {
      for (final l in m.lessons) {
        if (l.status == 'in_progress' || l.status == 'available') {
          return l;
        }
      }
    }
    return activePath.modules.first.lessons.first;
  }

  SqlChallengeModel get recommendedChallenge {
    return challenges.firstWhere(
      (c) => !c.isCompleted,
      orElse: () => challenges.first,
    );
  }

  int get totalCompletedModules =>
      paths.fold(0, (sum, p) => sum + p.completedModules);

  int get totalModulesCount =>
      paths.fold(0, (sum, p) => sum + p.modules.length);

  List<ModuleModel> get allModules {
    final list = paths.expand((p) => p.modules).toList();
    list.sort((a, b) => a.position.compareTo(b.position));
    return list;
  }

  int get totalCompletedLessons =>
      paths.fold(0, (sum, p) => sum + p.completedLessons);

  int get totalLessonsCount =>
      paths.fold(0, (sum, p) => sum + p.totalLessons);

  int get totalCompletedChallenges =>
      challenges.where((c) => c.isCompleted).length;

  int get completedDailyMissionsCount =>
      dailyMissions.where((m) => m.status == 'completed').length;

  int get unlockedBadgesCount =>
      achievements.where((a) => a.isUnlocked).length;

  int get accuracyPercent => remoteAccuracyPercent ?? 88;

  bool isPathLocked(LearningPathModel path) {
    if (path.unlockedByOnboarding) return false;
    if (path.prerequisitePathId == null) return false;
    final prereq = paths.firstWhere(
      (p) => p.id == path.prerequisitePathId,
      orElse: () => paths.first,
    );
    return prereq.progressPercent < 100;
  }

  AppState copyWith({
    bool? isInitialized,
    bool? isAuthenticated,
    int? backendUserId,
    bool? isBackendConnected,
    int? remoteAccuracyPercent,
    List<LeaderboardEntryModel>? remoteLeaderboard,
    UserProfileModel? user,
    List<LearningPathModel>? paths,
    List<SqlChallengeModel>? challenges,
    List<DailyMissionModel>? dailyMissions,
    List<AchievementModel>? achievements,
    List<AppNotificationModel>? notifications,
    List<XpTransactionModel>? xpTransactions,
    List<AnalyticsEventModel>? analyticsEvents,
    Set<String>? cachedLessonIds,
    String? lastAccessedLessonId,
    ScreenSimulatedState? simulatedState,
    int? failedLoginAttempts,
    DateTime? loginLockoutUntil,
    bool clearLockout = false,
    bool? soundEnabled,
    bool? fcmPermissionRequested,
    bool? fcmEnabled,
  }) {
    return AppState(
      isInitialized: isInitialized ?? this.isInitialized,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      backendUserId: backendUserId ?? this.backendUserId,
      isBackendConnected: isBackendConnected ?? this.isBackendConnected,
      remoteAccuracyPercent:
          remoteAccuracyPercent ?? this.remoteAccuracyPercent,
      remoteLeaderboard: remoteLeaderboard ?? this.remoteLeaderboard,
      user: user ?? this.user,
      paths: paths ?? this.paths,
      challenges: challenges ?? this.challenges,
      dailyMissions: dailyMissions ?? this.dailyMissions,
      achievements: achievements ?? this.achievements,
      notifications: notifications ?? this.notifications,
      xpTransactions: xpTransactions ?? this.xpTransactions,
      analyticsEvents: analyticsEvents ?? this.analyticsEvents,
      cachedLessonIds: cachedLessonIds ?? this.cachedLessonIds,
      lastAccessedLessonId: lastAccessedLessonId ?? this.lastAccessedLessonId,
      simulatedState: simulatedState ?? this.simulatedState,
      failedLoginAttempts: failedLoginAttempts ?? this.failedLoginAttempts,
      loginLockoutUntil:
          clearLockout ? null : (loginLockoutUntil ?? this.loginLockoutUntil),
      soundEnabled: soundEnabled ?? this.soundEnabled,
      fcmPermissionRequested:
          fcmPermissionRequested ?? this.fcmPermissionRequested,
      fcmEnabled: fcmEnabled ?? this.fcmEnabled,
    );
  }
}

final secureTokenStorageProvider = Provider<SecureTokenStorage>((ref) {
  return SecureTokenStorage();
});

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(tokenStorage: ref.watch(secureTokenStorageProvider));
});

final byteBaseApiServiceProvider = Provider<ByteBaseApiService>((ref) {
  return ByteBaseApiService(ref.watch(dioClientProvider));
});

class SavedAuthSession {
  final int backendUserId;
  final String fullName;
  final String username;
  final String email;
  final String? avatarUrl;
  final int totalXp;
  final int currentStreak;
  final int longestStreak;
  final List<bool> weekActiveDays;
  final DateTime? lastActivityDate;
  final int rankGlobal;
  final bool emailVerified;
  final bool hasCompletedOnboarding;

  const SavedAuthSession({
    required this.backendUserId,
    required this.fullName,
    required this.username,
    required this.email,
    this.avatarUrl,
    required this.totalXp,
    required this.currentStreak,
    required this.longestStreak,
    this.weekActiveDays = const [false, false, false, false, false, false, false],
    this.lastActivityDate,
    required this.rankGlobal,
    required this.emailVerified,
    required this.hasCompletedOnboarding,
  });
}

final savedAuthSessionProvider = Provider<SavedAuthSession?>((ref) => null);

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);

class AppStateNotifier extends Notifier<AppState> {
  static const _kAuthIsAuthenticated = 'auth_is_authenticated';
  static const _kAuthBackendUserId = 'auth_backend_user_id';
  static const _kAuthFullName = 'auth_user_full_name';
  static const _kAuthUsername = 'auth_user_username';
  static const _kAuthEmail = 'auth_user_email';
  static const _kAuthTotalXp = 'auth_user_total_xp';
  static const _kAuthCurrentStreak = 'auth_user_current_streak';
  static const _kAuthLongestStreak = 'auth_user_longest_streak';
  static const _kAuthWeekActiveDays = 'auth_user_week_active_days';
  static const _kAuthLastActivityDate = 'auth_user_last_activity_date';
  static const _kAuthRankGlobal = 'auth_user_rank_global';
  static const _kAuthEmailVerified = 'auth_user_email_verified';
  static const _kAuthOnboarding = 'auth_user_onboarding';

  static String _avatarStorageKey(int userId) => 'auth_user_avatar_$userId';

  UserProfileModel get currentUser => state.user;

  static Future<SavedAuthSession?> loadPersistedSession(
    SharedPreferences prefs,
  ) async {
    final isAuth = prefs.getBool(_kAuthIsAuthenticated) ?? false;
    if (!isAuth) return null;
    final uid = prefs.getInt(_kAuthBackendUserId) ?? AppConstants.defaultBackendUserId;
    final email = prefs.getString(_kAuthEmail) ?? '';
    final username = prefs.getString(_kAuthUsername) ?? '';
    final fullName = prefs.getString(_kAuthFullName) ?? '';
    final avatarPath = prefs.getString(_avatarStorageKey(uid));
    final rawWeek = prefs.getStringList(_kAuthWeekActiveDays);
    final parsedWeek = (rawWeek != null && rawWeek.length == 7)
        ? rawWeek.map((v) => v == '1' || v == 'true').toList()
        : const <bool>[false, false, false, false, false, false, false];
    final rawLastDate = prefs.getString(_kAuthLastActivityDate);
    return SavedAuthSession(
      backendUserId: uid,
      fullName: fullName.isNotEmpty
          ? fullName
          : _fallbackNameFromIdentifier(username.isNotEmpty ? username : email),
      username: username,
      email: email,
      avatarUrl: (avatarPath != null && avatarPath.isNotEmpty) ? avatarPath : null,
      totalXp: prefs.getInt(_kAuthTotalXp) ?? 0,
      currentStreak: prefs.getInt(_kAuthCurrentStreak) ?? 0,
      longestStreak: prefs.getInt(_kAuthLongestStreak) ?? 0,
      weekActiveDays: parsedWeek,
      lastActivityDate: rawLastDate != null ? DateTime.tryParse(rawLastDate) : null,
      rankGlobal: prefs.getInt(_kAuthRankGlobal) ?? 0,
      emailVerified: prefs.getBool(_kAuthEmailVerified) ?? true,
      hasCompletedOnboarding: prefs.getBool(_kAuthOnboarding) ?? true,
    );
  }

  static int _lessonStatusRank(String? status) {
    switch (status) {
      case 'completed':
        return 3;
      case 'in_progress':
        return 2;
      case 'available':
        return 1;
      case 'locked':
      default:
        return 0;
    }
  }

  static String _mergeLessonStatus(String localStatus, String? remoteStatus) {
    if (remoteStatus == null || remoteStatus.isEmpty) return localStatus;
    return _lessonStatusRank(remoteStatus) >= _lessonStatusRank(localStatus)
        ? remoteStatus
        : localStatus;
  }

  static String _pickNonEmpty(List<String?> candidates, String fallback) {
    for (final c in candidates) {
      final trimmed = c?.trim() ?? '';
      if (trimmed.isNotEmpty) return trimmed;
    }
    return fallback;
  }

  static String _fallbackNameFromIdentifier(String identifier) {
    final clean = identifier.trim().replaceFirst('@', '');
    if (clean.isEmpty) return 'Pengguna';
    final base = clean.contains('@') ? clean.split('@').first : clean;
    final normalized = base.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    if (normalized.isEmpty) return 'Pengguna';
    return normalized
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Future<void> _persistAuthSession({
    required int backendUserId,
    required UserProfileModel user,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kAuthIsAuthenticated, true);
      await prefs.setInt(_kAuthBackendUserId, backendUserId);
      await prefs.setString(_kAuthFullName, user.fullName);
      await prefs.setString(_kAuthUsername, user.username);
      await prefs.setString(_kAuthEmail, user.email);
      await prefs.setInt(_kAuthTotalXp, user.totalXp);
      await prefs.setInt(_kAuthCurrentStreak, user.currentStreak);
      await prefs.setInt(_kAuthLongestStreak, user.longestStreak);
      await prefs.setStringList(
        _kAuthWeekActiveDays,
        user.weekActiveDays.map((b) => b ? '1' : '0').toList(),
      );
      if (user.lastActivityDate != null) {
        await prefs.setString(
          _kAuthLastActivityDate,
          user.lastActivityDate!.toIso8601String(),
        );
      }
      await prefs.setInt(_kAuthRankGlobal, user.rankGlobal);
      await prefs.setBool(_kAuthEmailVerified, user.emailVerified);
      await prefs.setBool(_kAuthOnboarding, user.hasCompletedOnboarding);
      if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
        await prefs.setString(_avatarStorageKey(backendUserId), user.avatarUrl!);
      }
    } catch (_) {}
  }

  Future<void> updateAvatarPhoto(String? path) async {
    final cleanPath = (path != null && path.trim().isNotEmpty) ? path.trim() : null;
    state = state.copyWith(
      user: cleanPath == null
          ? state.user.copyWith(clearAvatarUrl: true)
          : state.user.copyWith(avatarUrl: cleanPath),
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _avatarStorageKey(state.backendUserId);
      if (cleanPath == null) {
        await prefs.remove(key);
      } else {
        await prefs.setString(key, cleanPath);
      }
    } catch (_) {}
  }

  Future<String?> _loadUserAvatar(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_avatarStorageKey(userId));
      return (saved != null && saved.isNotEmpty) ? saved : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _clearPersistedAuthSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kAuthIsAuthenticated);
      await prefs.remove(_kAuthBackendUserId);
      await prefs.remove(_kAuthFullName);
      await prefs.remove(_kAuthUsername);
      await prefs.remove(_kAuthEmail);
      await prefs.remove(_kAuthTotalXp);
      await prefs.remove(_kAuthCurrentStreak);
      await prefs.remove(_kAuthLongestStreak);
      await prefs.remove(_kAuthWeekActiveDays);
      await prefs.remove(_kAuthLastActivityDate);
      await prefs.remove(_kAuthRankGlobal);
      await prefs.remove(_kAuthEmailVerified);
      await prefs.remove(_kAuthOnboarding);
    } catch (_) {}
  }

  static String _learningProgressKey(int userId) =>
      'learning_progress_user_$userId';

  static List<LearningPathModel> _buildFreshPaths() {
    return SeedData.buildInitialPaths().map((path) {
      final freshModules = path.modules.map((mod) {
        final freshLessons = mod.lessons.map((les) {
          return les.copyWith(
            status: 'available',
            hasExecutedQuery: false,
            hasPassedQuiz: false,
            quizAttempts: 0,
          );
        }).toList();
        return mod.copyWith(lessons: freshLessons);
      }).toList();
      return path.copyWith(modules: freshModules);
    }).toList();
  }

  Future<void> _saveUserLearningProgress(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final progressMap = <String, dynamic>{
        '_lastAccessedLessonId': state.lastAccessedLessonId,
      };
      for (final p in state.paths) {
        for (final m in p.modules) {
          for (final l in m.lessons) {
            if (l.status != 'available' ||
                l.hasExecutedQuery ||
                l.hasPassedQuiz ||
                l.quizAttempts > 0) {
              progressMap[l.id] = {
                'status': l.status,
                'hasExecutedQuery': l.hasExecutedQuery,
                'hasPassedQuiz': l.hasPassedQuiz,
                'quizAttempts': l.quizAttempts,
              };
            }
          }
        }
      }
      await prefs.setString(
        _learningProgressKey(userId),
        jsonEncode(progressMap),
      );
    } catch (_) {}
  }

  Future<({List<LearningPathModel> paths, String lastLessonId})>
      _loadUserLearningProgress(int userId) async {
    final fresh = _buildFreshPaths();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_learningProgressKey(userId));
      if (raw == null || raw.isEmpty) {
        return (paths: fresh, lastLessonId: 'les-1');
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final lastId = (decoded['_lastAccessedLessonId'] as String?) ?? 'les-1';
      final merged = fresh.map((path) {
        final modules = path.modules.map((mod) {
          final lessons = mod.lessons.map((les) {
            final saved = decoded[les.id] as Map<String, dynamic>?;
            if (saved == null) return les;
            return les.copyWith(
              status: (saved['status'] as String?) ?? les.status,
              hasExecutedQuery: saved['hasExecutedQuery'] == true,
              hasPassedQuiz: saved['hasPassedQuiz'] == true,
              quizAttempts: (saved['quizAttempts'] as num?)?.toInt() ?? 0,
            );
          }).toList();
          return mod.copyWith(lessons: lessons);
        }).toList();
        return path.copyWith(modules: modules);
      }).toList();
      return (paths: merged, lastLessonId: lastId);
    } catch (_) {
      return (paths: fresh, lastLessonId: 'les-1');
    }
  }

  final Set<String> _takenEmails = {
    'rani@mail.com',
    'dimas@mail.com',
    'suspended@mail.com',
  };
  final Set<String> _takenUsernames = {
    'rani_sql',
    'dimas_se',
    'budi_data',
    'sari_dev',
  };

  @override
  AppState build() {
    final savedSession = ref.read(savedAuthSessionProvider);
    final initialUser = UserProfileModel(
      id: savedSession != null ? '${savedSession.backendUserId}' : 'usr-rani-001',
      email: savedSession?.email ?? 'rani@mail.com',
      username: savedSession?.username ?? 'rani_sql',
      fullName: savedSession?.fullName ?? 'Rani Putri',
      avatarUrl: savedSession?.avatarUrl,
      emailVerified: savedSession?.emailVerified ?? true,
      totalXp: savedSession?.totalXp ?? 840,
      currentStreak: savedSession?.currentStreak ?? 5,
      longestStreak: savedSession?.longestStreak ?? 9,
      weekActiveDays: savedSession != null
          ? savedSession.weekActiveDays
          : const [true, true, true, true, true, false, false],
      rankGlobal: savedSession?.rankGlobal ?? 12,
      hasCompletedOnboarding: savedSession?.hasCompletedOnboarding ?? true,
      recommendedPathId: 'path-beginner',
      dailyGoalMinutes: 15,
      reminderTime: '19:00',
      lastActivityDate: savedSession != null
          ? savedSession.lastActivityDate
          : DateTime.now().subtract(const Duration(days: 1)),
    );

    final initialState = AppState(
      isInitialized: true,
      isAuthenticated: savedSession != null,
      backendUserId: savedSession?.backendUserId ?? AppConstants.defaultBackendUserId,
      user: initialUser,
      paths: savedSession != null
          ? _buildFreshPaths()
          : SeedData.buildInitialPaths(),
      lastAccessedLessonId: savedSession != null ? 'les-1' : 'les-5',
      challenges: SeedData.buildInitialChallenges(),
      dailyMissions: SeedData.buildInitialMissions(),
      achievements: SeedData.buildInitialAchievements(),
      notifications: SeedData.buildInitialNotifications(),
      xpTransactions: [
        XpTransactionModel(
          id: 'xp-init-1',
          sourceType: 'lesson',
          sourceId: 'les-1',
          amount: 20,
          idempotencyKey: 'lesson_les-1',
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
        ),
        XpTransactionModel(
          id: 'xp-init-2',
          sourceType: 'challenge',
          sourceId: 'chal-2',
          amount: 20,
          idempotencyKey: 'challenge_chal-2',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ],
      analyticsEvents: const [],
    );

    _loadCachedData();
    if (savedSession != null) {
      Future.microtask(() async {
        final local = await _loadUserLearningProgress(savedSession.backendUserId);
        state = state.copyWith(
          paths: local.paths,
          lastAccessedLessonId: local.lastLessonId,
        );
        _recordValidLearningActivity();
        await _persistAuthSession(
          backendUserId: savedSession.backendUserId,
          user: state.user,
        );
        await syncFromBackend();
      });
    }
    return initialState;
  }

  Future<void> syncFromBackend() async {
    try {
      final storage = ref.read(secureTokenStorageProvider);
      final savedUid = int.tryParse(await storage.getUserId() ?? '');
      final uid = (savedUid != null && savedUid > 0)
          ? savedUid
          : state.backendUserId;

      final api = ref.read(byteBaseApiServiceProvider);
      await api.ensureReachableEndpoint(force: !state.isBackendConnected);
      final shouldCheckIn = state.isAuthenticated;
      final results = await Future.wait([
        api.fetchDashboard(uid, checkIn: shouldCheckIn),
        api.fetchLeaderboard(uid),
        api.fetchSettings(uid),
        api.fetchDailyMissions(uid).catchError((_) => const <String, dynamic>{}),
        api.fetchStreak(uid, checkIn: shouldCheckIn).catchError((_) => const <String, dynamic>{}),
        api.fetchNotifications(uid).catchError((_) => const <String, dynamic>{}),
        api.fetchLearning(uid).catchError((_) => const <String, dynamic>{}),
      ]);

      final dash = results[0];
      final lb = results[1];
      final settings = results[2];
      final missionsPayload = results[3];
      final streakPayload = results[4];
      final notifPayload = results[5];
      final learningPayload = results[6];

      final dashUser = dash['user'] as Map<String, dynamic>?;
      final resolvedRemoteUid = (dashUser?['id'] as num?)?.toInt();
      final effectiveUid =
          (resolvedRemoteUid != null && resolvedRemoteUid > 0)
              ? resolvedRemoteUid
              : uid;
      if (effectiveUid != uid) {
        final existingAccess = await storage.getAccessToken();
        final existingRefresh = await storage.getRefreshToken();
        await storage.saveTokens(
          accessToken: existingAccess ?? 'jwt_access_$effectiveUid',
          refreshToken: existingRefresh ?? 'opaque_refresh_$effectiveUid',
          userId: '$effectiveUid',
        );
      }
      final dashStats = dash['statistics'] as Map<String, dynamic>?;
      final dashLbCurrent =
          (dash['leaderboard'] as Map<String, dynamic>?)?['currentUser']
              as Map<String, dynamic>?;
      final profile = settings['profile'] as Map<String, dynamic>?;
      final notifications = settings['notifications'] as Map<String, dynamic>?;
      final streakData = streakPayload['data'] as Map<String, dynamic>?;

      final weeklyDaysFromStreak = (streakData?['week_days'] as List<dynamic>?)
          ?.map((d) => (d as Map<String, dynamic>)['completed'] == true)
          .toList();
      final weeklyDaysFromDash =
          ((dash['weeklyActivity'] as Map<String, dynamic>?)?['days']
                  as List<dynamic>?)
              ?.map((d) => (d as Map<String, dynamic>)['completed'] == true)
              .toList();
      final weeklyDays =
          (weeklyDaysFromStreak != null && weeklyDaysFromStreak.length == 7)
              ? weeklyDaysFromStreak
              : weeklyDaysFromDash;

      final rawMissions =
          (missionsPayload['data'] as List<dynamic>?) ??
          (dash['dailyMissions'] as List<dynamic>?) ??
          const [];
      final parsedMissions = rawMissions.isNotEmpty
          ? rawMissions.map((item) {
              final m = item as Map<String, dynamic>;
              final req = m['requirement'] as Map<String, dynamic>?;
              final reqType = (req?['type'] as String?) ??
                  (m['requirement_type'] as String?) ??
                  _inferMissionReqType(m['mission_id'] as String? ?? '');
              final targetVal = (req?['target'] as num?)?.toInt() ??
                  (m['target'] as num?)?.toInt() ??
                  1;
              final rawDiff = (m['difficulty'] as String? ?? '').toLowerCase();
              final difficultyLabel = rawDiff == 'easy'
                  ? 'Mudah'
                  : rawDiff == 'medium'
                      ? 'Sedang'
                      : rawDiff == 'hard'
                          ? 'Sulit'
                          : 'Harian';
              final statusStr = (m['status'] as String?) ?? 'available';
              final expires = DateTime.tryParse(
                    (m['expires_at'] as String?) ?? '',
                  ) ??
                  DateTime.now().add(const Duration(hours: 12));
              return DailyMissionModel(
                id: '${m['id'] ?? m['mission_id'] ?? ''}',
                title: (m['title'] as String?) ?? 'Misi Harian',
                description: (m['description'] as String?) ?? '',
                requirementType: reqType,
                target: targetVal,
                progress: (m['progress'] as num?)?.toInt() ?? 0,
                xpReward: (m['xp_reward'] as num?)?.toInt() ?? 25,
                difficulty: difficultyLabel,
                status: statusStr,
                expiresAt: expires,
                xpAwarded: statusStr == 'completed',
              );
            }).toList()
          : null;

      final rawUsers = (lb['users'] as List<dynamic>?) ?? const [];
      final parsedLeaderboard = rawUsers.map((item) {
        final m = item as Map<String, dynamic>;
        final entryUid = (m['userId'] as num?)?.toInt() ?? 0;
        final rawUsername = (m['username'] as String? ?? '').replaceFirst('@', '');
        return LeaderboardEntryModel(
          rank: (m['rank'] as num?)?.toInt() ?? 0,
          userId: '$entryUid',
          username: rawUsername,
          fullName: (m['name'] as String?) ?? 'Learner',
          level: (m['level'] as num?)?.toInt() ?? 1,
          xp: (m['xp'] as num?)?.toInt() ?? 0,
          isCurrentUser: entryUid == uid,
        );
      }).toList();

      final lastActDate = DateTime.tryParse(
        (streakData?['last_activity_date'] as String?) ?? '',
      );

      final updatedUser = state.user.copyWith(
        id: '$effectiveUid',
        fullName: _pickNonEmpty(
          [
            profile?['name'] as String?,
            dashUser?['name'] as String?,
          ],
          state.user.fullName,
        ),
        username: _pickNonEmpty(
          [
            profile?['username'] as String?,
            dashUser?['username'] as String?,
          ],
          state.user.username,
        ),
        email: _pickNonEmpty(
          [
            profile?['email'] as String?,
            dashUser?['email'] as String?,
          ],
          state.user.email,
        ),
        totalXp: (dashUser?['xp'] as num?)?.toInt() ?? state.user.totalXp,
        currentStreak:
            (streakData?['current_streak'] as num?)?.toInt() ??
                (dashUser?['streak'] as num?)?.toInt() ??
                state.user.currentStreak,
        longestStreak:
            (streakData?['longest_streak'] as num?)?.toInt() ??
                (dashUser?['longestStreak'] as num?)?.toInt() ??
                state.user.longestStreak,
        lastActivityDate: lastActDate ?? state.user.lastActivityDate,
        timezone: (streakData?['timezone'] as String?) ?? state.user.timezone,
        rankGlobal:
            (dashLbCurrent?['rank'] as num?)?.toInt() ?? state.user.rankGlobal,
        weekActiveDays: (weeklyDays != null && weeklyDays.length == 7)
            ? weeklyDays
            : state.user.weekActiveDays,
        reminderTime:
            (settings['reminderTime'] as String?) ?? state.user.reminderTime,
        hideFromLeaderboard:
            (notifications?['hideLeaderboard'] as bool?) ??
                state.user.hideFromLeaderboard,
      );

      final rawNotifs = (notifPayload['data'] as List<dynamic>?) ?? const [];
      final parsedNotifications = rawNotifs.isNotEmpty
          ? rawNotifs.map((item) {
              final n = item as Map<String, dynamic>;
              final type = (n['type'] as String?) ?? 'daily_mission';
              final deepLink = type == 'level_up'
                  ? '/profile'
                  : type == 'achievement_unlocked'
                      ? '/achievements'
                      : '/missions';
              return AppNotificationModel(
                id: '${n['id'] ?? ''}',
                type: type,
                title: (n['title'] as String?) ?? 'Notifikasi',
                body: (n['body'] as String?) ?? '',
                createdAt: DateTime.tryParse(
                      (n['created_at'] as String?) ?? '',
                    ) ??
                    DateTime.now(),
                isRead: n['is_read'] == true,
                deepLink: deepLink,
              );
            }).toList()
          : null;

      final rawModules = (learningPayload['modules'] as List<dynamic>?) ?? const [];
      List<LearningPathModel>? syncedPaths;
      final unsyncedCompletedLessons = <LessonModel>[];
      if (rawModules.isNotEmpty) {
        final remoteModById = <String, Map<String, dynamic>>{};
        final remoteLessonById = <String, Map<String, dynamic>>{};
        for (final rm in rawModules) {
          final mMap = rm as Map<String, dynamic>;
          final mid = mMap['moduleId'] as String?;
          if (mid != null && mid.isNotEmpty) {
            remoteModById[mid] = mMap;
          }
          final items = (mMap['lessonItems'] as List<dynamic>?) ?? const [];
          for (final li in items) {
            final lMap = li as Map<String, dynamic>;
            final lid = lMap['id'] as String?;
            if (lid != null && lid.isNotEmpty) {
              remoteLessonById[lid] = lMap;
            }
          }
        }

        syncedPaths = state.paths.map((path) {
          final updatedModules = path.modules.map((mod) {
            final rm = remoteModById[mod.id];
            final updatedLessons = mod.lessons.map((les) {
              final rl = remoteLessonById[les.id];
              if (rl == null) return les;
              final remoteStatus = rl['status'] as String?;
              if (les.status == 'completed' && remoteStatus != 'completed') {
                unsyncedCompletedLessons.add(les);
              }
              final mergedStatus = _mergeLessonStatus(les.status, remoteStatus);
              final rawCodes = rl['code_examples'] as List<dynamic>?;
              return les.copyWith(
                title: (rl['title'] as String?) ?? les.title,
                description: (rl['description'] as String?) ?? les.description,
                contentMarkdown:
                    (rl['content_markdown'] as String?) ?? les.contentMarkdown,
                codeExamples: rawCodes != null && rawCodes.isNotEmpty
                    ? rawCodes.map((e) => '$e').toList()
                    : les.codeExamples,
                practicePrompt:
                    (rl['practice_prompt'] as String?)?.isNotEmpty == true
                        ? rl['practice_prompt'] as String
                        : les.practicePrompt,
                starterQuery:
                    (rl['starter_query'] as String?)?.isNotEmpty == true
                        ? rl['starter_query'] as String
                        : les.starterQuery,
                estimatedMinutes:
                    (rl['estimated_minutes'] as num?)?.toInt() ??
                        les.estimatedMinutes,
                xpReward: (rl['xp_reward'] as num?)?.toInt() ?? les.xpReward,
                status: mergedStatus,
                hasExecutedQuery: rl['has_executed_query'] == true ||
                    les.hasExecutedQuery ||
                    mergedStatus == 'completed',
                hasPassedQuiz: rl['has_passed_quiz'] == true ||
                    les.hasPassedQuiz ||
                    mergedStatus == 'completed',
              );
            }).toList();
            return mod.copyWith(
              title: (rm?['title'] as String?) ?? mod.title,
              description: (rm?['description'] as String?) ?? mod.description,
              lessons: updatedLessons,
            );
          }).toList();
          return path.copyWith(modules: updatedModules);
        }).toList();
      }

      int? backfilledTotalXp;
      if (unsyncedCompletedLessons.isNotEmpty) {
        for (final les in unsyncedCompletedLessons) {
          try {
            final completeRes = await api.completeLessonRemote(
              lessonId: les.id,
              userId: effectiveUid,
              timeSpentSeconds: les.estimatedMinutes * 60,
              hasExecutedQuery: true,
              hasPassedQuiz: true,
            );
            final dataMap = completeRes['data'] as Map<String, dynamic>?;
            final remoteXp = (dataMap?['total_xp'] as num?)?.toInt();
            if (remoteXp != null) {
              backfilledTotalXp = remoteXp;
            }
          } catch (_) {}
        }
      }

      final remoteDashXp = (dashUser?['xp'] as num?)?.toInt();
      final effectiveTotalXp = backfilledTotalXp != null
          ? (backfilledTotalXp > state.user.totalXp
              ? backfilledTotalXp
              : state.user.totalXp)
          : (remoteDashXp != null
              ? (unsyncedCompletedLessons.isNotEmpty &&
                      state.user.totalXp > remoteDashXp
                  ? state.user.totalXp
                  : remoteDashXp)
              : state.user.totalXp);
      final finalUser = updatedUser.copyWith(totalXp: effectiveTotalXp);

      state = state.copyWith(
        backendUserId: effectiveUid,
        isBackendConnected: true,
        remoteAccuracyPercent: (dashStats?['accuracy'] as num?)?.toInt(),
        user: finalUser,
        paths: syncedPaths ?? state.paths,
        dailyMissions: parsedMissions ?? state.dailyMissions,
        notifications: parsedNotifications ?? state.notifications,
        remoteLeaderboard: parsedLeaderboard,
      );
      if (state.isAuthenticated) {
        await _persistAuthSession(backendUserId: effectiveUid, user: finalUser);
        await _saveUserLearningProgress(effectiveUid);
      }
    } catch (_) {
      // Tetap gunakan state/cache lokal saat backend Docker offline atau saat unit test
    }
  }

  Future<void> _pushSettingsToBackend() async {
    try {
      final api = ref.read(byteBaseApiServiceProvider);
      await api.saveSettings(
        userId: state.backendUserId,
        payload: {
          'profile': {
            'name': state.user.fullName,
            'username': state.user.username,
            'email': state.user.email,
            'timezone': state.user.timezone,
            'bio': '',
          },
          'theme': state.user.themeMode,
          'language': state.user.language == 'id' ? 'Indonesia' : 'English',
          'reminderTime': state.user.reminderTime,
          'notifications': {
            'levelUp': true,
            'dailyChallenge': true,
            'community': true,
            'newsletter': false,
            'hideLeaderboard': state.user.hideFromLeaderboard,
          },
        },
      );
    } catch (_) {}
  }

  Future<void> _loadCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedLessons = prefs.getStringList('cached_lesson_ids');
      if (cachedLessons != null && cachedLessons.isNotEmpty) {
        state = state.copyWith(cachedLessonIds: cachedLessons.toSet());
      }
    } catch (_) {}
  }

  Future<void> cacheLessonForOffline(String lessonId) async {
    final updated = {...state.cachedLessonIds, lessonId};
    state = state.copyWith(
      cachedLessonIds: updated,
      lastAccessedLessonId: lessonId,
    );
    _recordAnalyticsEvent('lesson_started', {
      'lesson_id': lessonId,
      'path_id': state.activePath.id,
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('cached_lesson_ids', updated.toList());
      final lesson = state.findLessonById(lessonId);
      if (lesson != null) {
        await prefs.setString(
          'offline_lesson_$lessonId',
          jsonEncode({
            'id': lesson.id,
            'title': lesson.title,
            'content': lesson.contentMarkdown,
          }),
        );
      }
    } catch (_) {}
  }

  void _recordAnalyticsEvent(
    String eventName,
    Map<String, dynamic> properties,
  ) {
    final evt = AnalyticsEventModel(
      id: 'evt_${DateTime.now().microsecondsSinceEpoch}',
      eventName: eventName,
      properties: properties,
      occurredAt: DateTime.now().toUtc(),
    );
    state = state.copyWith(
      analyticsEvents: [evt, ...state.analyticsEvents],
    );
  }

  /// Bagian 21 & AC-12: Mencatat transaksi XP immutable dengan idempotency_key
  bool _awardXp({
    required String sourceType,
    required String sourceId,
    required int amount,
    required String idempotencyKey,
  }) {
    if (amount <= 0) return false;
    final alreadyExists = state.xpTransactions.any(
      (tx) =>
          tx.idempotencyKey == idempotencyKey ||
          (tx.sourceType == sourceType &&
              tx.sourceId == sourceId &&
              sourceType != 'streak'),
    );
    if (alreadyExists) return false;

    final prevLevel = state.user.level;
    final newTotalXp = state.user.totalXp + amount;
    final tx = XpTransactionModel(
      id: 'xp_${DateTime.now().microsecondsSinceEpoch}',
      sourceType: sourceType,
      sourceId: sourceId,
      amount: amount,
      idempotencyKey: idempotencyKey,
      createdAt: DateTime.now().toUtc(),
    );

    final updatedUser = state.user.copyWith(totalXp: newTotalXp);
    final newLevel = updatedUser.level;

    var updatedNotifications = List<AppNotificationModel>.from(
      state.notifications,
    );

    if (newLevel > prevLevel) {
      updatedNotifications.insert(
        0,
        AppNotificationModel(
          id: 'notif_lvl_${DateTime.now().microsecondsSinceEpoch}',
          type: 'level_up',
          title:
              'Level Up! Kamu naik ke Level $newLevel (${AppConstants.levelTitle(newLevel)})',
          body: 'Total XP kamu kini $newTotalXp XP. Pertahankan semangat belajarmu!',
          createdAt: DateTime.now(),
          deepLink: '/profile',
        ),
      );
      _recordAnalyticsEvent('level_up', {'new_level': newLevel});
    }

    state = state.copyWith(
      user: updatedUser,
      xpTransactions: [tx, ...state.xpTransactions],
      notifications: updatedNotifications,
    );

    // Update daily mission progress for xp_earned
    _incrementMissionProgress('xp_earned', amount);
    return newLevel > prevLevel;
  }

  /// Bagian 22 & AC-11: Evaluasi Streak sekali per hari lokal
  void _recordValidLearningActivity() {
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final lastDate = state.user.lastActivityDate != null
        ? DateTime(
            state.user.lastActivityDate!.year,
            state.user.lastActivityDate!.month,
            state.user.lastActivityDate!.day,
          )
        : null;

    final weekdayIdx = (now.weekday - 1).clamp(0, 6);
    if (lastDate != null &&
        lastDate.isAtSameMomentAs(todayDate) &&
        state.user.currentStreak > 0) {
      if (weekdayIdx < state.user.weekActiveDays.length &&
          !state.user.weekActiveDays[weekdayIdx]) {
        final updatedWeek = List<bool>.from(state.user.weekActiveDays);
        updatedWeek[weekdayIdx] = true;
        state = state.copyWith(
          user: state.user.copyWith(weekActiveDays: updatedWeek),
        );
      }
      return;
    }

    int newStreak;
    if (lastDate != null &&
        todayDate.difference(lastDate).inDays == 1) {
      newStreak = state.user.currentStreak + 1;
    } else if (lastDate == null && state.user.currentStreak > 0) {
      newStreak = state.user.currentStreak + 1;
    } else {
      newStreak = 1;
    }

    final newLongest = newStreak > state.user.longestStreak
        ? newStreak
        : state.user.longestStreak;

    final updatedWeek = List<bool>.from(state.user.weekActiveDays);
    if (weekdayIdx < updatedWeek.length) {
      updatedWeek[weekdayIdx] = true;
    }

    state = state.copyWith(
      user: state.user.copyWith(
        currentStreak: newStreak,
        longestStreak: newLongest,
        weekActiveDays: updatedWeek,
        lastActivityDate: todayDate,
      ),
    );
    _recordAnalyticsEvent('streak_extended', {'current_streak': newStreak});

    if (newStreak >= 7) {
      _unlockAchievement('streak_7');
    }
  }

  void _incrementMissionProgress(String requirementType, int delta) {
    final updated = <DailyMissionModel>[];
    var notifications = List<AppNotificationModel>.from(state.notifications);

    for (final m in state.dailyMissions) {
      if (m.requirementType == requirementType && m.status != 'completed') {
        final nextProg = (m.progress + delta).clamp(0, m.target);
        final isNowCompleted = nextProg >= m.target;
        final nextStatus = isNowCompleted ? 'completed' : 'in_progress';
        if (m.progress == 0 && nextProg > 0) {
          _recordAnalyticsEvent('mission_started', {'mission_id': m.id});
        }
        updated.add(
          m.copyWith(
            progress: nextProg,
            status: nextStatus,
            xpAwarded: isNowCompleted ? true : m.xpAwarded,
          ),
        );
        if (isNowCompleted && !m.xpAwarded) {
          notifications.insert(
            0,
            AppNotificationModel(
              id: 'notif_mis_${DateTime.now().microsecondsSinceEpoch}',
              type: 'daily_mission',
              title: 'Misi Harian Selesai: ${m.title}',
              body: 'Kamu mendapatkan +${m.xpReward} XP dari misi harian!',
              createdAt: DateTime.now(),
              deepLink: '/missions',
            ),
          );
          _recordAnalyticsEvent('mission_completed', {
            'mission_id': m.id,
            'xp_awarded': m.xpReward,
          });
        }
      } else {
        updated.add(m);
      }
    }

    state = state.copyWith(
      dailyMissions: updated,
      notifications: notifications,
    );
  }

  void _unlockAchievement(String code) {
    final idx = state.achievements.indexWhere((a) => a.code == code);
    if (idx == -1) return;
    final ach = state.achievements[idx];
    if (ach.isUnlocked) return;

    final updatedList = List<AchievementModel>.from(state.achievements);
    updatedList[idx] = ach.copyWith(
      isUnlocked: true,
      unlockedAt: DateTime.now(),
    );

    final notif = AppNotificationModel(
      id: 'notif_ach_${DateTime.now().microsecondsSinceEpoch}',
      type: 'achievement_unlocked',
      title: 'Achievement Terbuka: ${ach.name}!',
      body: '${ach.description} (+${ach.xpReward} XP)',
      createdAt: DateTime.now(),
      deepLink: '/achievements',
    );

    state = state.copyWith(
      achievements: updatedList,
      notifications: [notif, ...state.notifications],
    );

    _awardXp(
      sourceType: 'achievement',
      sourceId: ach.id,
      amount: ach.xpReward,
      idempotencyKey: 'ach_${ach.code}',
    );
    _recordAnalyticsEvent('achievement_unlocked', {'achievement_code': code});
  }

  /// AC-01: Register dengan email, password (>=8 karakter, huruf & angka), username unik 3-20 karakter
  Future<String?> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanUser = username.trim().toLowerCase();
    final cleanName = fullName.trim();

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(cleanEmail)) {
      return 'EMAIL_INVALID: Format email tidak valid.';
    }
    if (_takenEmails.contains(cleanEmail)) {
      return 'EMAIL_TAKEN: Email sudah terdaftar.';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(cleanUser)) {
      return 'USERNAME_INVALID: Username wajib 3–20 karakter (huruf, angka, atau _).';
    }
    if (_takenUsernames.contains(cleanUser)) {
      return 'USERNAME_TAKEN: Username sudah dipakai pengguna lain.';
    }
    if (password.length < 8 ||
        !RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'\d').hasMatch(password)) {
      return 'PASSWORD_WEAK: Password minimal 8 karakter dan wajib memuat huruf serta angka.';
    }

    // Sinkronkan registrasi ke Next.js + PostgreSQL Backend jika tersedia
    int registeredBackendId = state.backendUserId;
    String? remoteAccessToken;
    String? remoteRefreshToken;
    try {
      final api = ref.read(byteBaseApiServiceProvider);
      await api.ensureReachableEndpoint();
      final res = await api.register(
        name: cleanName.isEmpty ? cleanUser : cleanName,
        username: cleanUser,
        email: cleanEmail,
        password: password,
      );
      final dataEnv = res['data'] as Map<String, dynamic>?;
      final remoteUser = (res['user'] ?? dataEnv?['user']) as Map<String, dynamic>?;
      final remoteId = (remoteUser?['id'] as num?)?.toInt();
      if (remoteId != null && remoteId > 0) {
        registeredBackendId = remoteId;
      }
      remoteAccessToken = dataEnv?['access_token'] as String?;
      remoteRefreshToken = dataEnv?['refresh_token'] as String?;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        return 'EMAIL_TAKEN: Username atau email sudah terdaftar di database.';
      }
      if (e.response?.statusCode == 400 || e.response?.statusCode == 422) {
        return (e.response?.data is Map)
            ? '${(e.response?.data as Map)['message'] ?? (e.response?.data as Map)['error'] ?? 'Data registrasi tidak valid.'}'
            : 'Data registrasi tidak valid.';
      }
      // Offline fallback: lanjutkan registrasi lokal
    } catch (_) {}

    _takenEmails.add(cleanEmail);
    _takenUsernames.add(cleanUser);

    final newUser = UserProfileModel(
      id: '$registeredBackendId',
      email: cleanEmail,
      username: cleanUser,
      fullName: cleanName.isEmpty ? cleanUser : cleanName,
      emailVerified: false, // FR-AUTH-02: akun baru belum terverifikasi, pengingat tampil di Home
      totalXp: 0,
      currentStreak: 0,
      longestStreak: 0,
      weekActiveDays: const [false, false, false, false, false, false, false],
      rankGlobal: 50,
      hasCompletedOnboarding: false,
      recommendedPathId: 'path-beginner',
      dailyGoalMinutes: 15,
      reminderTime: '19:00',
    );

    await ref.read(secureTokenStorageProvider).saveTokens(
          accessToken: remoteAccessToken ?? 'jwt_access_${newUser.id}',
          refreshToken: remoteRefreshToken ?? 'opaque_refresh_${newUser.id}',
          userId: newUser.id,
        );

    state = state.copyWith(
      isAuthenticated: true,
      backendUserId: registeredBackendId,
      user: newUser,
      paths: _buildFreshPaths(),
      lastAccessedLessonId: 'les-1',
      failedLoginAttempts: 0,
      clearLockout: true,
    );
    await _persistAuthSession(backendUserId: registeredBackendId, user: newUser);
    await _saveUserLearningProgress(registeredBackendId);
    _recordAnalyticsEvent('user_registered', {'method': 'email'});
    syncFromBackend();
    return null;
  }

  /// AC-02: Login dengan pembatasan 5 gagal per 15 menit (429) & pemeriksaan ACCOUNT_SUSPENDED
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final now = DateTime.now();
    if (state.loginLockoutUntil != null &&
        now.isBefore(state.loginLockoutUntil!)) {
      final mins = state.loginLockoutUntil!.difference(now).inMinutes + 1;
      return 'TOO_MANY_ATTEMPTS: Terlalu banyak percobaan gagal (429). Silakan tunggu $mins menit.';
    }

    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail == 'suspended@mail.com') {
      return 'ACCOUNT_SUSPENDED: Akun kamu sedang ditangguhkan oleh moderator (403).';
    }

    if (password.length < 8 || password == 'wrongpass') {
      final nextFails = state.failedLoginAttempts + 1;
      if (nextFails >= 5) {
        state = state.copyWith(
          failedLoginAttempts: nextFails,
          loginLockoutUntil: now.add(const Duration(minutes: 15)),
        );
        return 'TOO_MANY_ATTEMPTS: 5 kali gagal login (429). Silakan tunggu 15 menit.';
      }
      state = state.copyWith(failedLoginAttempts: nextFails);
      return 'INVALID_CREDENTIALS: Email atau password salah (${5 - nextFails} kesempatan tersisa).';
    }

    // Autentikasi ke Next.js + PostgreSQL Backend jika online
    int loggedInBackendId = state.backendUserId;
    String? remoteAccessToken;
    String? remoteRefreshToken;
    final cleanIdentifier = email.trim().replaceFirst('@', '');
    final fallbackName = _fallbackNameFromIdentifier(cleanIdentifier);
    final fallbackUsername = cleanIdentifier.contains('@')
        ? cleanIdentifier.split('@').first
        : cleanIdentifier;
    final sameAccountAsCurrent =
        state.user.email.toLowerCase() == cleanEmail ||
        state.user.username.toLowerCase() == cleanIdentifier.toLowerCase();
    UserProfileModel updatedUser = state.user.copyWith(
      fullName: fallbackName,
      username: fallbackUsername,
      email: cleanEmail,
      totalXp: sameAccountAsCurrent ? state.user.totalXp : 0,
      currentStreak: sameAccountAsCurrent ? state.user.currentStreak : 0,
      longestStreak: sameAccountAsCurrent ? state.user.longestStreak : 0,
      weekActiveDays: sameAccountAsCurrent
          ? state.user.weekActiveDays
          : const [false, false, false, false, false, false, false],
      clearLastActivityDate: !sameAccountAsCurrent,
      rankGlobal: sameAccountAsCurrent ? state.user.rankGlobal : 0,
      status: 'active',
    );

    bool remoteSyncedStreak = false;
    try {
      final api = ref.read(byteBaseApiServiceProvider);
      await api.ensureReachableEndpoint(force: true);
      final res = await api.login(identifier: cleanEmail, password: password);
      final dataEnv = res['data'] as Map<String, dynamic>?;
      final remoteUser = (res['user'] ?? dataEnv?['user']) as Map<String, dynamic>?;
      final remoteId = (remoteUser?['id'] as num?)?.toInt();
      if (remoteUser != null && remoteId != null && remoteId > 0) {
        loggedInBackendId = remoteId;
        final remoteStreak = (remoteUser['streak'] as num?)?.toInt();
        final remoteLongest = (remoteUser['longest_streak'] as num?)?.toInt();
        final nowLocal = DateTime.now();
        final todayIdx = (nowLocal.weekday - 1).clamp(0, 6);
        final nextWeek = List<bool>.from(updatedUser.weekActiveDays);
        if (remoteStreak != null && remoteStreak > 0 && todayIdx < nextWeek.length) {
          nextWeek[todayIdx] = true;
          remoteSyncedStreak = true;
        }
        updatedUser = updatedUser.copyWith(
          id: '$remoteId',
          fullName: _pickNonEmpty(
            [remoteUser['name'] as String?],
            fallbackName,
          ),
          username: _pickNonEmpty(
            [remoteUser['username'] as String?],
            fallbackUsername,
          ),
          email: _pickNonEmpty(
            [remoteUser['email'] as String?],
            cleanEmail,
          ),
          totalXp: (remoteUser['xp'] as num?)?.toInt() ?? 0,
          currentStreak: remoteStreak ?? updatedUser.currentStreak,
          longestStreak: remoteLongest ?? remoteStreak ?? updatedUser.longestStreak,
          weekActiveDays: nextWeek,
          lastActivityDate: remoteSyncedStreak
              ? DateTime(nowLocal.year, nowLocal.month, nowLocal.day)
              : updatedUser.lastActivityDate,
          emailVerified: (remoteUser['email_verified'] as bool?) ?? true,
        );
      }
      remoteAccessToken = dataEnv?['access_token'] as String?;
      remoteRefreshToken = dataEnv?['refresh_token'] as String?;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        final nextFails = state.failedLoginAttempts + 1;
        state = state.copyWith(failedLoginAttempts: nextFails);
        return 'INVALID_CREDENTIALS: Email atau password salah (${5 - nextFails} kesempatan tersisa).';
      }
      if (e.response?.statusCode == 403) {
        return 'ACCOUNT_SUSPENDED: Akun ini sedang ditangguhkan oleh administrator.';
      }
      if (e.response?.statusCode == 429) {
        return 'TOO_MANY_ATTEMPTS: Terlalu banyak percobaan gagal. Tunggu 15 menit.';
      }
      // Offline fallback: lanjutkan sesi lokal
    } catch (_) {}

    await ref.read(secureTokenStorageProvider).saveTokens(
          accessToken: remoteAccessToken ?? 'jwt_access_$loggedInBackendId',
          refreshToken: remoteRefreshToken ?? 'opaque_refresh_$loggedInBackendId',
          userId: '$loggedInBackendId',
        );

    final savedAvatar = await _loadUserAvatar(loggedInBackendId);
    if (savedAvatar != null) {
      updatedUser = updatedUser.copyWith(avatarUrl: savedAvatar);
    } else {
      updatedUser = updatedUser.copyWith(clearAvatarUrl: true);
    }

    final savedLearning = await _loadUserLearningProgress(loggedInBackendId);
    state = state.copyWith(
      isAuthenticated: true,
      backendUserId: loggedInBackendId,
      user: updatedUser,
      paths: savedLearning.paths,
      lastAccessedLessonId: savedLearning.lastLessonId,
      failedLoginAttempts: 0,
      clearLockout: true,
    );
    if (!remoteSyncedStreak) {
      _recordValidLearningActivity();
    }
    await _persistAuthSession(backendUserId: loggedInBackendId, user: state.user);
    _recordAnalyticsEvent('user_login', {'method': 'email'});
    await syncFromBackend();
    return null;
  }

  /// AC-03: Login Google OAuth
  Future<void> loginWithGoogle({bool isNewUser = false}) async {
    final updatedUser = state.user.copyWith(
      emailVerified: true,
      hasCompletedOnboarding: !isNewUser,
    );
    await ref.read(secureTokenStorageProvider).saveTokens(
          accessToken: 'jwt_google_${updatedUser.id}',
          refreshToken: 'opaque_google_${updatedUser.id}',
          userId: updatedUser.id,
        );
    state = state.copyWith(
      isAuthenticated: true,
      user: updatedUser,
      failedLoginAttempts: 0,
      clearLockout: true,
    );
    await _persistAuthSession(backendUserId: state.backendUserId, user: updatedUser);
    _recordAnalyticsEvent('user_login', {'method': 'google'});
  }

  /// AC-04 & Bagian 12: Onboarding 4 pertanyaan
  void completeOnboarding({
    required String sqlLevel, // Belum pernah, Dasar, Menengah, Mahir
    required String dbExperience,
    required String learningGoal,
    required int dailyGoalMinutes,
  }) {
    String recommendedPathId = 'path-beginner';
    bool unlockIntermediate = false;
    bool unlockAdvanced = false;

    if (sqlLevel == 'Menengah') {
      recommendedPathId = 'path-intermediate';
      unlockIntermediate = true;
    } else if (sqlLevel == 'Mahir') {
      recommendedPathId = 'path-advanced';
      unlockIntermediate = true;
      unlockAdvanced = true;
    }

    final updatedPaths = state.paths.map((p) {
      if (p.id == 'path-intermediate' && unlockIntermediate) {
        return p.copyWith(unlockedByOnboarding: true);
      }
      if (p.id == 'path-advanced' && unlockAdvanced) {
        return p.copyWith(unlockedByOnboarding: true);
      }
      return p;
    }).toList();

    state = state.copyWith(
      user: state.user.copyWith(
        hasCompletedOnboarding: true,
        recommendedPathId: recommendedPathId,
        dailyGoalMinutes: dailyGoalMinutes,
        reminderTime: '19:00',
      ),
      paths: updatedPaths,
    );
  }

  void skipOnboarding() {
    state = state.copyWith(
      user: state.user.copyWith(
        hasCompletedOnboarding: true,
        recommendedPathId: 'path-beginner',
        dailyGoalMinutes: 15,
        reminderTime: '19:00',
      ),
    );
  }

  void verifyEmailNow() {
    state = state.copyWith(
      user: state.user.copyWith(emailVerified: true),
    );
  }

  /// MOB-05: Kontekstual izin Push Notification setelah onboarding
  void setFcmPermission(bool granted) {
    state = state.copyWith(
      fcmPermissionRequested: true,
      fcmEnabled: granted,
    );
  }

  /// Tandai query latihan pada lesson sudah dieksekusi
  void markLessonQueryExecuted(String lessonId) {
    _updateLesson(lessonId, (lesson) {
      return lesson.copyWith(
        hasExecutedQuery: true,
        status: lesson.status == 'completed' ? 'completed' : 'in_progress',
      );
    });
    _unlockAchievement('first_sql_query');
  }

  /// Submit kuis lesson (Bagian 17: skor lulus >= 70%, maks 3 percobaan untuk XP)
  ({bool passed, int xpAwarded, int scorePercent}) submitLessonQuiz({
    required String lessonId,
    required int scorePercent,
  }) {
    final lesson = state.findLessonById(lessonId);
    if (lesson == null) {
      return (passed: false, xpAwarded: 0, scorePercent: scorePercent);
    }

    final nextAttempts = lesson.quizAttempts + 1;
    final passed = scorePercent >= 70;
    _recordAnalyticsEvent('quiz_completed', {
      'quiz_id': 'quiz_$lessonId',
      'score': scorePercent,
      'passed': passed,
    });

    int quizXp = 0;
    if (passed && !lesson.hasPassedQuiz && nextAttempts <= 3) {
      // Bagian 21: 10 + 1 per 10% skor di atas 70% (maks 20)
      final bonus = ((scorePercent - 70) ~/ 10).clamp(0, 10);
      quizXp = 10 + bonus;
      _awardXp(
        sourceType: 'quiz',
        sourceId: 'quiz_$lessonId',
        amount: quizXp,
        idempotencyKey: 'quiz_$lessonId',
      );
    }

    _updateLesson(lessonId, (l) {
      return l.copyWith(
        quizAttempts: nextAttempts,
        hasPassedQuiz: l.hasPassedQuiz || passed,
      );
    });

    if (passed) {
      _recordValidLearningActivity();
    }

    return (passed: passed, xpAwarded: quizXp, scorePercent: scorePercent);
  }

  /// AC-05: Menyelesaikan Lesson (memberi XP satu kali saja & membuka lesson berikutnya)
  ({bool success, String message, int xpAwarded, bool leveledUp})
      completeLesson(String lessonId) {
    final lesson = state.findLessonById(lessonId);
    if (lesson == null) {
      return (
        success: false,
        message: 'Lesson tidak ditemukan.',
        xpAwarded: 0,
        leveledUp: false,
      );
    }

    if (!lesson.hasExecutedQuery) {
      return (
        success: false,
        message:
            'REQUIREMENTS_NOT_MET: Jalankan minimal 1 query latihan di editor sebelum menyelesaikan lesson.',
        xpAwarded: 0,
        leveledUp: false,
      );
    }

    if (lesson.quizQuestions.isNotEmpty && !lesson.hasPassedQuiz) {
      return (
        success: false,
        message:
            'REQUIREMENTS_NOT_MET: Selesaikan kuis lesson dengan skor minimal 70% terlebih dahulu.',
        xpAwarded: 0,
        leveledUp: false,
      );
    }

    final wasAlreadyCompleted = lesson.status == 'completed';

    // Update lesson status to completed & unlock next lesson in path
    bool unlockNext = false;
    String? nextLessonId;

    final updatedPaths = state.paths.map((path) {
      final updatedModules = path.modules.map((mod) {
        final updatedLessons = mod.lessons.map((les) {
          if (les.id == lessonId) {
            unlockNext = true;
            return les.copyWith(status: 'completed');
          }
          if (unlockNext && nextLessonId == null) {
            nextLessonId = les.id;
            unlockNext = false;
            if (les.status == 'locked') {
              return les.copyWith(status: 'available');
            }
          }
          return les;
        }).toList();
        return mod.copyWith(lessons: updatedLessons);
      }).toList();
      return path.copyWith(modules: updatedModules);
    }).toList();

    state = state.copyWith(
      paths: updatedPaths,
      lastAccessedLessonId: nextLessonId ?? lessonId,
    );
    _saveUserLearningProgress(state.backendUserId);

    int xpGiven = 0;
    bool leveledUp = false;
    if (!wasAlreadyCompleted) {
      xpGiven = lesson.xpReward;
      leveledUp = _awardXp(
        sourceType: 'lesson',
        sourceId: lesson.id,
        amount: xpGiven,
        idempotencyKey: 'lesson_${lesson.id}',
      );
      _incrementMissionProgress('lesson_completed', 1);
      _unlockAchievement('first_lesson');
      _recordAnalyticsEvent('lesson_completed', {
        'lesson_id': lesson.id,
        'xp_awarded': xpGiven,
        'time_spent_seconds': lesson.estimatedMinutes * 60,
      });
    }

    _recordValidLearningActivity();

    final api = ref.read(byteBaseApiServiceProvider);
    Future.microtask(() async {
      try {
        await api.ensureReachableEndpoint(force: !state.isBackendConnected);
        await api.completeLessonRemote(
          lessonId: lesson.id,
          userId: state.backendUserId,
          timeSpentSeconds: lesson.estimatedMinutes * 60,
          hasExecutedQuery: true,
          hasPassedQuiz: true,
        );
        await syncFromBackend();
      } catch (_) {}
    });

    return (
      success: true,
      message: wasAlreadyCompleted
          ? 'Lesson selesai diulang! (XP sudah pernah diklaim sebelumnya)'
          : 'Lesson selesai! +$xpGiven XP',
      xpAwarded: xpGiven,
      leveledUp: leveledUp,
    );
  }

  void _updateLesson(
    String lessonId,
    LessonModel Function(LessonModel) updater,
  ) {
    final updatedPaths = state.paths.map((path) {
      final updatedModules = path.modules.map((mod) {
        final updatedLessons = mod.lessons.map((les) {
          if (les.id == lessonId) return updater(les);
          return les;
        }).toList();
        return mod.copyWith(lessons: updatedLessons);
      }).toList();
      return path.copyWith(modules: updatedModules);
    }).toList();
    state = state.copyWith(paths: updatedPaths);
    if (state.isAuthenticated) {
      _saveUserLearningProgress(state.backendUserId);
    }
  }

  /// AC-09: Membuka Hint berikutnya pada SQL Challenge (biaya 10% XP dasar per hint)
  String? unlockNextHint(String challengeId) {
    final idx = state.challenges.indexWhere((c) => c.id == challengeId);
    if (idx == -1) return null;
    final chal = state.challenges[idx];
    if (chal.hintsOpened >= chal.hints.length) return null;

    final nextOpened = chal.hintsOpened + 1;
    final updated = List<SqlChallengeModel>.from(state.challenges);
    updated[idx] = chal.copyWith(hintsOpened: nextOpened);
    state = state.copyWith(challenges: updated);
    return chal.hints[nextOpened - 1];
  }

  /// AC-06, AC-07, AC-08: Submit jawaban SQL Challenge
  ({
    SandboxExecutionResult execution,
    int xpAwarded,
    int attemptsRemaining,
    bool leveledUp,
  }) submitChallengeQuery({
    required String challengeId,
    required String query,
  }) {
    final idx = state.challenges.indexWhere((c) => c.id == challengeId);
    final chal = state.challenges[idx];

    if (chal.isAttemptsExhausted) {
      return (
        execution: const SandboxExecutionResult(
          resultStatus: 'attempts_exhausted',
          message: 'Percobaan habis. Lihat penjelasan jawaban.',
        ),
        xpAwarded: 0,
        attemptsRemaining: 0,
        leveledUp: false,
      );
    }

    final result = SqlSandboxEngine.execute(
      rawQuery: query,
      tables: chal.tables,
      referenceQuery: chal.referenceQuery,
      expectedColumns: chal.expectedColumns,
      expectedRows: chal.expectedRows,
      ordered: chal.ordered,
      strictColumns: chal.strictColumns,
      allowDml: chal.allowDml,
      isSubmit: true,
    );

    _unlockAchievement('first_sql_query');

    // Bagian 36: syntax_error dan blocked TIDAK mengurangi jatah percobaan!
    if (result.resultStatus == 'syntax_error' ||
        result.resultStatus == 'blocked') {
      final rem = chal.maxAttempts == null
          ? 99
          : (chal.maxAttempts! - chal.attemptsUsed).clamp(0, 99);
      return (
        execution: result,
        xpAwarded: 0,
        attemptsRemaining: rem,
        leveledUp: false,
      );
    }

    final nextAttempts = chal.attemptsUsed + 1;
    final alreadySolved = chal.isCompleted;

    if (result.resultStatus == 'correct') {
      final xp = SqlSandboxEngine.calculateChallengeXp(
        baseXp: chal.xpReward,
        attemptNumber: nextAttempts,
        hintsUsed: chal.hintsOpened,
        alreadySolvedBefore: alreadySolved,
      );

      final updatedList = List<SqlChallengeModel>.from(state.challenges);
      updatedList[idx] = chal.copyWith(
        isCompleted: true,
        attemptsUsed: nextAttempts,
      );
      state = state.copyWith(challenges: updatedList);

      bool leveledUp = false;
      if (xp > 0) {
        leveledUp = _awardXp(
          sourceType: 'challenge',
          sourceId: chal.id,
          amount: xp,
          idempotencyKey: 'challenge_${chal.id}',
        );
        _incrementMissionProgress('challenges_completed', 1);
      }

      _recordValidLearningActivity();
      _unlockAchievement('first_game');
      if ((chal.difficulty == 'Hard' || chal.difficulty == 'Expert') &&
          nextAttempts == 1 &&
          chal.hintsOpened == 0) {
        _unlockAchievement('perfect_score');
      }

      _recordAnalyticsEvent('sql_challenge_completed', {
        'challenge_id': chal.id,
        'attempts': nextAttempts,
        'hints_used': chal.hintsOpened,
        'xp_awarded': xp,
      });

      final rem = chal.maxAttempts == null
          ? 99
          : (chal.maxAttempts! - nextAttempts).clamp(0, 99);
      return (
        execution: result,
        xpAwarded: xp,
        attemptsRemaining: rem,
        leveledUp: leveledUp,
      );
    } else {
      // wrong_result or timeout reduces attempts
      final updatedList = List<SqlChallengeModel>.from(state.challenges);
      updatedList[idx] = chal.copyWith(attemptsUsed: nextAttempts);
      state = state.copyWith(challenges: updatedList);
      _recordValidLearningActivity();

      final rem = chal.maxAttempts == null
          ? (5 - nextAttempts).clamp(0, 5)
          : (chal.maxAttempts! - nextAttempts).clamp(0, 99);

      if (chal.maxAttempts != null && nextAttempts >= chal.maxAttempts!) {
        return (
          execution: SandboxExecutionResult(
            resultStatus: 'attempts_exhausted',
            message: 'Percobaan habis. Lihat penjelasan jawaban.',
            columns: result.columns,
            rows: result.rows,
            rowCount: result.rowCount,
          ),
          xpAwarded: 0,
          attemptsRemaining: 0,
          leveledUp: false,
        );
      }

      return (
        execution: result,
        xpAwarded: 0,
        attemptsRemaining: rem,
        leveledUp: false,
      );
    }
  }

  void resetChallengeAttempts(String challengeId) {
    final idx = state.challenges.indexWhere((c) => c.id == challengeId);
    if (idx == -1) return;
    final updated = List<SqlChallengeModel>.from(state.challenges);
    updated[idx] = updated[idx].copyWith(attemptsUsed: 0);
    state = state.copyWith(challenges: updated);
  }

  String _inferMissionReqType(String missionId) {
    final lower = missionId.toLowerCase();
    if (lower.contains('battle')) return 'battle_won';
    if (lower.contains('quiz')) return 'quiz_passed';
    if (lower.contains('lesson')) return 'lesson_completed';
    if (lower.contains('challenge')) return 'challenge_completed';
    if (lower.contains('xp')) return 'xp_earned';
    return 'lesson_completed';
  }

  /// Bagian 20: Klaim Misi Harian terverifikasi server (hanya jika progress >= target)
  Future<({bool ok, int xpAwarded, String message})> claimDailyMissionVerified(
    String missionId,
  ) async {
    final idx = state.dailyMissions.indexWhere((m) => m.id == missionId);
    if (idx == -1) {
      return (ok: false, xpAwarded: 0, message: 'Misi harian tidak ditemukan.');
    }
    final m = state.dailyMissions[idx];
    if (m.status == 'completed') {
      return (ok: true, xpAwarded: 0, message: 'Misi harian ini sudah selesai.');
    }
    if (m.progress < m.target) {
      return (
        ok: false,
        xpAwarded: 0,
        message:
            'Progress belum mencapai target (${m.progress}/${m.target}). Selesaikan aktivitasnya terlebih dahulu.',
      );
    }

    if (state.isBackendConnected) {
      try {
        final api = ref.read(byteBaseApiServiceProvider);
        final res = await api.completeDailyMission(
          missionId: missionId,
          userId: state.backendUserId,
        );
        final data = res['data'] as Map<String, dynamic>?;
        final xp = (data?['xp_awarded'] as num?)?.toInt() ?? m.xpReward;
        await syncFromBackend();
        return (
          ok: true,
          xpAwarded: xp,
          message: 'Misi selesai! +$xp XP tersimpan di PostgreSQL.',
        );
      } on DioException catch (e) {
        final msg = (e.response?.data is Map)
            ? '${(e.response?.data as Map)['message'] ?? 'Progress misi belum memenuhi syarat.'}'
            : 'Gagal mengklaim misi ke server.';
        return (ok: false, xpAwarded: 0, message: msg);
      } catch (_) {}
    }

    final earned = claimDailyMission(missionId);
    return (
      ok: true,
      xpAwarded: earned,
      message: 'Misi selesai! +$earned XP ditambahkan.',
    );
  }

  /// Bagian 20: Klaim/Complete Misi Harian (lokal/offline)
  int claimDailyMission(String missionId) {
    final idx = state.dailyMissions.indexWhere((m) => m.id == missionId);
    if (idx == -1) return 0;
    final m = state.dailyMissions[idx];

    final updated = List<DailyMissionModel>.from(state.dailyMissions);
    updated[idx] = m.copyWith(
      progress: m.target,
      status: 'completed',
      xpAwarded: true,
    );
    state = state.copyWith(dailyMissions: updated);

    _awardXp(
      sourceType: 'mission',
      sourceId: m.id,
      amount: m.xpReward,
      idempotencyKey: 'mission_${m.id}_${DateTime.now().day}',
    );

    // Bonus 30 XP bila ketiga misi selesai pada hari yang sama (Bagian 20)
    if (state.dailyMissions.every((mis) => mis.status == 'completed')) {
      _awardXp(
        sourceType: 'mission',
        sourceId: 'all_daily_bonus',
        amount: 30,
        idempotencyKey: 'daily_bonus_${DateTime.now().day}',
      );
      return m.xpReward + 30;
    }
    return m.xpReward;
  }

  /// Bagian 26 & FR-PRF-01: Update profil
  String? updateProfile({
    required String fullName,
    required String username,
    String? avatarUrl,
  }) {
    final cleanName = fullName.trim();
    final cleanUser = username.trim().toLowerCase();
    if (cleanName.length < 2 || cleanName.length > 50) {
      return 'Nama harus terdiri dari 2–50 karakter.';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(cleanUser)) {
      return 'Username harus 3–20 karakter (huruf, angka, atau _).';
    }
    if (cleanUser != state.user.username &&
        _takenUsernames.contains(cleanUser)) {
      return 'Username sudah digunakan pengguna lain.';
    }

    _takenUsernames.add(cleanUser);
    state = state.copyWith(
      user: state.user.copyWith(
        fullName: cleanName,
        username: cleanUser,
        avatarUrl: avatarUrl,
      ),
    );
    _pushSettingsToBackend();
    return null;
  }

  void updatePreferences({
    String? themeMode,
    String? language,
    bool? hideFromLeaderboard,
    String? reminderTime,
    bool? soundEnabled,
  }) {
    state = state.copyWith(
      user: state.user.copyWith(
        themeMode: themeMode,
        language: language,
        hideFromLeaderboard: hideFromLeaderboard,
        reminderTime: reminderTime,
      ),
      soundEnabled: soundEnabled,
    );
    _pushSettingsToBackend();
  }

  void markNotificationRead(String id) {
    final updated = state.notifications.map((n) {
      if (n.id == id) return n.copyWith(isRead: true);
      return n;
    }).toList();
    state = state.copyWith(notifications: updated);
    if (state.isBackendConnected && int.tryParse(id) != null) {
      ref
          .read(byteBaseApiServiceProvider)
          .markNotificationRead(
            notificationId: id,
            userId: state.backendUserId,
          )
          .catchError((_) {});
    }
  }

  void markAllNotificationsRead() {
    final updated =
        state.notifications.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(notifications: updated);
    if (state.isBackendConnected) {
      ref
          .read(byteBaseApiServiceProvider)
          .markAllNotificationsRead(state.backendUserId)
          .catchError((_) {});
    }
  }

  void setSimulatedState(ScreenSimulatedState simState) {
    state = state.copyWith(simulatedState: simState);
  }

  Future<void> logout() async {
    if (state.isAuthenticated) {
      await _saveUserLearningProgress(state.backendUserId);
    }
    await ref.read(secureTokenStorageProvider).clearTokens();
    await _clearPersistedAuthSession();
    state = state.copyWith(
      isAuthenticated: false,
      user: state.user.copyWith(clearAvatarUrl: true),
      paths: _buildFreshPaths(),
      lastAccessedLessonId: 'les-1',
    );
  }

  /// AC-14: Hapus akun (dinonaktifkan langsung, sesi dicabut, dikeluarkan dari leaderboard)
  Future<bool> deleteAccount(String confirmPassword) async {
    if (confirmPassword.trim().isEmpty) return false;
    await ref.read(secureTokenStorageProvider).clearTokens();
    await _clearPersistedAuthSession();
    state = state.copyWith(
      isAuthenticated: false,
      user: state.user.copyWith(
        status: 'deleted',
        hideFromLeaderboard: true,
      ),
    );
    return true;
  }
}

