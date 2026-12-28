import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/utils/sql_sandbox_engine.dart';
import '../models/app_models.dart';

/// AppCard diselaraskan dengan gaya kartu lunak test-mobile3 (borderRadius 20/24, shadow slate halus).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double borderWidth;
  final Gradient? gradient;
  final Color? backgroundColor;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.borderColor,
    this.borderWidth = 1.0,
    this.gradient,
    this.backgroundColor,
    this.borderRadius = DesignTokens.cardRadius,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorder = isDark ? DesignTokens.borderDark : AppColors.slate100;
    final defaultBg =
        backgroundColor ?? (isDark ? DesignTokens.surfaceDark : Colors.white);

    final content = Container(
      padding: padding ?? const EdgeInsets.all(DesignTokens.cardPadding),
      decoration: BoxDecoration(
        color: gradient == null ? defaultBg : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? defaultBorder,
          width: borderWidth,
        ),
        boxShadow: boxShadow ??
            (isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF94A3B8).withValues(alpha: 0.10),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]),
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// XpProgressBar dengan gaya progress bar halus test-mobile3.
class XpProgressBar extends StatelessWidget {
  final double progress;
  final String? leftLabel;
  final String? rightLabel;
  final Color? color;
  final Color? trackColor;
  final double height;

  const XpProgressBar({
    super.key,
    required this.progress,
    this.leftLabel,
    this.rightLabel,
    this.color,
    this.trackColor,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clamped = progress.clamp(0.0, 1.0);
    final activeColor = color ?? AppColors.brand500;
    final bgTrack = trackColor ??
        (isDark ? DesignTokens.borderDark : AppColors.slate100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leftLabel != null || rightLabel != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (leftLabel != null)
                Text(
                  leftLabel!,
                  style: AppTypography.bodySm.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate800,
                  ),
                ),
              if (rightLabel != null)
                Text(
                  rightLabel!,
                  style: AppTypography.caption.copyWith(
                    color: isDark
                        ? DesignTokens.textSecondaryDark
                        : AppColors.slate500,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: clamped),
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: height,
                backgroundColor: bgTrack,
                valueColor: AlwaysStoppedAnimation<Color>(activeColor),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// StreakChip bergaya pill amber hangat dari test-mobile3.
class StreakChip extends StatelessWidget {
  final int streakDays;
  final bool inverted;

  const StreakChip({
    super.key,
    required this.streakDays,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: inverted
            ? Colors.white.withValues(alpha: 0.18)
            : AppColors.amber50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: inverted
              ? Colors.white.withValues(alpha: 0.35)
              : AppColors.amber100,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            '$streakDays Hari',
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: inverted ? Colors.white : AppColors.amber600,
            ),
          ),
        ],
      ),
    );
  }
}

/// StatTile bergaya kartu metrik test-mobile3 (icon box tinted 42x42, borderRadius 14).
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? accentColor;
  final Color? iconBgColor;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.accentColor,
    this.iconBgColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = accentColor ?? AppColors.brand500;
    final bg = iconBgColor ?? color.withValues(alpha: isDark ? 0.2 : 0.12);

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: const Color(0xFF94A3B8).withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 3),
              ),
            ],
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headingMd.copyWith(
                    fontSize: 16,
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: isDark
                        ? DesignTokens.textSecondaryDark
                        : AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// WeekStreakRow: kalender streak mingguan (Sen–Min) real dari PostgreSQL.
class WeekStreakRow extends StatelessWidget {
  final List<bool> activeDays;
  final int currentStreak;
  final int? longestStreak;

  const WeekStreakRow({
    super.key,
    required this.activeDays,
    required this.currentStreak,
    this.longestStreak,
  });

  static const List<String> _dayLabels = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
    final completedToday =
        todayIndex < activeDays.length && activeDays[todayIndex];

    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.amber500.withValues(alpha: 0.16)
                      : AppColors.amber50,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.amber500,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Streak $currentStreak Hari',
                      style: AppTypography.headingMd.copyWith(
                        fontSize: 14.5,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    Text(
                      completedToday
                          ? 'Aktif hari ini · Pertahankan!'
                          : 'Selesaikan 1 aktivitas hari ini',
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        color: completedToday
                            ? AppColors.emerald600
                            : (isDark
                                ? DesignTokens.textSecondaryDark
                                : AppColors.slate500),
                      ),
                    ),
                  ],
                ),
              ),
              if (longestStreak != null && longestStreak! > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? DesignTokens.bgDark : AppColors.slate100,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Rekor ${longestStreak}h',
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? DesignTokens.textSecondaryDark
                          : AppColors.slate600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final completed =
                  index < activeDays.length && activeDays[index];
              final isToday = index == todayIndex;
              return Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: completed
                          ? AppColors.emerald500
                          : isToday
                              ? (isDark
                                  ? AppColors.brand500.withValues(alpha: 0.16)
                                  : AppColors.brand50)
                              : (isDark
                                  ? DesignTokens.bgDark
                                  : AppColors.slate50),
                      shape: BoxShape.circle,
                      border: completed
                          ? null
                          : Border.all(
                              color: isToday
                                  ? AppColors.brand500
                                  : (isDark
                                      ? DesignTokens.borderDark
                                      : AppColors.slate200),
                              width: isToday ? 1.8 : 1.0,
                            ),
                    ),
                    child: completed
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          )
                        : Center(
                            child: Container(
                              width: isToday ? 7 : 5,
                              height: isToday ? 7 : 5,
                              decoration: BoxDecoration(
                                color: isToday
                                    ? AppColors.brand500
                                    : AppColors.slate300,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _dayLabels[index],
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: isToday
                          ? AppColors.brand600
                          : completed
                              ? (isDark
                                  ? DesignTokens.textPrimaryDark
                                  : AppColors.slate700)
                              : AppColors.slate400,
                      fontWeight:
                          isToday || completed ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// StatusPill bergaya badge lembut dari test-mobile3.
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final Color? borderColor;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// ModuleCard diselaraskan dengan LearnScreen & HomeScreen pada test-mobile3.
class ModuleCard extends StatelessWidget {
  final ModuleModel module;
  final VoidCallback onTap;

  const ModuleCard({
    super.key,
    required this.module,
    required this.onTap,
  });

  IconData _iconForPosition(int pos) {
    switch (pos) {
      case 1:
        return Icons.storage_rounded;
      case 2:
        return Icons.filter_alt_rounded;
      case 3:
        return Icons.code_rounded;
      case 4:
        return Icons.hub_rounded;
      case 5:
        return Icons.view_in_ar_rounded;
      default:
        return Icons.table_chart_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = module.status;
    final isCompleted = status == 'completed';
    final isInProgress = status == 'in_progress';
    final isLocked = status == 'locked';

    final moduleCode = 'MODUL ${module.position.toString().padLeft(2, '0')}';
    final statusLabel = isCompleted
        ? 'Selesai'
        : isInProgress
            ? 'Sedang berjalan'
            : isLocked
                ? 'Belum mulai'
                : 'Tersedia';

    final iconBg = isDark
        ? (isLocked
            ? AppColors.slate700
            : AppColors.brand500.withValues(alpha: 0.2))
        : (isLocked ? AppColors.purple50 : AppColors.brand50);
    final iconColor = isLocked
        ? AppColors.indigo500
        : (isInProgress ? AppColors.brand600 : AppColors.brand500);

    if (isInProgress) {
      return AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        borderRadius: 20,
        borderColor: AppColors.brand400,
        borderWidth: 1.5,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.brand500.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _iconForPosition(module.position),
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusPill(
                            label: moduleCode,
                            color: AppColors.brand600,
                            backgroundColor: isDark
                                ? AppColors.brand500.withValues(alpha: 0.2)
                                : AppColors.brand50,
                          ),
                          StatusPill(
                            label: statusLabel,
                            color: AppColors.brand600,
                            backgroundColor: isDark
                                ? AppColors.brand500.withValues(alpha: 0.2)
                                : AppColors.brand50,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${module.worldLabel}: ${module.title}',
                        style: AppTypography.headingMd.copyWith(
                          fontSize: 15,
                          color: isDark
                              ? DesignTokens.textPrimaryDark
                              : AppColors.slate800,
                        ),
                      ),
                      Text(
                        '${module.estimatedMinutes} menit · ${module.lessons.length} lesson',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.brand500,
                  size: 14,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (module.progressPercent / 100.0).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor:
                          isDark ? DesignTokens.borderDark : AppColors.slate100,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.brand500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${module.progressPercent}%',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.brand600,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brand500,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 44),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lanjutkan Belajar',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      borderColor: isDark ? DesignTokens.borderDark : AppColors.slate100,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: const Color(0xFFC8D7EB).withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _iconForPosition(module.position),
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusPill(
                      label: moduleCode,
                      color: isCompleted
                          ? AppColors.emerald600
                          : AppColors.slate500,
                      backgroundColor: isCompleted
                          ? (isDark
                              ? AppColors.emerald500.withValues(alpha: 0.2)
                              : AppColors.emerald50)
                          : (isDark
                              ? DesignTokens.borderDark
                              : AppColors.slate100),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: AppTypography.caption.copyWith(
                        color: isCompleted
                            ? AppColors.emerald600
                            : AppColors.slate400,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${module.worldLabel}: ${module.title}',
                  style: AppTypography.headingMd.copyWith(
                    fontSize: 14,
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isCompleted
                      ? '${module.estimatedMinutes} menit · Sudah Diselesaikan'
                      : '${module.estimatedMinutes} menit · ${module.lessons.length} lesson',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isCompleted)
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.emerald500,
              size: 22,
            )
          else if (isLocked)
            const Icon(
              Icons.lock_rounded,
              color: AppColors.slate300,
              size: 20,
            )
          else
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.slate400,
              size: 14,
            ),
        ],
      ),
    );
  }
}

/// MissionBanner bergaya Daily Challenge Card dari test-mobile3.
class MissionBanner extends StatelessWidget {
  final DailyMissionModel mission;
  final VoidCallback onTap;

  const MissionBanner({
    super.key,
    required this.mission,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDone = mission.status == 'completed';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: const Color(0xFF94A3B8).withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 3),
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
                  color: isDark
                      ? AppColors.purple500.withValues(alpha: 0.2)
                      : AppColors.purple100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.psychology_alt_rounded,
                  color: AppColors.purple600,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Tantangan Harian',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headingMd.copyWith(
                              color: isDark
                                  ? DesignTokens.textPrimaryDark
                                  : AppColors.slate800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amber100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${mission.xpReward} XP',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.amber600,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mission.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        color: isDark
                            ? DesignTokens.textSecondaryDark
                            : AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.slate400,
              ),
            ],
          ),
          const SizedBox(height: 12),
          XpProgressBar(
            progress: mission.progressRatio,
            leftLabel: isDone ? 'Selesai!' : 'Progress Misi',
            rightLabel: '${mission.progress} / ${mission.target}',
            height: 6,
            color: isDone ? AppColors.emerald500 : AppColors.purple500,
          ),
        ],
      ),
    );
  }
}

/// HeartsIndicator bergaya pill putih dengan ikon hati dari test-mobile3.
class HeartsIndicator extends StatelessWidget {
  final int remainingHearts;
  final int maxHearts;

  const HeartsIndicator({
    super.key,
    required this.remainingHearts,
    this.maxHearts = 5,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = maxHearts.clamp(1, 5);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? DesignTokens.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? DesignTokens.borderDark : AppColors.slate200,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(total, (index) {
          final filled = index < remainingHearts;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              filled ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 15,
              color: filled ? AppColors.rose500 : AppColors.slate300,
            ),
          );
        }),
      ),
    );
  }
}

/// TableDataCard sesuai desain Database Preview Table pada test-mobile3.
class TableDataCard extends StatelessWidget {
  final SandboxTable table;

  const TableDataCard({
    super.key,
    required this.table,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Text('🗄️', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      'TABEL: ',
                      style: AppTypography.code.copyWith(
                        color: isDark
                            ? DesignTokens.textSecondaryDark
                            : AppColors.slate700,
                        fontSize: 11,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        table.name,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.code.copyWith(
                          color: AppColors.brand600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark ? DesignTokens.borderDark : AppColors.slate100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${table.rows.length} Baris Data',
                  style: AppTypography.caption.copyWith(fontSize: 10),
                ),
              ),
            ],
          ),
          Divider(
            height: 18,
            color: isDark ? DesignTokens.borderDark : AppColors.slate100,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 34,
              dataRowMinHeight: 30,
              dataRowMaxHeight: 36,
              columnSpacing: 18,
              horizontalMargin: 6,
              dividerThickness: 0.6,
              headingRowColor: const WidgetStatePropertyAll(Colors.transparent),
              columns: List.generate(table.columns.length, (i) {
                final col = table.columns[i];
                final isIdCol = i == 0;
                return DataColumn(
                  label: Text(
                    col.toUpperCase(),
                    style: AppTypography.caption.copyWith(
                      color: isIdCol ? AppColors.amber600 : AppColors.slate400,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                );
              }),
              rows: table.rows
                  .map(
                    (row) => DataRow(
                      cells: List.generate(row.length, (i) {
                        final cell = row[i];
                        final formatted = SqlSandboxEngine.formatCellValue(cell);
                        final isNumeric = cell is num;
                        final isNameCol = i == 1;
                        return DataCell(
                          Text(
                            formatted,
                            style: isNameCol
                                ? AppTypography.bodySm.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? DesignTokens.textPrimaryDark
                                        : AppColors.slate800,
                                  )
                                : AppTypography.code.copyWith(
                                    fontSize: 12,
                                    color: isNumeric
                                        ? (isDark
                                            ? DesignTokens.textSecondaryDark
                                            : AppColors.slate500)
                                        : (isDark
                                            ? DesignTokens.textPrimaryDark
                                            : AppColors.slate600),
                                  ),
                          ),
                        );
                      }),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// SqlBlockChip bergaya token blok & tombol 3D dari test-mobile3.
class SqlBlockChip extends StatelessWidget {
  final SqlBlockItem block;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool isPaletteButton;
  final bool canRemove;

  const SqlBlockChip({
    super.key,
    required this.block,
    this.onTap,
    this.isSelected = false,
    this.isPaletteButton = false,
    this.canRemove = false,
  });

  ({Color bg, Color shadow, Color fg}) get _paletteColors {
    switch (block.type) {
      case SqlBlockType.keyword:
        return (
          bg: AppColors.brand500,
          shadow: AppColors.brand600,
          fg: Colors.white,
        );
      case SqlBlockType.column:
        return (
          bg: AppColors.purple100,
          shadow: AppColors.purple500.withValues(alpha: 0.45),
          fg: AppColors.purple600,
        );
      case SqlBlockType.table:
        return (
          bg: AppColors.amber500,
          shadow: AppColors.amber600,
          fg: Colors.white,
        );
      case SqlBlockType.operatorType:
        return (
          bg: AppColors.rose100,
          shadow: AppColors.rose500.withValues(alpha: 0.45),
          fg: AppColors.rose600,
        );
      case SqlBlockType.value:
        return (
          bg: const Color(0xFFCCFBF1),
          shadow: const Color(0xFF0F766E).withValues(alpha: 0.45),
          fg: const Color(0xFF0F766E),
        );
      case SqlBlockType.closing:
        return (
          bg: AppColors.slate700,
          shadow: AppColors.slate900,
          fg: Colors.white,
        );
    }
  }

  Color get _solidBg {
    switch (block.type) {
      case SqlBlockType.keyword:
        return AppColors.brand500;
      case SqlBlockType.column:
        return AppColors.purple500;
      case SqlBlockType.table:
        return AppColors.amber500;
      case SqlBlockType.operatorType:
        return AppColors.rose500;
      case SqlBlockType.value:
        return AppColors.emerald500;
      case SqlBlockType.closing:
        return AppColors.slate700;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isPaletteButton) {
      final style = _paletteColors;
      return Opacity(
        opacity: isSelected ? 0.38 : 1.0,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isSelected ? null : onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              constraints: const BoxConstraints(minHeight: 38, minWidth: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: style.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border(
                  bottom: BorderSide(color: style.shadow, width: 3),
                ),
              ),
              child: Text(
                block.text,
                style: AppTypography.code.copyWith(
                  color: style.fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: _solidBg,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                block.text,
                style: AppTypography.code.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              if (canRemove) ...[
                const SizedBox(width: 5),
                const Text(
                  '×',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// SqlBlockBuilder sesuai desain Query Builder Canvas & 3D Palette test-mobile3.
class SqlBlockBuilder extends StatelessWidget {
  final int slotCount;
  final List<SqlBlockItem?> filledSlots;
  final List<SqlBlockItem> availableBlocks;
  final ValueChanged<int> onRemoveSlot;
  final ValueChanged<SqlBlockItem> onSelectBlock;
  final VoidCallback onClearAll;

  const SqlBlockBuilder({
    super.key,
    required this.slotCount,
    required this.filledSlots,
    required this.availableBlocks,
    required this.onRemoveSlot,
    required this.onSelectBlock,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final usedIds =
        filledSlots.whereType<SqlBlockItem>().map((b) => b.id).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SQL Query Builder Canvas
        AppCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 20,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text('🪄', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(
                        'Susun Query SQL-mu',
                        style: AppTypography.headingMd.copyWith(
                          fontSize: 14,
                          color: isDark
                              ? DesignTokens.textPrimaryDark
                              : AppColors.slate800,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: onClearAll,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: AppColors.rose500,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'Hapus',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.rose500,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? DesignTokens.bgDark : AppColors.slate50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? DesignTokens.borderDark : AppColors.slate200,
                  ),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: List.generate(slotCount, (index) {
                    final item =
                        index < filledSlots.length ? filledSlots[index] : null;
                    if (item != null) {
                      return SqlBlockChip(
                        block: item,
                        canRemove: true,
                        onTap: () => onRemoveSlot(index),
                      );
                    }
                    final isClosingSlot = index == slotCount - 1;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isClosingSlot
                            ? (isDark
                                ? DesignTokens.surfaceDark
                                : AppColors.slate100)
                            : (isDark
                                ? AppColors.brand500.withValues(alpha: 0.14)
                                : AppColors.brand50),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isClosingSlot
                              ? AppColors.slate400
                              : AppColors.brand500,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        isClosingSlot ? ';' : '?',
                        style: AppTypography.code.copyWith(
                          color: isClosingSlot
                              ? AppColors.slate400
                              : AppColors.brand500,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Ketuk blok di bawah untuk melengkapi query',
                  style: AppTypography.caption.copyWith(
                    fontStyle: FontStyle.italic,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // SQL Options Palette
        AppCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 20,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('🧰', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    'Pilihan Blok SQL',
                    style: AppTypography.headingMd.copyWith(
                      fontSize: 14,
                      color: isDark
                          ? DesignTokens.textPrimaryDark
                          : AppColors.slate800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: availableBlocks.map((block) {
                  final isUsed = usedIds.contains(block.id);
                  return SqlBlockChip(
                    block: block,
                    isPaletteButton: true,
                    isSelected: isUsed,
                    onTap: isUsed ? null : () => onSelectBlock(block),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// PrimaryActionButton bergaya tombol 3D emerald dari test-mobile3 (shadow bawah + pill XP).
class PrimaryActionButton extends StatelessWidget {
  final String label;
  final int? xpReward;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  const PrimaryActionButton({
    super.key,
    required this.label,
    this.xpReward,
    this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = !isLoading && onPressed != null;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: enabled
            ? const [
                BoxShadow(
                  color: Color(0xFF057D51),
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.emerald500,
            disabledBackgroundColor: AppColors.slate300,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white70,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 22),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headingMd.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (xpReward != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: enabled
                              ? AppColors.emerald600
                              : AppColors.slate400,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: enabled
                                ? AppColors.emerald100
                                : Colors.white30,
                          ),
                        ),
                        child: Text(
                          '+$xpReward XP',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// BadgeTile bergaya kartu pastel dengan ikon bulat putih dari test-mobile3.
class BadgeTile extends StatelessWidget {
  final AchievementModel achievement;
  final VoidCallback? onTap;

  const BadgeTile({
    super.key,
    required this.achievement,
    this.onTap,
  });

  ({IconData icon, Color bg, Color accent}) get _style {
    switch (achievement.iconName) {
      case 'menu_book':
        return (
          icon: Icons.menu_book_rounded,
          bg: AppColors.brand50,
          accent: AppColors.brand600,
        );
      case 'terminal':
        return (
          icon: Icons.terminal_rounded,
          bg: AppColors.indigo50,
          accent: AppColors.indigo600,
        );
      case 'sports_esports':
        return (
          icon: Icons.sports_esports_rounded,
          bg: AppColors.purple50,
          accent: AppColors.purple600,
        );
      case 'workspace_premium':
        return (
          icon: Icons.workspace_premium_rounded,
          bg: AppColors.amber50,
          accent: AppColors.amber600,
        );
      case 'local_fire_department':
        return (
          icon: Icons.local_fire_department_rounded,
          bg: const Color(0xFFFFF7ED),
          accent: const Color(0xFFEA580C),
        );
      case 'military_tech':
        return (
          icon: Icons.military_tech_rounded,
          bg: AppColors.emerald50,
          accent: AppColors.emerald600,
        );
      default:
        return (
          icon: Icons.emoji_events_rounded,
          bg: AppColors.amber50,
          accent: AppColors.amber600,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unlocked = achievement.isUnlocked;
    final s = _style;
    final cardBg = unlocked
        ? (isDark ? s.accent.withValues(alpha: 0.16) : s.bg)
        : (isDark ? DesignTokens.surfaceDark : AppColors.slate100);
    final borderCol = unlocked
        ? s.accent.withValues(alpha: 0.30)
        : (isDark ? DesignTokens.borderDark : AppColors.slate200);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 112, maxWidth: 132),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderCol),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? (isDark ? DesignTokens.surfaceDark : Colors.white)
                        : (isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate200),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    unlocked ? s.icon : Icons.lock_rounded,
                    color: unlocked ? s.accent : AppColors.slate400,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  achievement.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    color: unlocked
                        ? (isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800)
                        : AppColors.slate500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  unlocked ? '+${achievement.xpReward} XP' : 'Terkunci',
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: unlocked ? s.accent : AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// SettingsListTile bergaya menu profil test-mobile3 (kotak ikon pastel 36x36).
class SettingsListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? iconBgColor;

  const SettingsListTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.iconBgColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = iconColor ?? AppColors.brand600;
    final bg = iconBgColor ?? color.withValues(alpha: isDark ? 0.18 : 0.12);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.bodySm.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: isDark ? DesignTokens.textPrimaryDark : AppColors.slate800,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                fontSize: 11,
                color: isDark
                    ? DesignTokens.textSecondaryDark
                    : AppColors.slate400,
              ),
            )
          : null,
      trailing: trailing ??
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.slate300,
          ),
    );
  }
}

/// AppBottomNav sesuai MainNavigationShell dari test-mobile3 (pill brand100 aktif + shadow halus).
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final AppStrings strings;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? DesignTokens.surfaceDark : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark
                ? DesignTokens.borderDark
                : AppColors.slate200.withValues(alpha: 0.8),
            width: 1,
          ),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context,
              index: 0,
              icon: Icons.home_rounded,
              label: strings.homeTab,
              isActive: currentIndex == 0,
              isDark: isDark,
            ),
            _buildNavItem(
              context,
              index: 1,
              icon: Icons.auto_stories_rounded,
              label: strings.learnTab,
              isActive: currentIndex == 1,
              isDark: isDark,
            ),
            _buildNavItem(
              context,
              index: 2,
              icon: Icons.sports_esports_rounded,
              label: strings.gameTab,
              isActive: currentIndex == 2,
              isDark: isDark,
            ),
            _buildNavItem(
              context,
              index: 3,
              icon: Icons.person_rounded,
              label: strings.profileTab,
              isActive: currentIndex == 3,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
    required bool isDark,
  }) {
    final activePill = isDark
        ? AppColors.brand500.withValues(alpha: 0.22)
        : AppColors.brand100;
    final activeColor = isDark ? AppColors.brand400 : AppColors.brand600;
    final inactiveColor = AppColors.slate400;

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isActive ? activePill : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: isActive ? activeColor : inactiveColor,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ScreenStateWrapper sesuai MOB-02, Bagian 36, & AC-19.
class ScreenStateWrapper extends StatelessWidget {
  final ScreenSimulatedState state;
  final Widget child;
  final String emptyMessage;
  final VoidCallback onRetry;

  const ScreenStateWrapper({
    super.key,
    required this.state,
    required this.child,
    this.emptyMessage = 'Belum ada data tersedia.',
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case ScreenSimulatedState.loading:
        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            return Container(
              height: index == 0 ? 128 : 92,
              decoration: BoxDecoration(
                color: AppColors.slate200.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
              ),
            );
          },
        );
      case ScreenSimulatedState.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.inbox_outlined,
                  size: 56,
                  color: AppColors.slate400,
                ),
                const SizedBox(height: 12),
                Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: AppTypography.headingMd,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Muat Ulang'),
                ),
              ],
            ),
          ),
        );
      case ScreenSimulatedState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 56,
                  color: AppColors.rose500,
                ),
                const SizedBox(height: 12),
                Text(
                  'Terjadi kesalahan. Coba lagi sebentar lagi.',
                  textAlign: TextAlign.center,
                  style: AppTypography.headingMd,
                ),
                const SizedBox(height: 4),
                Text(
                  'Request ID: req_sqlq_500_demo',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      case ScreenSimulatedState.offline:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.amber100,
              child: Row(
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 18,
                    color: AppColors.amber600,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Tidak ada koneksi internet. Menampilkan konten cache.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onRetry,
                    child: const Text('Online'),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        );
      case ScreenSimulatedState.normal:
        return child;
    }
  }
}
