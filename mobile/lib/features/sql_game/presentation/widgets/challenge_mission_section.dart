import 'package:flutter/material.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';
import 'package:sqlquest/shared/models/app_models.dart';
import 'package:sqlquest/shared/widgets/sqlquest_widgets.dart';

/// Bagian informasi challenge bergaya test-mobile3: breadcrumb pill biru, kartu misi
/// berikon amber + objective emerald, serta tabel preview.
class ChallengeMissionSection extends StatelessWidget {
  const ChallengeMissionSection({
    super.key,
    required this.challenge,
    this.remainingSeconds,
  });

  final SqlChallengeModel challenge;
  final int? remainingSeconds;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ContextChips(challenge: challenge, remainingSeconds: remainingSeconds),
        const SizedBox(height: 12),
        _MissionCard(challenge: challenge),
        const SizedBox(height: 12),
        for (final table in challenge.tables)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TableDataCard(table: table),
          ),
      ],
    );
  }
}

class _ContextChips extends StatelessWidget {
  const _ContextChips({required this.challenge, this.remainingSeconds});

  final SqlChallengeModel challenge;
  final int? remainingSeconds;

  static const int _urgentThresholdSeconds = 60;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final seconds = remainingSeconds;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.brand500.withValues(alpha: 0.2)
                : AppColors.brand100.withValues(alpha: 0.7),
            border: Border.all(
              color: isDark
                  ? AppColors.brand500.withValues(alpha: 0.4)
                  : AppColors.brand200,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.brand600,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  challenge.questContext.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.brand600,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.emerald500,
              size: 14,
            ),
            const SizedBox(width: 3),
            Text(
              challenge.difficulty,
              style: AppTypography.caption.copyWith(
                color: AppColors.emerald600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (seconds != null)
          StatusPill(
            label: 'Waktu: ${_formatCountdown(seconds)}',
            color: seconds < _urgentThresholdSeconds
                ? AppColors.rose600
                : AppColors.emerald600,
            backgroundColor: seconds < _urgentThresholdSeconds
                ? AppColors.rose50
                : AppColors.emerald50,
          ),
      ],
    );
  }

  static String _formatCountdown(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.challenge});

  final SqlChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.amber500,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: const Text('🔍', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title,
                      style: AppTypography.headingMd.copyWith(
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      challenge.description,
                      style: AppTypography.bodySm.copyWith(
                        color: isDark
                            ? DesignTokens.textSecondaryDark
                            : AppColors.slate600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.emerald500.withValues(alpha: 0.14)
                  : AppColors.emerald50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? AppColors.emerald500.withValues(alpha: 0.3)
                    : AppColors.emerald100,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🎯', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    challenge.objective,
                    style: AppTypography.bodySm.copyWith(
                      color: isDark
                          ? DesignTokens.textPrimaryDark
                          : AppColors.slate700,
                      fontWeight: FontWeight.w600,
                    ),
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
