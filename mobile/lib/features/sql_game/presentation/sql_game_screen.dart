import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sqlquest/core/constants/app_constants.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';
import 'package:sqlquest/features/godot_battle/domain/godot_battle_models.dart';
import 'package:sqlquest/features/godot_battle/presentation/godot_battle_provider.dart';
import 'package:sqlquest/shared/models/app_models.dart';
import 'package:sqlquest/shared/models/app_state_provider.dart';
import 'package:sqlquest/shared/widgets/sqlquest_widgets.dart';

/// Halaman Game terdedikasi khusus untuk **Godot SQL Battle (10 Level Boss)**
/// yang tersinkronisasi real-time dengan Next.js Backend & PostgreSQL Docker.
class SqlGameScreen extends ConsumerWidget {
  const SqlGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenState = ref.watch(
      appStateProvider.select((s) => s.simulatedState),
    );
    final hub = ref.watch(godotBattleHubProvider);

    final completedCount = hub.progress.completedLevels.length;
    final totalLevels = hub.levels.isNotEmpty ? hub.levels.length : 10;

    // Pilih level aktif berikutnya yang sudah terbuka dan belum selesai
    GodotLevelModel? nextPlayableLevel;
    if (hub.levels.isNotEmpty) {
      nextPlayableLevel = hub.levels.firstWhere(
        (l) => l.unlocked && !l.completed,
        orElse: () => hub.levels.firstWhere(
          (l) => l.unlocked,
          orElse: () => hub.levels.first,
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? DesignTokens.bgDark : AppColors.questBackground,
      body: SafeArea(
        child: ScreenStateWrapper(
          state: screenState,
          emptyMessage: 'Belum ada level game tersedia.',
          onRetry: () {
            ref
                .read(appStateProvider.notifier)
                .setSimulatedState(ScreenSimulatedState.normal);
            ref.read(godotBattleHubProvider.notifier).refresh();
          },
          child: RefreshIndicator(
            color: AppColors.brand500,
            onRefresh: () =>
                ref.read(godotBattleHubProvider.notifier).refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              children: [
                // 1. Header Game
                _GameTopHeader(
                  completedCount: completedCount,
                  totalLevels: totalLevels,
                  isDark: isDark,
                  onRefresh: () =>
                      ref.read(godotBattleHubProvider.notifier).refresh(),
                ),
                const SizedBox(height: 16),

                // 2. Kartu Ringkasan Status & Tombol Lanjut Main
                _GodotSummaryCard(
                  hub: hub,
                  completedCount: completedCount,
                  totalLevels: totalLevels,
                  nextLevel: nextPlayableLevel,
                  isDark: isDark,
                  onRefresh: () =>
                      ref.read(godotBattleHubProvider.notifier).refresh(),
                  onPlayLevel: (lvl) =>
                      context.push('/game/godot-battle/${lvl.id}'),
                ),

                // 3. Daftar 10 Level Boss (Vertikal Rapi)
                if (hub.levels.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daftar Level Boss',
                        style: AppTypography.headingMd.copyWith(
                          color: isDark
                              ? DesignTokens.textPrimaryDark
                              : AppColors.slate800,
                        ),
                      ),
                      Text(
                        '$completedCount/$totalLevels Dikalahkan',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.brand600,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final lvl in hub.levels) ...[
                    _GodotLevelBannerCard(
                      level: lvl,
                      onTap: lvl.unlocked
                          ? () => context.push('/game/godot-battle/${lvl.id}')
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Kalahkan Boss Level ${lvl.id - 1} terlebih dahulu untuk membuka Level ${lvl.id}.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                    ),
                    const SizedBox(height: 12),
                  ],
                ],

                // 4. Riwayat Pertarungan Lintas Platform
                if (hub.recentSessions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _RecentBattleHistoryCard(
                    sessions: hub.recentSessions,
                    isDark: isDark,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GameTopHeader extends StatelessWidget {
  final int completedCount;
  final int totalLevels;
  final bool isDark;
  final VoidCallback onRefresh;

  const _GameTopHeader({
    required this.completedCount,
    required this.totalLevels,
    required this.isDark,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Game',
                  style: AppTypography.largeTitle.copyWith(
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate900,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 6,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.brand500,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'GODOT SQL BATTLE • 10 BOSS',
              style: AppTypography.caption.copyWith(
                color: AppColors.brand600.withValues(alpha: 0.9),
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.emerald500.withValues(alpha: 0.16)
                    : AppColors.emerald50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? AppColors.emerald500.withValues(alpha: 0.35)
                      : AppColors.emerald100,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: AppColors.emerald600,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$completedCount/$totalLevels Selesai',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.emerald600,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: onRefresh,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark ? DesignTokens.surfaceDark : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        isDark ? DesignTokens.borderDark : AppColors.slate200,
                  ),
                ),
                child: const Icon(
                  Icons.sync_rounded,
                  size: 18,
                  color: AppColors.brand600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GodotSummaryCard extends StatelessWidget {
  final GodotBattleHubState hub;
  final int completedCount;
  final int totalLevels;
  final GodotLevelModel? nextLevel;
  final bool isDark;
  final VoidCallback onRefresh;
  final void Function(GodotLevelModel) onPlayLevel;

  const _GodotSummaryCard({
    required this.hub,
    required this.completedCount,
    required this.totalLevels,
    required this.nextLevel,
    required this.isDark,
    required this.onRefresh,
    required this.onPlayLevel,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      borderColor: isDark ? DesignTokens.borderDark : AppColors.brand200,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: AppColors.brand500.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: DesignTokens.heroCardGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.sports_esports_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Godot SQL Battle',
                      style: AppTypography.headingMd.copyWith(
                        fontSize: 16,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: hub.connected
                                ? AppColors.emerald500
                                : AppColors.amber500,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            hub.connected
                                ? 'Terhubung · ${hub.totalLevelsInDb} Level · ${hub.totalQuestionsInDb} Soal SQL'
                                : (hub.loading
                                    ? 'Menghubungkan ke Next.js Backend...'
                                    : 'Server offline (${AppConstants.apiBaseUrl})'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: hub.connected
                                  ? AppColors.emerald600
                                  : (isDark
                                      ? DesignTokens.textSecondaryDark
                                      : AppColors.slate500),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (hub.loading && hub.levels.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (!hub.connected && hub.levels.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.amber500.withValues(alpha: 0.14)
                    : AppColors.amber50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? AppColors.amber500.withValues(alpha: 0.35)
                      : AppColors.amber100,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hub.error ??
                        'Tidak dapat terhubung ke Next.js Backend Docker. Pastikan docker compose & adb reverse aktif.',
                    style: AppTypography.bodySm.copyWith(
                      color: isDark
                          ? DesignTokens.textPrimaryDark
                          : AppColors.slate700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PrimaryActionButton(
                    label: 'Coba Hubungkan',
                    icon: Icons.refresh_rounded,
                    onPressed: onRefresh,
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                _MiniStatTile(
                  label: 'Boss',
                  value: '$completedCount/$totalLevels',
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _MiniStatTile(
                  label: 'Menang',
                  value:
                      '${hub.progress.totalWins}/${hub.progress.totalBattles}',
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _MiniStatTile(
                  label: 'Combo',
                  value: 'x${hub.progress.bestStreak}',
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _MiniStatTile(
                  label: 'Total XP',
                  value: '+${hub.progress.totalXpEarned}',
                  isDark: isDark,
                ),
              ],
            ),
            if (nextLevel != null) ...[
              const SizedBox(height: 14),
              PrimaryActionButton(
                label: 'Mainkan Level ${nextLevel!.id} · ${nextLevel!.title}',
                xpReward: nextLevel!.xpReward,
                icon: Icons.play_arrow_rounded,
                onPressed: () => onPlayLevel(nextLevel!),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MiniStatTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _MiniStatTile({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: isDark ? DesignTokens.bgDark : AppColors.slate50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? DesignTokens.borderDark : AppColors.slate100,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: AppTypography.caption.copyWith(
                fontSize: 10,
                color: isDark
                    ? DesignTokens.textSecondaryDark
                    : AppColors.slate400,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySm.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: isDark
                    ? DesignTokens.textPrimaryDark
                    : AppColors.slate800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GodotLevelBannerCard extends StatelessWidget {
  final GodotLevelModel level;
  final VoidCallback onTap;

  const _GodotLevelBannerCard({
    required this.level,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgUrl = level.webBackground.isNotEmpty
        ? '${AppConstants.webAssetsBaseUrl}${level.webBackground}'
        : null;
    final badgeColor = level.completed
        ? const Color(0xFF16A34A)
        : level.unlocked
            ? const Color(0xFF0284C7)
            : const Color(0xFF475569);
    final badgeLabel = level.completed
        ? 'SELESAI'
        : level.unlocked
            ? 'TERBUKA'
            : 'TERKUNCI';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Opacity(
        opacity: level.unlocked ? 1.0 : 0.64,
        child: Container(
          height: 118,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF0B1324),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: level.unlocked
                  ? badgeColor.withValues(alpha: 0.65)
                  : const Color(0xFF334155),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B1324).withValues(alpha: 0.16),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              if (bgUrl != null)
                Positioned.fill(
                  child: Image.network(
                    bgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xFF060B16).withValues(alpha: 0.92),
                        const Color(0xFF060B16).withValues(alpha: 0.72),
                        const Color(0xFF060B16).withValues(alpha: 0.52),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF38BDF8)
                                      .withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'LV ${level.id.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    color: Color(0xFF7DD3FC),
                                    fontFamily: 'monospace',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  badgeLabel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(
                            level.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Boss: ${level.enemyName} (${level.hp} HP) · ${level.questionCount} Soal',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFDE68A),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (level.topics.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              level.topics.take(3).join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFF38BDF8)
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            '+${level.xpReward} XP',
                            style: const TextStyle(
                              color: Color(0xFFE0F2FE),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: level.unlocked
                                ? const Color(0xFF0EA5E9)
                                : Colors.white.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            level.unlocked
                                ? Icons.play_arrow_rounded
                                : Icons.lock_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentBattleHistoryCard extends StatelessWidget {
  final List<GodotBattleSessionModel> sessions;
  final bool isDark;

  const _RecentBattleHistoryCard({
    required this.sessions,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      borderColor: isDark ? DesignTokens.borderDark : AppColors.slate200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_rounded,
                size: 18,
                color: AppColors.brand600,
              ),
              const SizedBox(width: 8),
              Text(
                'Riwayat Pertarungan (Godot · Web · Mobile)',
                style: AppTypography.bodySm.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? DesignTokens.textPrimaryDark
                      : AppColors.slate800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...sessions.take(5).map((s) {
            final srcLabel = s.source == 'godot'
                ? 'Godot'
                : s.source == 'mobile'
                    ? 'Mobile'
                    : 'Web';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    s.won
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 16,
                    color: s.won ? AppColors.emerald500 : AppColors.rose500,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lv.${s.levelId} ${s.enemyName} (${s.accuracyPct}%)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate700,
                      ),
                    ),
                  ),
                  Text(
                    '+${s.xpEarned} XP · $srcLabel',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand600,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
