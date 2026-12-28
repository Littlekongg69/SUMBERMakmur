import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/models/app_models.dart';
import '../../../shared/models/app_state_provider.dart';
import '../../../shared/widgets/sqlquest_widgets.dart';

/// Bagian 20 & AC-10:
/// Layar Daily Mission: 3 misi harian per pengguna dari PostgreSQL,
/// reset pada 00:00 waktu lokal pengguna, bonus +30 XP bila ketiga misi selesai.
class DailyMissionScreen extends ConsumerWidget {
  const DailyMissionScreen({super.key});

  String _actionLabelForMission(DailyMissionModel m) {
    switch (m.requirementType) {
      case 'battle_won':
      case 'challenge_completed':
      case 'challenges_completed':
        return 'Main Godot SQL Battle';
      case 'quiz_passed':
      case 'lesson_completed':
        return 'Buka Materi Belajar';
      default:
        return 'Mulai Aktivitas';
    }
  }

  void _navigateForMission(BuildContext context, DailyMissionModel m) {
    switch (m.requirementType) {
      case 'battle_won':
      case 'challenge_completed':
      case 'challenges_completed':
        context.go('/game');
        return;
      default:
        context.go('/learn');
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final missions = state.dailyMissions;
    final doneCount = missions.where((m) => m.status == 'completed').length;
    final allDone = missions.isNotEmpty && doneCount == missions.length;

    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final hoursLeft = midnight.difference(now).inHours;
    final minsLeft = midnight.difference(now).inMinutes % 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tantangan Harian'),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan dari server',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(appStateProvider.notifier).syncFromBackend(),
          ),
        ],
      ),
      body: ScreenStateWrapper(
        state: state.simulatedState,
        emptyMessage: 'Belum ada misi harian.',
        onRetry: () => ref
            .read(appStateProvider.notifier)
            .setSimulatedState(ScreenSimulatedState.normal),
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(appStateProvider.notifier).syncFromBackend(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                gradient: DesignTokens.heroCardGradient,
                borderRadius: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Misi Harian ($doneCount/${missions.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              DesignTokens.pillRadius,
                            ),
                          ),
                          child: Text(
                            'Reset ${hoursLeft}j ${minsLeft}m',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      allDone
                          ? 'Luar biasa! Ketiga misi harian selesai (+30 XP bonus otomatis).'
                          : 'Progress tercatat otomatis saat kamu belajar, lulus kuis, atau menang di Godot SQL Battle. Selesaikan 3/3 sebelum 00:00 (${state.user.timezone}) untuk bonus +30 XP!',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...missions.map((m) {
                final isDone = m.status == 'completed';
                final isReadyToClaim = !isDone && m.progress >= m.target;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    borderRadius: 20,
                    borderColor: isDone ? AppColors.emerald500 : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusPill(
                              label: m.difficulty,
                              color: AppColors.brand600,
                            ),
                            const SizedBox(width: 8),
                            StatusPill(
                              label: '+${m.xpReward} XP',
                              color: AppColors.amber600,
                            ),
                            const Spacer(),
                            Icon(
                              isDone
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isDone
                                  ? AppColors.emerald500
                                  : AppColors.slate400,
                              size: 22,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          m.title,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.slate500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        XpProgressBar(
                          progress: m.progressRatio,
                          leftLabel: isDone ? 'Selesai' : 'Progress',
                          rightLabel: '${m.progress} / ${m.target}',
                          color: isDone
                              ? AppColors.emerald500
                              : AppColors.brand500,
                        ),
                        const SizedBox(height: 12),
                        if (isDone)
                          Row(
                            children: const [
                              Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: AppColors.emerald600,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Selesai · XP telah diberikan',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emerald600,
                                ),
                              ),
                            ],
                          )
                        else if (isReadyToClaim)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final res = await ref
                                    .read(appStateProvider.notifier)
                                    .claimDailyMissionVerified(m.id);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: res.ok
                                        ? AppColors.emerald600
                                        : AppColors.rose500,
                                    content: Text(res.message),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.bolt_rounded, size: 18),
                              label: Text('Klaim +${m.xpReward} XP'),
                            ),
                          )
                        else
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _navigateForMission(context, m),
                              icon: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 17,
                              ),
                              label: Text(_actionLabelForMission(m)),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

