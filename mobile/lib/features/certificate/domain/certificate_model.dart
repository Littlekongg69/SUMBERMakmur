import '../../../shared/models/app_models.dart';
import '../../godot_battle/domain/godot_battle_models.dart';
import '../../godot_battle/presentation/godot_battle_provider.dart';

/// Model sertifikat ByteBase yang terbuka ketika Modul N DAN Game Level N selesai.
class CertificateItem {
  final int level;
  final String moduleId;
  final String moduleTitle;
  final String gameLevelTitle;
  final bool moduleCompleted;
  final bool gameCompleted;

  const CertificateItem({
    required this.level,
    required this.moduleId,
    required this.moduleTitle,
    required this.gameLevelTitle,
    required this.moduleCompleted,
    required this.gameCompleted,
  });

  String get id => 'cert-mod-$level';

  bool get isUnlocked => moduleCompleted && gameCompleted;

  String get certificateTitle => 'Sertifikat Modul $level';

  String get achievementText =>
      'Telah berhasil menyelesaikan Modul $level ($moduleTitle) dan Game Level $level '
      'dalam Kelas SQL & PostgreSQL, menunjukkan kemahiran dalam teori dan praktik.';
}

int _extractModuleLevel(ModuleModel module) {
  final match = RegExp(r'(\d+)$').firstMatch(module.id);
  if (match != null) {
    final parsed = int.tryParse(match.group(1)!);
    if (parsed != null && parsed > 0) return parsed;
  }
  return module.position;
}

/// Membangun daftar sertifikat dengan memasangkan Modul N dan Godot Game Level N.
List<CertificateItem> buildCertificates({
  required List<ModuleModel> modules,
  required GodotBattleHubState battleHub,
}) {
  final completedLevels = battleHub.progress.completedLevels.toSet();
  final levelById = <int, GodotLevelModel>{
    for (final lvl in battleHub.levels) lvl.id: lvl,
  };

  final items = modules.map((mod) {
    final levelNum = _extractModuleLevel(mod);
    final gameLevel = levelById[levelNum];
    final isModuleDone = mod.status == 'completed';
    final isGameDone =
        completedLevels.contains(levelNum) || (gameLevel?.completed ?? false);

    return CertificateItem(
      level: levelNum,
      moduleId: mod.id,
      moduleTitle: mod.title,
      gameLevelTitle: gameLevel?.title ?? 'SQL Battle Level $levelNum',
      moduleCompleted: isModuleDone,
      gameCompleted: isGameDone,
    );
  }).toList();

  items.sort((a, b) => a.level.compareTo(b.level));
  return items;
}
