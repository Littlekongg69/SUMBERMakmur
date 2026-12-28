class GodotLevelModel {
  final int id;
  final String title;
  final String enemyName;
  final bool available;
  final int hp;
  final bool hintAllowed;
  final String webBackground;
  final String webEnemySprite;
  final List<String> topics;
  final int xpReward;
  final int questionCount;
  final bool unlocked;
  final bool completed;

  const GodotLevelModel({
    required this.id,
    required this.title,
    required this.enemyName,
    required this.available,
    required this.hp,
    required this.hintAllowed,
    required this.webBackground,
    required this.webEnemySprite,
    required this.topics,
    required this.xpReward,
    required this.questionCount,
    required this.unlocked,
    required this.completed,
  });

  factory GodotLevelModel.fromJson(Map<String, dynamic> json) {
    return GodotLevelModel(
      id: (json['id'] as num?)?.toInt() ?? 1,
      title: (json['title'] as String?) ?? 'SQL Battle',
      enemyName: (json['enemy_name'] as String?) ?? 'Iblis',
      available: json['available'] == true,
      hp: (json['hp'] as num?)?.toInt() ?? 6,
      hintAllowed: json['hint_allowed'] != false,
      webBackground: (json['web_background'] as String?) ?? '',
      webEnemySprite: (json['web_enemy_sprite'] as String?) ?? '',
      topics: ((json['topics'] as List<dynamic>?) ?? const [])
          .map((e) => '$e')
          .toList(),
      xpReward: (json['xp_reward'] as num?)?.toInt() ?? 150,
      questionCount: (json['question_count'] as num?)?.toInt() ?? 0,
      unlocked: json['unlocked'] == true,
      completed: json['completed'] == true,
    );
  }
}

class GodotQuestionModel {
  final String id;
  final int level;
  final String topic;
  final String skill;
  final String type; // choice, arrange, query
  final String schema;
  final String prompt;
  final List<String> options;
  final int? answer;
  final List<String> tokens;
  final List<String> accepted;
  final String hint;
  final String explanation;

  const GodotQuestionModel({
    required this.id,
    required this.level,
    required this.topic,
    required this.skill,
    required this.type,
    required this.schema,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.tokens,
    required this.accepted,
    required this.hint,
    required this.explanation,
  });

  factory GodotQuestionModel.fromJson(Map<String, dynamic> json) {
    return GodotQuestionModel(
      id: (json['id'] as String?) ?? '',
      level: (json['level'] as num?)?.toInt() ?? 1,
      topic: (json['topic'] as String?) ?? '',
      skill: (json['skill'] as String?) ?? 'Water Surface Slash',
      type: (json['type'] as String?) ?? 'query',
      schema: (json['schema'] as String?) ?? '',
      prompt: (json['prompt'] as String?) ?? '',
      options: ((json['options'] as List<dynamic>?) ?? const [])
          .map((e) => '$e')
          .toList(),
      answer: (json['answer'] as num?)?.toInt(),
      tokens: ((json['tokens'] as List<dynamic>?) ?? const [])
          .map((e) => '$e')
          .toList(),
      accepted: ((json['accepted'] as List<dynamic>?) ?? const [])
          .map((e) => '$e')
          .toList(),
      hint: (json['hint'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
    );
  }
}

class GodotProgressModel {
  final int maxUnlockedLevel;
  final int selectedLevel;
  final List<int> completedLevels;
  final int totalBattles;
  final int totalWins;
  final int bestStreak;
  final int totalXpEarned;

  const GodotProgressModel({
    this.maxUnlockedLevel = 1,
    this.selectedLevel = 1,
    this.completedLevels = const [],
    this.totalBattles = 0,
    this.totalWins = 0,
    this.bestStreak = 0,
    this.totalXpEarned = 0,
  });

  factory GodotProgressModel.fromJson(Map<String, dynamic> json) {
    return GodotProgressModel(
      maxUnlockedLevel: (json['max_unlocked_level'] as num?)?.toInt() ?? 1,
      selectedLevel: (json['selected_level'] as num?)?.toInt() ?? 1,
      completedLevels:
          ((json['completed_levels'] as List<dynamic>?) ?? const [])
              .map((e) => (e as num).toInt())
              .toList(),
      totalBattles: (json['total_battles'] as num?)?.toInt() ?? 0,
      totalWins: (json['total_wins'] as num?)?.toInt() ?? 0,
      bestStreak: (json['best_streak'] as num?)?.toInt() ?? 0,
      totalXpEarned: (json['total_xp_earned'] as num?)?.toInt() ?? 0,
    );
  }
}

class GodotBattleSessionModel {
  final int id;
  final int levelId;
  final String levelTitle;
  final String enemyName;
  final bool won;
  final int totalAsked;
  final int totalCorrect;
  final int accuracyPct;
  final int bestStreak;
  final int xpEarned;
  final String source; // godot, web, mobile

  const GodotBattleSessionModel({
    required this.id,
    required this.levelId,
    required this.levelTitle,
    required this.enemyName,
    required this.won,
    required this.totalAsked,
    required this.totalCorrect,
    required this.accuracyPct,
    required this.bestStreak,
    required this.xpEarned,
    required this.source,
  });

  factory GodotBattleSessionModel.fromJson(Map<String, dynamic> json) {
    return GodotBattleSessionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      levelId: (json['level_id'] as num?)?.toInt() ?? 1,
      levelTitle: (json['level_title'] as String?) ?? '',
      enemyName: (json['enemy_name'] as String?) ?? 'Iblis',
      won: json['won'] == true,
      totalAsked: (json['total_asked'] as num?)?.toInt() ?? 0,
      totalCorrect: (json['total_correct'] as num?)?.toInt() ?? 0,
      accuracyPct: (json['accuracy_pct'] as num?)?.toInt() ?? 0,
      bestStreak: (json['best_streak'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xp_earned'] as num?)?.toInt() ?? 0,
      source: (json['source'] as String?) ?? 'web',
    );
  }
}

class GodotEvalResultModel {
  final bool isCorrect;
  final String correctAnswer;
  final String explanation;
  final String skill;

  const GodotEvalResultModel({
    required this.isCorrect,
    required this.correctAnswer,
    required this.explanation,
    required this.skill,
  });

  factory GodotEvalResultModel.fromJson(Map<String, dynamic> json) {
    return GodotEvalResultModel(
      isCorrect: json['is_correct'] == true,
      correctAnswer: (json['correct_answer'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
      skill: (json['skill'] as String?) ?? 'Water Surface Slash',
    );
  }
}

class GodotBattleSubmitResult {
  final int xpEarned;
  final int accuracyPct;
  final int nextLevelId;
  final bool newlyUnlocked;
  final int maxUnlockedLevel;
  final List<int> completedLevels;

  const GodotBattleSubmitResult({
    required this.xpEarned,
    required this.accuracyPct,
    required this.nextLevelId,
    required this.newlyUnlocked,
    required this.maxUnlockedLevel,
    required this.completedLevels,
  });

  factory GodotBattleSubmitResult.fromJson(Map<String, dynamic> json) {
    return GodotBattleSubmitResult(
      xpEarned: (json['xp_earned'] as num?)?.toInt() ?? 0,
      accuracyPct: (json['accuracy_pct'] as num?)?.toInt() ?? 0,
      nextLevelId: (json['next_level_id'] as num?)?.toInt() ?? 0,
      newlyUnlocked: json['newly_unlocked'] == true,
      maxUnlockedLevel: (json['max_unlocked_level'] as num?)?.toInt() ?? 1,
      completedLevels:
          ((json['completed_levels'] as List<dynamic>?) ?? const [])
              .map((e) => (e as num).toInt())
              .toList(),
    );
  }
}
