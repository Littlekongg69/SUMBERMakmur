import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';
import 'package:sqlquest/shared/models/app_models.dart';
import 'package:sqlquest/shared/models/app_state_provider.dart';
import 'package:sqlquest/shared/widgets/sqlquest_widgets.dart';

import '../domain/entities/challenge_difficulty.dart';
import 'controllers/challenge_list_providers.dart';
import 'controllers/difficulty_filter_controller.dart';
import 'widgets/challenge_list_card.dart';
import 'widgets/difficulty_filter_bar.dart';
import 'widgets/sql_game_header.dart';

/// Bagian 19 & 37:
/// Layar daftar SQL Game dengan arsitektur modular + desain visual Quest dari test-mobile3.
class SqlGameScreen extends ConsumerWidget {
  const SqlGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filter = ref.watch(difficultyFilterProvider);
    final allChallenges = ref.watch(
      challengeListProvider(ChallengeDifficulty.all),
    );
    final visibleChallenges = ref.watch(challengeListProvider(filter));
    final screenState = ref.watch(
      appStateProvider.select((s) => s.simulatedState),
    );
    final featured = allChallenges.isNotEmpty
        ? allChallenges.firstWhere(
            (c) => !c.isCompleted,
            orElse: () => allChallenges.first,
          )
        : null;

    return Scaffold(
      backgroundColor: isDark ? DesignTokens.bgDark : AppColors.questBackground,
      body: SafeArea(
        child: ScreenStateWrapper(
          state: screenState,
          emptyMessage: 'Belum ada challenge tersedia.',
          onRetry: () => ref
              .read(appStateProvider.notifier)
              .setSimulatedState(ScreenSimulatedState.normal),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              SqlGameHeader(
                completedCount:
                    allChallenges.where((c) => c.isCompleted).length,
                totalCount: allChallenges.length,
              ),
              if (featured != null) ...[
                const SizedBox(height: 16),
                _FeaturedQuestCard(challenge: featured, isDark: isDark),
              ],
              const SizedBox(height: 16),
              DifficultyFilterBar(
                selected: filter,
                onSelected: ref.read(difficultyFilterProvider.notifier).select,
              ),
              const SizedBox(height: 14),
              for (final challenge in visibleChallenges)
                ChallengeListCard(challenge: challenge),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedQuestCard extends StatelessWidget {
  const _FeaturedQuestCard({required this.challenge, required this.isDark});

  final SqlChallengeModel challenge;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push('/game/challenges/${challenge.id}'),
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      borderColor: AppColors.brand200,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: AppColors.brand500.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brand100.withValues(alpha: 0.75),
                  border: Border.all(color: AppColors.brand200),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.brand600,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'MISI AKTIF',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.brand600,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: '+${challenge.xpReward} XP',
                color: AppColors.amber600,
                backgroundColor: AppColors.amber100,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 14),
          PrimaryActionButton(
            label: 'Mainkan Quest Sekarang',
            xpReward: challenge.xpReward,
            icon: Icons.play_arrow_rounded,
            onPressed: () => context.push('/game/challenges/${challenge.id}'),
          ),
        ],
      ),
    );
  }
}
