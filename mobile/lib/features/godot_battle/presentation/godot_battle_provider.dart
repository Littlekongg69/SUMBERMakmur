import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/models/app_state_provider.dart';
import '../domain/godot_battle_models.dart';

class GodotBattleHubState {
  final bool loading;
  final bool connected;
  final String? error;
  final int totalLevelsInDb;
  final int totalQuestionsInDb;
  final List<GodotLevelModel> levels;
  final GodotProgressModel progress;
  final List<GodotBattleSessionModel> recentSessions;

  const GodotBattleHubState({
    this.loading = false,
    this.connected = false,
    this.error,
    this.totalLevelsInDb = 0,
    this.totalQuestionsInDb = 0,
    this.levels = const [],
    this.progress = const GodotProgressModel(),
    this.recentSessions = const [],
  });

  GodotBattleHubState copyWith({
    bool? loading,
    bool? connected,
    String? error,
    bool clearError = false,
    int? totalLevelsInDb,
    int? totalQuestionsInDb,
    List<GodotLevelModel>? levels,
    GodotProgressModel? progress,
    List<GodotBattleSessionModel>? recentSessions,
  }) {
    return GodotBattleHubState(
      loading: loading ?? this.loading,
      connected: connected ?? this.connected,
      error: clearError ? null : (error ?? this.error),
      totalLevelsInDb: totalLevelsInDb ?? this.totalLevelsInDb,
      totalQuestionsInDb: totalQuestionsInDb ?? this.totalQuestionsInDb,
      levels: levels ?? this.levels,
      progress: progress ?? this.progress,
      recentSessions: recentSessions ?? this.recentSessions,
    );
  }
}

final godotBattleHubProvider =
    NotifierProvider<GodotBattleHubNotifier, GodotBattleHubState>(
  GodotBattleHubNotifier.new,
);

class GodotBattleHubNotifier extends Notifier<GodotBattleHubState> {
  static String _localCompletedKey(int userId, String username) {
    final clean = username.trim().toLowerCase();
    return clean.isNotEmpty
        ? 'godot_completed_levels_$clean'
        : 'godot_completed_levels_uid_$userId';
  }

  Future<Set<int>> _loadLocalCompletedLevels(int userId, String username) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_localCompletedKey(userId, username));
      if (list == null) return <int>{};
      return list.map(int.tryParse).whereType<int>().toSet();
    } catch (_) {
      return <int>{};
    }
  }

  Future<void> _saveLocalCompletedLevels(
    int userId,
    String username,
    Set<int> levels,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sorted = levels.toList()..sort();
      await prefs.setStringList(
        _localCompletedKey(userId, username),
        sorted.map((e) => '$e').toList(),
      );
    } catch (_) {}
  }

  @override
  GodotBattleHubState build() {
    ref.listen<int>(
      appStateProvider.select((s) => s.backendUserId),
      (prev, next) {
        if (prev != next) {
          Future.microtask(refresh);
        }
      },
    );
    ref.listen<String>(
      appStateProvider.select((s) => s.user.username),
      (prev, next) {
        if (prev != next) {
          Future.microtask(refresh);
        }
      },
    );
    Future.microtask(refresh);
    return const GodotBattleHubState(loading: true);
  }

  Future<void> refresh() async {
    state = state.copyWith(loading: true, clearError: true);
    final appState = ref.read(appStateProvider);
    final userId = appState.backendUserId;
    final username = appState.user.username;
    final localCompleted = await _loadLocalCompletedLevels(userId, username);
    try {
      final api = ref.read(byteBaseApiServiceProvider);
      await api.ensureReachableEndpoint(force: !state.connected);

      final results = await Future.wait([
        api.checkHealth(),
        api.fetchGodotLevels(userId),
        api.fetchGodotProgress(userId),
      ]);

      final health = results[0];
      final levelsPayload = results[1];
      final progressPayload = results[2];

      final rawLevels = (levelsPayload['levels'] as List<dynamic>?) ?? const [];
      final parsedLevels = rawLevels
          .map((e) => GodotLevelModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final progressMap =
          (levelsPayload['progress'] as Map<String, dynamic>?) ??
              progressPayload;
      final remoteProgress = GodotProgressModel.fromJson(progressMap);

      final remoteCompleted = remoteProgress.completedLevels.toSet();
      final mergedCompletedSet = <int>{...remoteCompleted, ...localCompleted};
      final mergedCompletedList = mergedCompletedSet.toList()..sort();
      final highestCompleted = mergedCompletedList.isEmpty
          ? 0
          : mergedCompletedList.last;
      final mergedMaxUnlocked = [
        remoteProgress.maxUnlockedLevel,
        highestCompleted + 1,
        1,
      ].reduce((a, b) => a > b ? a : b).clamp(1, 10);

      // Dorong otomatis ke PostgreSQL bila ada kemenangan lokal yang belum tersinkron
      final resolvedUid =
          (levelsPayload['userId'] as num?)?.toInt() ?? userId;
      if (mergedCompletedSet.length > remoteCompleted.length) {
        try {
          await api.saveGodotProgress(
            userId: resolvedUid,
            completedLevels: mergedCompletedList,
            maxUnlockedLevel: mergedMaxUnlocked,
          );
        } catch (_) {}
      }
      await _saveLocalCompletedLevels(resolvedUid, username, mergedCompletedSet);

      final mergedLevels = parsedLevels.map((lvl) {
        final isDone = mergedCompletedSet.contains(lvl.id) || lvl.completed;
        final isOpen =
            (lvl.available && lvl.id <= mergedMaxUnlocked) || lvl.unlocked;
        return GodotLevelModel(
          id: lvl.id,
          title: lvl.title,
          enemyName: lvl.enemyName,
          available: lvl.available,
          hp: lvl.hp,
          hintAllowed: lvl.hintAllowed,
          webBackground: lvl.webBackground,
          webEnemySprite: lvl.webEnemySprite,
          topics: lvl.topics,
          xpReward: lvl.xpReward,
          questionCount: lvl.questionCount,
          unlocked: isOpen,
          completed: isDone,
        );
      }).toList();

      final mergedProgress = GodotProgressModel(
        maxUnlockedLevel: mergedMaxUnlocked,
        selectedLevel: remoteProgress.selectedLevel > mergedMaxUnlocked
            ? mergedMaxUnlocked
            : remoteProgress.selectedLevel,
        completedLevels: mergedCompletedList,
        totalBattles: remoteProgress.totalBattles,
        totalWins: remoteProgress.totalWins < mergedCompletedList.length
            ? mergedCompletedList.length
            : remoteProgress.totalWins,
        bestStreak: remoteProgress.bestStreak,
        totalXpEarned: remoteProgress.totalXpEarned,
      );

      final rawSessions =
          (progressPayload['recent_sessions'] as List<dynamic>?) ?? const [];
      final sessions = rawSessions
          .map(
            (e) => GodotBattleSessionModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();

      state = state.copyWith(
        loading: false,
        connected: health['database'] == 'connected',
        clearError: true,
        totalLevelsInDb:
            (health['godotLevels'] as num?)?.toInt() ?? mergedLevels.length,
        totalQuestionsInDb: (health['godotQuestions'] as num?)?.toInt() ?? 85,
        levels: mergedLevels,
        progress: mergedProgress,
        recentSessions: sessions,
      );
    } catch (_) {
      // Tetap pertahankan level yang sudah dimenangkan di lokal bila jaringan terputus sementara
      if (state.levels.isNotEmpty && localCompleted.isNotEmpty) {
        final mergedList = <int>{
          ...state.progress.completedLevels,
          ...localCompleted,
        }.toList()
          ..sort();
        final maxOpen =
            (mergedList.last + 1).clamp(state.progress.maxUnlockedLevel, 10);
        final updatedLevels = state.levels.map((lvl) {
          return GodotLevelModel(
            id: lvl.id,
            title: lvl.title,
            enemyName: lvl.enemyName,
            available: lvl.available,
            hp: lvl.hp,
            hintAllowed: lvl.hintAllowed,
            webBackground: lvl.webBackground,
            webEnemySprite: lvl.webEnemySprite,
            topics: lvl.topics,
            xpReward: lvl.xpReward,
            questionCount: lvl.questionCount,
            unlocked: (lvl.available && lvl.id <= maxOpen) || lvl.unlocked,
            completed: mergedList.contains(lvl.id) || lvl.completed,
          );
        }).toList();
        state = state.copyWith(
          loading: false,
          connected: false,
          levels: updatedLevels,
          progress: GodotProgressModel(
            maxUnlockedLevel: maxOpen,
            selectedLevel: state.progress.selectedLevel,
            completedLevels: mergedList,
            totalBattles: state.progress.totalBattles,
            totalWins: state.progress.totalWins,
            bestStreak: state.progress.bestStreak,
            totalXpEarned: state.progress.totalXpEarned,
          ),
        );
        return;
      }
      state = state.copyWith(
        loading: false,
        connected: false,
        error:
            'Tidak dapat terhubung ke Next.js Backend Docker. Pastikan docker compose berjalan.',
      );
    }
  }

  Future<List<GodotQuestionModel>> loadQuestions(int levelId) async {
    final api = ref.read(byteBaseApiServiceProvider);
    final payload = await api.fetchGodotQuestions(levelId: levelId);
    final list = (payload['questions'] as List<dynamic>?) ?? const [];
    return list
        .map((e) => GodotQuestionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<GodotEvalResultModel> evaluateAnswer({
    required String questionId,
    int? choiceIndex,
    String? query,
  }) async {
    final api = ref.read(byteBaseApiServiceProvider);
    final payload = await api.evaluateGodotAnswer(
      questionId: questionId,
      choiceIndex: choiceIndex,
      query: query,
    );
    return GodotEvalResultModel.fromJson(payload);
  }

  Future<GodotBattleSubmitResult> submitBattleResult({
    required int levelId,
    required bool won,
    required int totalAsked,
    required int totalCorrect,
    required int totalWrong,
    required int noHintHits,
    required int bestStreak,
  }) async {
    final appState = ref.read(appStateProvider);
    final userId = appState.backendUserId;
    final username = appState.user.username;

    // Simpan kemenangan secara lokal & optimistik terlebih dahulu agar UI & Sertifikat langsung terbuka
    final localSet = await _loadLocalCompletedLevels(userId, username);
    if (won) {
      localSet.add(levelId);
      await _saveLocalCompletedLevels(userId, username, localSet);
      final optimisticCompleted = <int>{
        ...state.progress.completedLevels,
        ...localSet,
      }.toList()
        ..sort();
      final optimisticMax = (levelId + 1)
          .clamp(state.progress.maxUnlockedLevel, 10);
      final optimisticLevels = state.levels.map((lvl) {
        return GodotLevelModel(
          id: lvl.id,
          title: lvl.title,
          enemyName: lvl.enemyName,
          available: lvl.available,
          hp: lvl.hp,
          hintAllowed: lvl.hintAllowed,
          webBackground: lvl.webBackground,
          webEnemySprite: lvl.webEnemySprite,
          topics: lvl.topics,
          xpReward: lvl.xpReward,
          questionCount: lvl.questionCount,
          unlocked: (lvl.available && lvl.id <= optimisticMax) || lvl.unlocked,
          completed: optimisticCompleted.contains(lvl.id) || lvl.completed,
        );
      }).toList();
      state = state.copyWith(
        levels: optimisticLevels,
        progress: GodotProgressModel(
          maxUnlockedLevel: optimisticMax,
          selectedLevel: optimisticMax,
          completedLevels: optimisticCompleted,
          totalBattles: state.progress.totalBattles + 1,
          totalWins: state.progress.totalWins + 1,
          bestStreak: bestStreak > state.progress.bestStreak
              ? bestStreak
              : state.progress.bestStreak,
          totalXpEarned: state.progress.totalXpEarned,
        ),
      );
    }

    final api = ref.read(byteBaseApiServiceProvider);
    await api.ensureReachableEndpoint(force: !state.connected);
    final payload = await api.submitGodotBattleResult(
      userId: userId,
      levelId: levelId,
      won: won,
      totalAsked: totalAsked,
      totalCorrect: totalCorrect,
      totalWrong: totalWrong,
      noHintHits: noHintHits,
      bestStreak: bestStreak,
    );
    final result = GodotBattleSubmitResult.fromJson(payload);

    await Future.wait([
      refresh(),
      ref.read(appStateProvider.notifier).syncFromBackend(),
    ]);

    return result;
  }

  Future<void> resetProgress() async {
    final appState = ref.read(appStateProvider);
    final userId = appState.backendUserId;
    await _saveLocalCompletedLevels(userId, appState.user.username, <int>{});
    final api = ref.read(byteBaseApiServiceProvider);
    await api.resetGodotProgress(userId);
    await refresh();
  }
}
