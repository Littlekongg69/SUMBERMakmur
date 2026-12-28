import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/sqlquest_widgets.dart';
import '../../domain/godot_battle_models.dart';
import '../godot_battle_provider.dart';

/// Bagian Godot SQL Battle (10 Level Boss Iblis) di halaman tab Game Flutter,
/// tersinkronisasi real-time dengan Next.js Backend, Web, dan Game Godot via PostgreSQL.
class GodotBattleSection extends ConsumerWidget {
  const GodotBattleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = ref.watch(godotBattleHubProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completedCount = hub.progress.completedLevels.length;
    final totalLevels = hub.levels.isNotEmpty ? hub.levels.length : 10;

    return AppCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      borderColor: isDark ? DesignTokens.borderDark : AppColors.brand200,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: AppColors.brand500.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.brand500.withValues(alpha: 0.2)
                      : AppColors.brand50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.sports_esports_rounded,
                  color: AppColors.brand500,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Godot SQL Battle (10 Level)',
                      style: AppTypography.headingMd.copyWith(
                        fontSize: 15,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hub.connected
                          ? 'Terhubung Next.js + PostgreSQL · ${hub.totalLevelsInDb} Level · ${hub.totalQuestionsInDb} Soal'
                          : (hub.loading
                              ? 'Menghubungkan ke Next.js Backend...'
                              : 'Backend Docker offline (${AppConstants.apiBaseUrl})'),
                      style: AppTypography.caption.copyWith(
                        color: hub.connected
                            ? AppColors.emerald600
                            : (isDark
                                ? DesignTokens.textSecondaryDark
                                : AppColors.slate500),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Sync Progress',
                icon: const Icon(
                  Icons.sync_rounded,
                  size: 20,
                  color: AppColors.brand600,
                ),
                onPressed: () =>
                    ref.read(godotBattleHubProvider.notifier).refresh(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hub.loading && hub.levels.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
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
                        'Backend Next.js belum terjangkau. Jalankan docker compose up -d.',
                    style: AppTypography.bodySm.copyWith(
                      color: isDark
                          ? DesignTokens.textPrimaryDark
                          : AppColors.slate700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () =>
                        ref.read(godotBattleHubProvider.notifier).refresh(),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Coba Hubungkan'),
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                _MiniStat(
                  label: 'Boss',
                  value: '$completedCount/$totalLevels',
                ),
                const SizedBox(width: 8),
                _MiniStat(
                  label: 'Menang',
                  value: '${hub.progress.totalWins}/${hub.progress.totalBattles}',
                ),
                const SizedBox(width: 8),
                _MiniStat(
                  label: 'Combo',
                  value: 'x${hub.progress.bestStreak}',
                ),
                const SizedBox(width: 8),
                _MiniStat(
                  label: 'XP',
                  value: '+${hub.progress.totalXpEarned}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 168,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: hub.levels.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final lvl = hub.levels[index];
                  return _GodotLevelCard(
                    level: lvl,
                    onTap: lvl.unlocked
                        ? () => context.push('/game/godot-battle/${lvl.id}')
                        : null,
                  );
                },
              ),
            ),
            if (hub.recentSessions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Riwayat Sync (Godot · Web · Mobile)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              ...hub.recentSessions.take(3).map((s) {
                final srcLabel = s.source == 'godot'
                    ? 'Godot'
                    : s.source == 'mobile'
                        ? 'Mobile'
                        : 'Web';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        s.won
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 15,
                        color: s.won ? Colors.green : Colors.redAccent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Lv.${s.levelId} ${s.enemyName} (${s.accuracyPct}%)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Text(
                        '+${s.xpEarned} XP · $srcLabel',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: DesignTokens.primaryLight,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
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
            const SizedBox(height: 2),
            Text(
              value,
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

class _GodotLevelCard extends StatelessWidget {
  final GodotLevelModel level;
  final VoidCallback? onTap;

  const _GodotLevelCard({required this.level, this.onTap});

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
      borderRadius: BorderRadius.circular(14),
      child: Opacity(
        opacity: level.unlocked ? 1.0 : 0.62,
        child: Container(
          width: 215,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: level.unlocked
                  ? badgeColor.withValues(alpha: 0.7)
                  : const Color(0xFF334155),
            ),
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
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.38),
                        Colors.black.withValues(alpha: 0.90),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'LV ${level.id.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: Color(0xFF7DD3FC),
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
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
                    const Spacer(),
                    Text(
                      level.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Boss: ${level.enemyName} (${level.hp} HP)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFFDE68A),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${level.questionCount} Soal · +${level.xpReward} XP',
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 10.5,
                          ),
                        ),
                        Icon(
                          level.unlocked
                              ? Icons.play_circle_fill_rounded
                              : Icons.lock_rounded,
                          color: level.unlocked
                              ? const Color(0xFF38BDF8)
                              : Colors.white38,
                          size: 20,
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
