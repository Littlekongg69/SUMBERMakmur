import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  @override
  GodotBattleHubState build() {
    Future.microtask(refresh);
    return const GodotBattleHubState(loading: true);
  }

  Future<void> refresh() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final userId = ref.read(appStateProvider).backendUserId;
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
      final levels = rawLevels
          .map((e) => GodotLevelModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final progressMap =
          (levelsPayload['progress'] as Map<String, dynamic>?) ??
              progressPayload;
      final progress = GodotProgressModel.fromJson(progressMap);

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
        totalLevelsInDb: (health['godotLevels'] as num?)?.toInt() ?? levels.length,
        totalQuestionsInDb: (health['godotQuestions'] as num?)?.toInt() ?? 85,
        levels: levels,
        progress: progress,
        recentSessions: sessions,
      );
    } catch (_) {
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
    final userId = ref.read(appStateProvider).backendUserId;
    final api = ref.read(byteBaseApiServiceProvider);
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

    // Refresh progress game + sinkronkan XP/Leaderboard di seluruh aplikasi Flutter
    await Future.wait([
      refresh(),
      ref.read(appStateProvider.notifier).syncFromBackend(),
    ]);

    return result;
  }

  Future<void> resetProgress() async {
    final userId = ref.read(appStateProvider).backendUserId;
    final api = ref.read(byteBaseApiServiceProvider);
    await api.resetGodotProgress(userId);
    await refresh();
  }
}
