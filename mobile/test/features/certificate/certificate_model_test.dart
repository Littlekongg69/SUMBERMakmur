import 'package:flutter_test/flutter_test.dart';
import 'package:sqlquest/features/certificate/domain/certificate_model.dart';
import 'package:sqlquest/features/godot_battle/domain/godot_battle_models.dart';
import 'package:sqlquest/features/godot_battle/presentation/godot_battle_provider.dart';
import 'package:sqlquest/shared/models/app_models.dart';

LessonModel _lesson(String id, String moduleId, String status) {
  return LessonModel(
    id: id,
    moduleId: moduleId,
    pathId: 'path-test',
    position: 1,
    title: 'Lesson $id',
    description: 'Desc',
    contentMarkdown: '',
    codeExamples: const [],
    difficulty: 'Beginner',
    estimatedMinutes: 5,
    xpReward: 20,
    practicePrompt: '',
    starterQuery: '',
    referenceQuery: '',
    sandboxTables: const [],
    expectedColumns: const [],
    expectedRows: const [],
    quizQuestions: const [],
    status: status,
  );
}

void main() {
  group('buildCertificates', () {
    test('unlocks only when both module N and game level N are completed', () {
      final modules = [
        ModuleModel(
          id: 'mod-1',
          pathId: 'path-test',
          position: 1,
          title: 'Pengenalan Database & SELECT',
          description: '',
          estimatedMinutes: 20,
          lessons: [_lesson('l1', 'mod-1', 'completed')],
        ),
        ModuleModel(
          id: 'mod-2',
          pathId: 'path-test',
          position: 2,
          title: 'Filtering WHERE',
          description: '',
          estimatedMinutes: 20,
          lessons: [_lesson('l2', 'mod-2', 'completed')],
        ),
        ModuleModel(
          id: 'mod-3',
          pathId: 'path-test',
          position: 3,
          title: 'Sorting & LIMIT',
          description: '',
          estimatedMinutes: 20,
          lessons: [_lesson('l3', 'mod-3', 'in_progress')],
        ),
      ];

      final hub = GodotBattleHubState(
        progress: const GodotProgressModel(completedLevels: [1, 3]),
        levels: const [
          GodotLevelModel(
            id: 1,
            title: 'Level 1',
            enemyName: 'Boss 1',
            available: true,
            hp: 5,
            hintAllowed: true,
            webBackground: '',
            webEnemySprite: '',
            topics: [],
            xpReward: 100,
            questionCount: 8,
            unlocked: true,
            completed: true,
          ),
        ],
      );

      final certs = buildCertificates(modules: modules, battleHub: hub);

      expect(certs.length, 3);
      // Mod 1 done + Game 1 done -> unlocked
      expect(certs[0].level, 1);
      expect(certs[0].isUnlocked, isTrue);
      // Mod 2 done + Game 2 NOT done -> locked
      expect(certs[1].level, 2);
      expect(certs[1].moduleCompleted, isTrue);
      expect(certs[1].gameCompleted, isFalse);
      expect(certs[1].isUnlocked, isFalse);
      // Mod 3 NOT done + Game 3 done -> locked
      expect(certs[2].level, 3);
      expect(certs[2].moduleCompleted, isFalse);
      expect(certs[2].gameCompleted, isTrue);
      expect(certs[2].isUnlocked, isFalse);
    });

    test('maps module id number accurately and sorts ascending', () {
      final modules = [
        ModuleModel(
          id: 'mod-8',
          pathId: 'path-test',
          position: 8,
          title: 'Subquery',
          description: '',
          estimatedMinutes: 20,
          lessons: [_lesson('l8', 'mod-8', 'completed')],
        ),
        ModuleModel(
          id: 'mod-7',
          pathId: 'path-test',
          position: 7,
          title: 'JOIN',
          description: '',
          estimatedMinutes: 20,
          lessons: [_lesson('l7', 'mod-7', 'completed')],
        ),
      ];

      final hub = const GodotBattleHubState(
        progress: GodotProgressModel(completedLevels: [7]),
      );

      final certs = buildCertificates(modules: modules, battleHub: hub);

      expect(certs[0].level, 7);
      expect(certs[0].moduleId, 'mod-7');
      expect(certs[0].isUnlocked, isTrue);
      expect(certs[1].level, 8);
      expect(certs[1].moduleId, 'mod-8');
      expect(certs[1].isUnlocked, isFalse);
    });
  });
}
