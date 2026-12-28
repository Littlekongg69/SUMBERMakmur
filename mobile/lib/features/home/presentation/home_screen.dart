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
import '../../godot_battle/presentation/godot_battle_provider.dart';

/// Layar Beranda yang clean, fokus, dan tersinkronisasi real-time dengan PostgreSQL:
/// - Ringkasan Level, XP, Akurasi, Misi Harian & Peringkat dalam 1 Hero Card bersih
/// - Streak Minggu Ini (Sen–Min) langsung dari tabel `weekly_activities`
/// - Tantangan Harian (3 misi real dari `/api/missions/daily`)
/// - Pintasan cepat Lanjutkan Belajar & Godot SQL Battle
/// - Peringkat Global ringkas (Top 3)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Otomatis refresh XP, Streak, & Tantangan Harian setiap kali battle baru selesai
    ref.listen<GodotBattleHubState>(godotBattleHubProvider, (prev, next) {
      if (prev != null &&
          next.progress.totalBattles > prev.progress.totalBattles) {
        ref.read(appStateProvider.notifier).syncFromBackend();
      }
    });

    final state = ref.watch(appStateProvider);
    final user = state.user;
    final strings = state.strings;
    final activePath = state.activePath;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final nextModule = state.allModules.firstWhere(
      (m) => m.status == 'in_progress' || m.status == 'available',
      orElse: () => activePath.modules.first,
    );

    final top3Leaderboard = (state.remoteLeaderboard.isNotEmpty
            ? state.remoteLeaderboard
            : SeedData.buildLeaderboard(
                currentUser: user,
                periodType: 'global',
              ))
        .take(3)
        .toList();

    final godotHub = ref.watch(godotBattleHubProvider);
    final nextGodotLevel = godotHub.levels.isNotEmpty
        ? godotHub.levels.firstWhere(
            (l) => l.unlocked && !l.completed,
            orElse: () => godotHub.levels.first,
          )
        : null;

    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final resetHours = midnight.difference(now).inHours;
    final resetMins = midnight.difference(now).inMinutes % 60;

    return Scaffold(
      backgroundColor: isDark ? DesignTokens.bgDark : AppColors.background,
      body: SafeArea(
        child: ScreenStateWrapper(
          state: state.simulatedState,
          emptyMessage: 'Belum ada aktivitas di Beranda.',
          onRetry: () => ref
              .read(appStateProvider.notifier)
              .setSimulatedState(ScreenSimulatedState.normal),
          child: RefreshIndicator(
            onRefresh: () async {
              await ref.read(appStateProvider.notifier).syncFromBackend();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                // 1. Clean Top Bar
                _HomeTopBar(
                  title: strings.homeTab,
                  isConnected: state.isBackendConnected,
                  showLoginButton: !state.isAuthenticated,
                  unreadCount: state.unreadNotificationCount,
                  isDark: isDark,
                  onLogin: () => context.push('/login'),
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

                // 2. Unified Hero Card (Greeting, Level/XP Bar, & 3 Key Metrics)
                _CleanHeroCard(
                  greeting: strings.greeting(
                    user.fullName.trim().isNotEmpty
                        ? user.fullName.trim().split(RegExp(r'\s+')).first
                        : 'Teman',
                  ),
                  roleTitle: user.levelTitle,
                  levelLabel: 'Level ${user.level}',
                  xpLabel: '${user.totalXp} / ${user.xpForNextLevel} XP',
                  progress: user.levelProgress,
                  accuracyPercent: state.accuracyPercent,
                  missionsDone: state.completedDailyMissionsCount,
                  missionsTotal: state.dailyMissions.length,
                  rankGlobal: user.rankGlobal,
                  isDark: isDark,
                ),
                const SizedBox(height: 16),

                // 3. Weekly Streak Card (Real data from PostgreSQL weekly_activities)
                WeekStreakRow(
                  activeDays: user.weekActiveDays,
                  currentStreak: user.currentStreak,
                  longestStreak: user.longestStreak,
                ),
                const SizedBox(height: 16),

                // 4. Tantangan Harian (Real 3 Daily Missions from PostgreSQL)
                _DailyMissionsCard(
                  missions: state.dailyMissions,
                  resetLabel: '${resetHours}j ${resetMins}m',
                  isDark: isDark,
                  onOpenAll: () => context.push('/missions'),
                ),
                const SizedBox(height: 20),

                // 5. Lanjutkan Aktivitas (1 Modul Belajar + 1 Level Godot Battle)
                _SectionHeader(
                  title: 'Lanjutkan',
                  actionLabel: 'Semua Materi',
                  isDark: isDark,
                  onAction: () => context.go('/learn'),
                ),
                const SizedBox(height: 10),
                _CompactActivityTile(
                  icon: Icons.menu_book_rounded,
                  iconBg: isDark
                      ? AppColors.brand500.withValues(alpha: 0.18)
                      : AppColors.brand50,
                  iconColor: AppColors.brand600,
                  eyebrow:
                      'MODUL ${nextModule.position.toString().padLeft(2, '0')} · ${state.totalCompletedModules}/${state.totalModulesCount} SELESAI',
                  title: nextModule.title,
                  subtitle:
                      '${nextModule.estimatedMinutes} menit · ${nextModule.progressPercent}% selesai',
                  isDark: isDark,
                  onTap: () {
                    if (nextModule.status == 'locked') {
                      _showLockedModuleBottomSheet(context, nextModule);
                    } else {
                      context
                          .push('/lessons/${nextModule.activeOrFirstLesson.id}');
                    }
                  },
                ),
                const SizedBox(height: 10),
                _CompactActivityTile(
                  icon: Icons.sports_esports_rounded,
                  iconBg: isDark
                      ? AppColors.indigo500.withValues(alpha: 0.2)
                      : AppColors.indigo50,
                  iconColor: AppColors.indigo600,
                  eyebrow: 'GODOT SQL BATTLE',
                  title: nextGodotLevel != null
                      ? 'Level ${nextGodotLevel.id} · ${nextGodotLevel.title}'
                      : 'Level 1 · Final Selection',
                  subtitle: nextGodotLevel != null
                      ? 'Boss: ${nextGodotLevel.enemyName} · +${nextGodotLevel.xpReward} XP'
                      : 'Kalahkan 10 Boss Iblis dengan SQL',
                  isDark: isDark,
                  onTap: () => context.push(
                    '/game/godot-battle/${nextGodotLevel?.id ?? 1}',
                  ),
                ),
                const SizedBox(height: 20),

                // 6. Peringkat Ringkas (Top 3 + Posisi User)
                _SectionHeader(
                  title: strings.currentRanking,
                  actionLabel: 'Leaderboard',
                  isDark: isDark,
                  onAction: () => context.push('/leaderboard'),
                ),
                const SizedBox(height: 10),
                _CompactRankingCard(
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
// Clean Top Bar
// ---------------------------------------------------------------------------

class _HomeTopBar extends StatelessWidget {
  final String title;
  final bool isConnected;
  final bool showLoginButton;
  final int unreadCount;
  final bool isDark;
  final VoidCallback onLogin;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  const _HomeTopBar({
    required this.title,
    required this.isConnected,
    required this.showLoginButton,
    required this.unreadCount,
    required this.isDark,
    required this.onLogin,
    required this.onNotifications,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Text(
                title,
                style: AppTypography.largeTitle.copyWith(
                  fontSize: 24,
                  color: isDark
                      ? DesignTokens.textPrimaryDark
                      : AppColors.slate900,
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
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color:
                      isConnected ? AppColors.emerald500 : AppColors.slate300,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
        if (showLoginButton) ...[
          InkWell(
            onTap: onLogin,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.brand500.withValues(alpha: 0.16)
                    : AppColors.brand50,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isDark
                      ? AppColors.brand500.withValues(alpha: 0.35)
                      : AppColors.brand200,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.login_rounded,
                    size: 15,
                    color: AppColors.brand600,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Login',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.brand600,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(width: 8),
        Badge(
          isLabelVisible: unreadCount > 0,
          backgroundColor: AppColors.rose500,
          label: Text(unreadCount > 9 ? '9+' : '$unreadCount'),
          child: _CircleIconBtn(
            icon: Icons.notifications_none_rounded,
            isDark: isDark,
            onTap: onNotifications,
          ),
        ),
        const SizedBox(width: 8),
        _CircleIconBtn(
          icon: Icons.person_outline_rounded,
          isDark: isDark,
          onTap: onProfile,
        ),
      ],
    );
  }
}

class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  const _CircleIconBtn({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isDark ? DesignTokens.surfaceDark : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? DesignTokens.borderDark : AppColors.slate200,
          ),
        ),
        child: Icon(
          icon,
          color: isDark ? DesignTokens.textSecondaryDark : AppColors.slate600,
          size: 20,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Email Verification Reminder Banner
// ---------------------------------------------------------------------------

class _EmailVerifyBanner extends StatelessWidget {
  final VoidCallback onVerify;
  const _EmailVerifyBanner({required this.onVerify});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: AppColors.amber200,
      borderRadius: 16,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          const Icon(
            Icons.mark_email_unread_outlined,
            color: AppColors.amber500,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Verifikasi email agar namamu tampil di Leaderboard.',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.slate700,
              ),
            ),
          ),
          TextButton(onPressed: onVerify, child: const Text('Verifikasi')),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Unified Clean Hero Card
// ---------------------------------------------------------------------------

class _CleanHeroCard extends StatelessWidget {
  final String greeting;
  final String roleTitle;
  final String levelLabel;
  final String xpLabel;
  final double progress;
  final int accuracyPercent;
  final int missionsDone;
  final int missionsTotal;
  final int rankGlobal;
  final bool isDark;

  const _CleanHeroCard({
    required this.greeting,
    required this.roleTitle,
    required this.levelLabel,
    required this.xpLabel,
    required this.progress,
    required this.accuracyPercent,
    required this.missionsDone,
    required this.missionsTotal,
    required this.rankGlobal,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headingLg.copyWith(
                        fontSize: 20,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      roleTitle,
                      style: AppTypography.caption.copyWith(
                        color: isDark
                            ? DesignTokens.textSecondaryDark
                            : AppColors.slate500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.brand500.withValues(alpha: 0.18)
                      : AppColors.brand50,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  levelLabel,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.brand600,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress XP',
                style: AppTypography.caption.copyWith(
                  color: isDark
                      ? DesignTokens.textSecondaryDark
                      : AppColors.slate500,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                xpLabel,
                style: AppTypography.caption.copyWith(
                  color: isDark
                      ? DesignTokens.textPrimaryDark
                      : AppColors.slate700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor:
                  isDark ? DesignTokens.borderDark : AppColors.slate100,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.brand500,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            color: isDark ? DesignTokens.borderDark : AppColors.slate100,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _HeroMetric(
                label: 'Akurasi',
                value: '$accuracyPercent%',
                isDark: isDark,
              ),
              _MetricDivider(isDark: isDark),
              _HeroMetric(
                label: 'Misi Harian',
                value: '$missionsDone/$missionsTotal',
                isDark: isDark,
              ),
              _MetricDivider(isDark: isDark),
              _HeroMetric(
                label: 'Peringkat',
                value: '#$rankGlobal',
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _HeroMetric({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.headingMd.copyWith(
              fontSize: 16,
              color: isDark ? DesignTokens.textPrimaryDark : AppColors.slate800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              color: isDark
                  ? DesignTokens.textSecondaryDark
                  : AppColors.slate400,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricDivider extends StatelessWidget {
  final bool isDark;
  const _MetricDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      color: isDark ? DesignTokens.borderDark : AppColors.slate100,
    );
  }
}

// ---------------------------------------------------------------------------
// Real Daily Missions Card (3 Missions from PostgreSQL)
// ---------------------------------------------------------------------------

class _DailyMissionsCard extends StatelessWidget {
  final List<DailyMissionModel> missions;
  final String resetLabel;
  final bool isDark;
  final VoidCallback onOpenAll;

  const _DailyMissionsCard({
    required this.missions,
    required this.resetLabel,
    required this.isDark,
    required this.onOpenAll,
  });

  @override
  Widget build(BuildContext context) {
    final doneCount = missions.where((m) => m.status == 'completed').length;
    final allDone = missions.isNotEmpty && doneCount == missions.length;

    return AppCard(
      onTap: onOpenAll,
      padding: const EdgeInsets.all(18),
      borderRadius: 20,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tantangan Harian',
                      style: AppTypography.headingMd.copyWith(
                        fontSize: 15,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      allDone
                          ? 'Semua selesai · Bonus +30 XP diklaim'
                          : '$doneCount/${missions.length} selesai · Reset $resetLabel',
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        color: allDone
                            ? AppColors.emerald600
                            : (isDark
                                ? DesignTokens.textSecondaryDark
                                : AppColors.slate500),
                      ),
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
              Text(
                'Detail',
                style: AppTypography.caption.copyWith(
                  color: AppColors.brand600,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.brand600,
              ),
            ],
          ),
          if (missions.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...missions.take(3).map((m) {
              final done = m.status == 'completed';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: done ? AppColors.emerald500 : AppColors.slate300,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySm.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: done
                                  ? AppColors.slate400
                                  : (isDark
                                      ? DesignTokens.textPrimaryDark
                                      : AppColors.slate700),
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: m.progressRatio,
                              minHeight: 4,
                              backgroundColor: isDark
                                  ? DesignTokens.borderDark
                                  : AppColors.slate100,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                done
                                    ? AppColors.emerald500
                                    : AppColors.brand500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${m.progress}/${m.target}',
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: done ? AppColors.emerald600 : AppColors.slate500,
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

// ---------------------------------------------------------------------------
// Section Header & Compact Activity Tile
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final bool isDark;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.isDark,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTypography.headingMd.copyWith(
            fontSize: 16,
            color: isDark ? DesignTokens.textPrimaryDark : AppColors.slate800,
          ),
        ),
        InkWell(
          onTap: onAction,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                Text(
                  actionLabel,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.brand600,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: AppColors.brand600,
                ),
              ],
            ),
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

class _CompactActivityTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String eyebrow;
  final String title;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;

  const _CompactActivityTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                    color: iconColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headingMd.copyWith(
                    fontSize: 14.5,
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11.5,
                    color: isDark
                        ? DesignTokens.textSecondaryDark
                        : AppColors.slate500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.slate400,
            size: 20,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Compact Ranking Card
// ---------------------------------------------------------------------------

class _CompactRankingCard extends StatelessWidget {
  final int myRank;
  final int myXp;
  final List<LeaderboardEntryModel> entries;
  final bool isDark;
  final VoidCallback onTap;

  const _CompactRankingCard({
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
      borderRadius: 18,
      child: Column(
        children: [
          ...entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _medalColor(entry.rank).withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${entry.rank}',
                      style: AppTypography.caption.copyWith(
                        color: _medalColor(entry.rank),
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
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
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
          Divider(
            height: 18,
            color: isDark ? DesignTokens.borderDark : AppColors.slate100,
          ),
          Row(
            children: [
              Text(
                'Posisimu: #$myRank',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? DesignTokens.textPrimaryDark
                      : AppColors.slate800,
                ),
              ),
              const Spacer(),
              Text(
                '$myXp XP',
                style: AppTypography.caption.copyWith(
                  color: AppColors.slate500,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
