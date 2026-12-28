import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';
import 'package:sqlquest/shared/models/app_models.dart';
import 'package:sqlquest/shared/widgets/sqlquest_widgets.dart';

import '../../domain/entities/challenge_difficulty.dart';
import '../../domain/entities/sql_challenge_extensions.dart';
import '../mappers/difficulty_style.dart';

/// Kartu satu challenge pada daftar bergaya test-mobile3.
class ChallengeListCard extends StatelessWidget {
  const ChallengeListCard({super.key, required this.challenge});

  final SqlChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final difficultyColor =
        ChallengeDifficulty.fromKey(challenge.difficulty).color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push('/game/challenges/${challenge.id}'),
        padding: const EdgeInsets.all(16),
        borderRadius: 20,
        borderColor: challenge.isCompleted
            ? AppColors.emerald500.withValues(alpha: 0.4)
            : (isDark ? DesignTokens.borderDark : AppColors.slate100),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFC8D7EB).withValues(alpha: 0.32),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(difficultyColor, isDark),
            const SizedBox(height: 8),
            Text(
              challenge.description,
              style: AppTypography.bodySm.copyWith(
                color: isDark
                    ? DesignTokens.textSecondaryDark
                    : AppColors.slate500,
              ),
            ),
            const SizedBox(height: 8),
            _ChallengeLimits(challenge: challenge),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Color difficultyColor, bool isDark) {
    return Row(
      children: [
        _StatusIcon(challenge: challenge, difficultyColor: difficultyColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  StatusPill(
                    label: challenge.difficulty,
                    color: difficultyColor,
                  ),
                  StatusPill(
                    label: '+${challenge.xpReward} XP',
                    color: AppColors.amber600,
                    backgroundColor: isDark
                        ? AppColors.amber500.withValues(alpha: 0.2)
                        : AppColors.amber100,
                  ),
                  if (challenge.supportsBlockMode)
                    StatusPill(
                      label: 'Mode Blok & Teks',
                      color: AppColors.purple600,
                      backgroundColor: isDark
                          ? AppColors.purple500.withValues(alpha: 0.2)
                          : AppColors.purple50,
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                challenge.title,
                style: AppTypography.headingMd.copyWith(
                  fontSize: 15,
                  color: isDark
                      ? DesignTokens.textPrimaryDark
                      : AppColors.slate800,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: AppColors.slate400,
        ),
      ],
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.challenge, required this.difficultyColor});

  final SqlChallengeModel challenge;
  final Color difficultyColor;

  IconData get _icon {
    if (challenge.isCompleted) return Icons.check_circle_rounded;
    if (challenge.supportsBlockMode) return Icons.widgets_rounded;
    return Icons.code_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: challenge.isCompleted
            ? AppColors.emerald50
            : difficultyColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        _icon,
        size: 22,
        color: challenge.isCompleted ? AppColors.emerald500 : difficultyColor,
      ),
    );
  }
}

class _ChallengeLimits extends StatelessWidget {
  const _ChallengeLimits({required this.challenge});

  final SqlChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    final maxAttempts = challenge.maxAttempts;
    final timeLimit = challenge.timeLimitSeconds;

    return Row(
      children: [
        const Icon(Icons.favorite_rounded, size: 13, color: AppColors.rose500),
        const SizedBox(width: 4),
        Text(
          maxAttempts == null
              ? 'Percobaan tak terbatas'
              : 'Maks $maxAttempts percobaan',
          style: AppTypography.caption,
        ),
        if (timeLimit != null) ...[
          const SizedBox(width: 12),
          const Icon(
            Icons.timer_outlined,
            size: 13,
            color: AppColors.slate400,
          ),
          const SizedBox(width: 4),
          Text('${timeLimit ~/ 60} menit', style: AppTypography.caption),
        ],
      ],
    );
  }
}
