import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/models/app_models.dart';
import '../../../shared/models/app_state_provider.dart';
import '../../../shared/models/seed_data.dart';
import '../../../shared/widgets/sqlquest_widgets.dart';

/// Layar Beranda dengan desain UI dari test-mobile3, terhubung penuh ke state & routing SQLQuest.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final user = state.user;
    final strings = state.strings;
    final activePath = state.activePath;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final totalMods = activePath.modules.length;
    final doneMods = activePath.completedModules;
    final modPercent =
        totalMods == 0 ? 0 : ((doneMods / totalMods) * 100).round();

    final primaryMission = state.dailyMissions.firstWhere(
      (m) => m.status != 'completed',
      orElse: () => state.dailyMissions.first,
    );

    final top3Leaderboard = SeedData.buildLeaderboard(
      currentUser: user,
      periodType: 'global',
    ).take(3).toList();

    final previewModules = activePath.modules.take(3).toList();
    final recommendedChallenge = state.recommendedChallenge;

    return Scaffold(
      backgroundColor: isDark ? DesignTokens.bgDark : AppColors.background,
      body: SafeArea(
        child: ScreenStateWrapper(
          state: state.simulatedState,
          emptyMessage: 'Belum ada aktivitas di Beranda.',
          onRetry: () => ref
              .read(appStateProvider.notifier)
              .setSimulatedState(ScreenSimulatedState.normal),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Bar (test-mobile3 style + notification bell & profile button)
                _HomeTopBar(
                  title: strings.homeTab,
                  unreadCount: state.unreadNotificationCount,
                  isDark: isDark,
                  onNotifications: () => context.push('/notifications'),
                  onProfile: () => context.go('/profile'),
                ),
                const SizedBox(height: 18),

                // Email verification reminder (FR-AUTH-02)
                if (!user.emailVerified) ...[
                  _EmailVerifyBanner(
                    onVerify: () => ref
                        .read(appStateProvider.notifier)
                        .verifyEmailNow(),
                  ),
                  const SizedBox(height: 14),
                ],

                // 2. Hero Progress Card (clean white card with level, XP bar & streak pill)
                _HeroProgressCard(
                  greeting: strings.greeting(user.fullName.split(' ').first),
                  subtitle: 'Siap melanjutkan petualangan coding?',
                  levelLabel: 'Level ${user.level}',
                  xpLabel: '${user.totalXp} / ${user.xpForNextLevel} XP',
                  progress: user.levelProgress,
                  streakDays: user.currentStreak,
                  isDark: isDark,
                ),
                const SizedBox(height: 14),

                // 3. Progress Overview Card (with 3 mini stat tiles)
                _ProgressOverviewCard(
                  title: strings.learningProgress,
                  summary: '$doneMods / $totalMods modul selesai',
                  percent: modPercent,
                  progress: totalMods == 0 ? 0 : doneMods / totalMods,
                  coursesCount: '${state.paths.length}',
                  coursesLabel: strings.coursesStat,
                  questsCount: '${state.totalCompletedChallenges}',
                  questsLabel: 'Quest',
                  badgesCount: '${state.unlockedBadgesCount}',
                  badgesLabel: strings.badgesStat,
                  isDark: isDark,
                ),
                const SizedBox(height: 14),

                // 4. Daily Challenge Card
                MissionBanner(
                  mission: primaryMission,
                  onTap: () => context.push('/missions'),
                ),
                const SizedBox(height: 14),

                // 5. Weekly Streak Card
                WeekStreakRow(
                  activeDays: user.weekActiveDays,
                  currentStreak: user.currentStreak,
                ),
                const SizedBox(height: 14),

                // 6. Mini Stats Grid (Akurasi & Misi selesai)
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Akurasi',
                        value: '${state.accuracyPercent}%',
                        icon: Icons.radar_rounded,
                        accentColor: AppColors.purple500,
                        iconBgColor: isDark
                            ? AppColors.purple500.withValues(alpha: 0.2)
                            : AppColors.purple50,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Misi selesai',
                        value:
                            '${state.completedDailyMissionsCount}/${state.dailyMissions.length}',
                        icon: Icons.stars_rounded,
                        accentColor: AppColors.indigo500,
                        iconBgColor: isDark
                            ? AppColors.indigo500.withValues(alpha: 0.2)
                            : AppColors.indigo50,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 7. Lanjutkan Belajar Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.continueLearning,
                      style: AppTypography.headingMd.copyWith(
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    InkWell(
                      onTap: () => context.go('/learn'),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Row(
                          children: [
                            Text(
                              strings.seeAll,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.brand600,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: AppColors.brand600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                ...previewModules.map((mod) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HomeModuleCard(
                      module: mod,
                      isDark: isDark,
                      onTap: () {
                        if (mod.status == 'locked') {
                          _showLockedModuleBottomSheet(context, mod);
                        } else {
                          context.push('/lessons/${mod.activeOrFirstLesson.id}');
                        }
                      },
                    ),
                  );
                }),
                const SizedBox(height: 10),

                // 8. Challenge Rekomendasi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.recommendedChallenge,
                      style: AppTypography.headingMd.copyWith(
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    InkWell(
                      onTap: () => context.go('/game'),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Semua Game',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.brand600,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: AppColors.brand600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _RecommendedChallengeCard(
                  challenge: recommendedChallenge,
                  isDark: isDark,
                  onStart: () => context.push(
                    '/game/challenges/${recommendedChallenge.id}',
                  ),
                ),
                const SizedBox(height: 20),

                // 9. Peringkat / Leaderboard preview
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.currentRanking,
                      style: AppTypography.headingMd.copyWith(
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    InkWell(
                      onTap: () => context.push('/leaderboard'),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Buka Leaderboard',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.brand600,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: AppColors.brand600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _RankingCard(
                  myRank: user.rankGlobal,
                  myXp: user.totalXp,
                  entries: top3Leaderboard,
                  isDark: isDark,
                  onTap: () => context.push('/leaderboard'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLockedModuleBottomSheet(BuildContext context, ModuleModel mod) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? DesignTokens.surfaceDark
          : Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lock_rounded, color: AppColors.amber500),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${mod.worldLabel}: ${mod.title} terkunci',
                    style: AppTypography.headingMd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Syarat pembukaan: selesaikan seluruh lesson wajib pada modul prasyarat "${mod.prerequisiteModuleTitle ?? 'modul sebelumnya'}" terlebih dahulu.',
              style: AppTypography.bodyDefault.copyWith(height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Mengerti'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top Bar (test-mobile3 style)
// ---------------------------------------------------------------------------

class _HomeTopBar extends StatelessWidget {
  final String title;
  final int unreadCount;
  final bool isDark;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  const _HomeTopBar({
    required this.title,
    required this.unreadCount,
    required this.isDark,
    required this.onNotifications,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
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
                    color: AppColors.brand400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'LEARN • PLAY • BUILD',
              style: AppTypography.caption.copyWith(
                color: AppColors.brand600.withValues(alpha: 0.85),
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Badge(
              isLabelVisible: unreadCount > 0,
              backgroundColor: AppColors.rose500,
              label: Text(unreadCount > 9 ? '9+' : '$unreadCount'),
              child: InkWell(
                onTap: onNotifications,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? DesignTokens.surfaceDark : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          isDark ? DesignTokens.borderDark : AppColors.slate200,
                    ),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: isDark
                        ? DesignTokens.textSecondaryDark
                        : AppColors.slate600,
                    size: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onProfile,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark ? DesignTokens.surfaceDark : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        isDark ? DesignTokens.borderDark : AppColors.slate200,
                  ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: isDark
                      ? DesignTokens.textSecondaryDark
                      : AppColors.slate600,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Banner verifikasi email
// ---------------------------------------------------------------------------

class _EmailVerifyBanner extends StatelessWidget {
  final VoidCallback onVerify;
  const _EmailVerifyBanner({required this.onVerify});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: AppColors.amber200,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          const Icon(
            Icons.mark_email_unread_outlined,
            color: AppColors.amber500,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Verifikasi email agar namamu tampil di Leaderboard.',
              style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(onPressed: onVerify, child: const Text('Verifikasi')),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero Progress Card (test-mobile3 clean white style)
// ---------------------------------------------------------------------------

class _HeroProgressCard extends StatelessWidget {
  final String greeting;
  final String subtitle;
  final String levelLabel;
  final String xpLabel;
  final double progress;
  final int streakDays;
  final bool isDark;

  const _HeroProgressCard({
    required this.greeting,
    required this.subtitle,
    required this.levelLabel,
    required this.xpLabel,
    required this.progress,
    required this.streakDays,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      borderColor: isDark ? DesignTokens.borderDark : Colors.white,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: const Color(0xFF94A3B8).withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headingLg.copyWith(
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text('👋', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTypography.bodySm.copyWith(
              color:
                  isDark ? DesignTokens.textSecondaryDark : AppColors.slate500,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                levelLabel,
                style: AppTypography.bodySm.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? DesignTokens.textPrimaryDark
                      : AppColors.slate800,
                ),
              ),
              Text(
                xpLabel,
                style: AppTypography.caption.copyWith(
                  color: isDark
                      ? DesignTokens.textSecondaryDark
                      : AppColors.slate400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor:
                        isDark ? DesignTokens.borderDark : AppColors.slate100,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.brand500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.amber500.withValues(alpha: 0.16)
                      : AppColors.amber50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? AppColors.amber500.withValues(alpha: 0.35)
                        : AppColors.amber100,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      '$streakDays',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.amber600,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Progress Overview Card (test-mobile3 style)
// ---------------------------------------------------------------------------

class _ProgressOverviewCard extends StatelessWidget {
  final String title;
  final String summary;
  final int percent;
  final double progress;
  final String coursesCount;
  final String coursesLabel;
  final String questsCount;
  final String questsLabel;
  final String badgesCount;
  final String badgesLabel;
  final bool isDark;

  const _ProgressOverviewCard({
    required this.title,
    required this.summary,
    required this.percent,
    required this.progress,
    required this.coursesCount,
    required this.coursesLabel,
    required this.questsCount,
    required this.questsLabel,
    required this.badgesCount,
    required this.badgesLabel,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      borderColor: isDark ? DesignTokens.borderDark : Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.brand500.withValues(alpha: 0.2)
                          : AppColors.brand50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.brand500,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.headingMd.copyWith(
                          color: isDark
                              ? DesignTokens.textPrimaryDark
                              : AppColors.slate800,
                        ),
                      ),
                      Text(
                        summary,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.slate400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.indigo500.withValues(alpha: 0.2)
                      : AppColors.indigo50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percent%',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.indigo600,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor:
                  isDark ? DesignTokens.borderDark : AppColors.slate100,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.brand500),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat(
                '🗂️',
                coursesCount,
                coursesLabel,
                const Color(0xFFD1FAE5),
              ),
              const SizedBox(width: 8),
              _buildMiniStat(
                '🎮',
                questsCount,
                questsLabel,
                const Color(0xFFEDE9FE),
              ),
              const SizedBox(width: 8),
              _buildMiniStat(
                '⭐',
                badgesCount,
                badgesLabel,
                const Color(0xFFFEF3C7),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String emoji, String count, String label, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? DesignTokens.bgDark : AppColors.slate50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? DesignTokens.borderDark : AppColors.slate100,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isDark ? bg.withValues(alpha: 0.25) : bg,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 15)),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? DesignTokens.textPrimaryDark
                          : AppColors.slate800,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home Module Preview Card (test-mobile3 compact card style)
// ---------------------------------------------------------------------------

class _HomeModuleCard extends StatelessWidget {
  final ModuleModel module;
  final bool isDark;
  final VoidCallback onTap;

  const _HomeModuleCard({
    required this.module,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = module.status == 'completed';
    final isInProgress = module.status == 'in_progress';
    final isLocked = module.status == 'locked';

    final badge = 'MODUL ${module.position.toString().padLeft(2, '0')}';
    final subtitle = isDone
        ? '${module.estimatedMinutes} min • Sudah Diselesaikan'
        : isInProgress
            ? '${module.estimatedMinutes} min • Sedang Dikerjakan'
            : '${module.estimatedMinutes} menit';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      borderColor: isInProgress
          ? AppColors.brand200
          : (isDark ? DesignTokens.borderDark : AppColors.slate100),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDone
                      ? (isDark
                          ? AppColors.emerald500.withValues(alpha: 0.2)
                          : AppColors.emerald50)
                      : isInProgress
                          ? (isDark
                              ? AppColors.brand500.withValues(alpha: 0.2)
                              : AppColors.brand50)
                          : (isDark
                              ? DesignTokens.borderDark
                              : AppColors.slate100),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: AppTypography.caption.copyWith(
                    color: isDone
                        ? AppColors.emerald600
                        : isInProgress
                            ? AppColors.brand600
                            : AppColors.slate500,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
              ),
              if (isDone)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.emerald500,
                  size: 20,
                )
              else if (isLocked)
                const Icon(
                  Icons.lock_rounded,
                  color: AppColors.slate300,
                  size: 18,
                )
              else
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.slate400,
                  size: 14,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${module.worldLabel}: ${module.title}',
            style: AppTypography.headingMd.copyWith(
              color:
                  isDark ? DesignTokens.textPrimaryDark : AppColors.slate800,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(subtitle, style: AppTypography.caption),
              if (isInProgress)
                Text(
                  '${module.progressPercent}%',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.brand600,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          if (isInProgress) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (module.progressPercent / 100.0).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor:
                    isDark ? DesignTokens.borderDark : AppColors.slate100,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.brand500),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recommended Challenge Card (test-mobile3 style)
// ---------------------------------------------------------------------------

class _RecommendedChallengeCard extends StatelessWidget {
  final SqlChallengeModel challenge;
  final bool isDark;
  final VoidCallback onStart;

  const _RecommendedChallengeCard({
    required this.challenge,
    required this.isDark,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onStart,
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      borderColor: AppColors.brand200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusPill(
                      label: challenge.difficulty,
                      color: AppColors.brand600,
                      backgroundColor: isDark
                          ? AppColors.brand500.withValues(alpha: 0.2)
                          : AppColors.brand50,
                    ),
                    StatusPill(
                      label: '+${challenge.xpReward} XP',
                      color: AppColors.amber600,
                      backgroundColor: isDark
                          ? AppColors.amber500.withValues(alpha: 0.2)
                          : AppColors.amber100,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            challenge.title,
            style: AppTypography.headingMd.copyWith(
              color:
                  isDark ? DesignTokens.textPrimaryDark : AppColors.slate800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            challenge.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm.copyWith(
              height: 1.35,
              color:
                  isDark ? DesignTokens.textSecondaryDark : AppColors.slate500,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brand500,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Mulai Challenge'),
                  SizedBox(width: 6),
                  Icon(Icons.play_arrow_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ranking Card (test-mobile3 style)
// ---------------------------------------------------------------------------

class _RankingCard extends StatelessWidget {
  final int myRank;
  final int myXp;
  final List<LeaderboardEntryModel> entries;
  final bool isDark;
  final VoidCallback onTap;

  const _RankingCard({
    required this.myRank,
    required this.myXp,
    required this.entries,
    required this.isDark,
    required this.onTap,
  });

  Color _medalColor(int rank) {
    switch (rank) {
      case 1:
        return AppColors.amber500;
      case 2:
        return AppColors.slate400;
      case 3:
        return AppColors.amber600;
      default:
        return AppColors.brand500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.amber500.withValues(alpha: 0.2)
                      : AppColors.amber50,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text('🏆', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Peringkat Kamu: #$myRank',
                      style: AppTypography.headingMd.copyWith(
                        fontSize: 15,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    Text(
                      '$myXp XP total · Global',
                      style: AppTypography.caption,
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
          if (entries.isNotEmpty) ...[
            Divider(
              height: 22,
              color: isDark ? DesignTokens.borderDark : AppColors.slate100,
            ),
            ...entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _medalColor(entry.rank).withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${entry.rank}',
                        style: AppTypography.caption.copyWith(
                          color: _medalColor(entry.rank),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          fontWeight: entry.isCurrentUser
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isDark
                              ? DesignTokens.textPrimaryDark
                              : AppColors.slate700,
                        ),
                      ),
                    ),
                    Text(
                      '${entry.xp} XP',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.brand600,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
