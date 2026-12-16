import 'package:flutter/material.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';
import 'package:sqlquest/shared/models/app_models.dart';
import 'package:sqlquest/shared/widgets/sqlquest_widgets.dart';

/// Kartu petunjuk soal bergaya test-mobile3 dengan label biaya XP (AC-09).
class HintsCard extends StatelessWidget {
  const HintsCard({
    super.key,
    required this.challenge,
    required this.penaltyXp,
    required this.onUnlockNext,
  });

  final SqlChallengeModel challenge;
  final int penaltyXp;
  final VoidCallback onUnlockNext;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final opened = challenge.hintsOpened;
    final total = challenge.hints.length;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      borderColor: isDark ? DesignTokens.borderDark : AppColors.slate200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('💡', style: TextStyle(fontSize: 15)),
                  const SizedBox(width: 8),
                  Text(
                    'Petunjuk Soal ($opened/$total)',
                    style: AppTypography.bodySm.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? DesignTokens.textPrimaryDark
                          : AppColors.slate700,
                    ),
                  ),
                ],
              ),
              if (opened < total)
                TextButton.icon(
                  onPressed: onUnlockNext,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.amber600,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                  icon: const Icon(Icons.lock_open_rounded, size: 15),
                  label: Text(
                    'Buka (-$penaltyXp XP)',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.amber600,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          for (var i = 0; i < opened; i++)
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: i == 0 ? 10 : 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.brand500.withValues(alpha: 0.14)
                    : AppColors.brand50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? AppColors.brand500.withValues(alpha: 0.35)
                      : AppColors.brand200,
                ),
              ),
              child: Text(
                'Hint ${i + 1}: ${challenge.hints[i]}',
                style: AppTypography.bodySm.copyWith(
                  color: isDark
                      ? DesignTokens.textPrimaryDark
                      : AppColors.brand600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
