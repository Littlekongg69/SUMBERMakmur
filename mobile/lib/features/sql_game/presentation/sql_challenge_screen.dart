import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';
import 'package:sqlquest/shared/models/app_models.dart';
import 'package:sqlquest/shared/models/app_state_provider.dart';
import 'package:sqlquest/shared/widgets/sql_code_editor.dart';

import '../domain/entities/sql_result_status.dart';
import '../domain/services/challenge_xp_policy.dart';
import 'controllers/challenge_list_providers.dart';
import 'controllers/sql_challenge_controller.dart';
import 'controllers/sql_challenge_session.dart';
import 'widgets/challenge_input_section.dart';
import 'widgets/challenge_mission_section.dart';
import 'widgets/challenge_not_found_view.dart';
import 'widgets/challenge_top_bar.dart';
import 'widgets/exit_confirmation_dialog.dart';
import 'widgets/hints_card.dart';
import 'widgets/solution_card.dart';

/// Bagian 14 (Layar Game / Challenge Mode Blok & Mode Editor Teks), Bagian 19, 31, 36, & AC-06..AC-09.
///
/// Menggabungkan arsitektur [SqlChallengeController] dengan tampilan Quest dari test-mobile3.
class SqlChallengeScreen extends ConsumerWidget {
  const SqlChallengeScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenge = ref.watch(challengeByIdProvider(challengeId));
    if (challenge == null) return const ChallengeNotFoundView();
    return _ChallengeView(challenge: challenge);
  }
}

class _ChallengeView extends ConsumerStatefulWidget {
  const _ChallengeView({required this.challenge});

  final SqlChallengeModel challenge;

  @override
  ConsumerState<_ChallengeView> createState() => _ChallengeViewState();
}

class _ChallengeViewState extends ConsumerState<_ChallengeView> {
  static const double _twoColumnBreakpoint = 768;

  final SqlHighlightingController _textController = SqlHighlightingController();

  SqlChallengeModel get _challenge => widget.challenge;

  SqlChallengeController get _controller =>
      ref.read(sqlChallengeControllerProvider(_challenge.id).notifier);

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _handleClose() async {
    if (_controller.needsExitConfirmation(_textController.text)) {
      final shouldExit = await showExitConfirmationDialog(context);
      if (!shouldExit) return;
    }
    if (mounted) context.pop();
  }

  void _handleSubmit() {
    final submission = _controller.submit(_textController.text);
    if (submission == null || !submission.execution.isCorrect) return;

    _showSuccessModal(
      context,
      title: _challenge.title,
      xpAwarded: submission.xpAwarded,
    );
  }

  void _showSuccessModal(
    BuildContext context, {
    required String title,
    required int xpAwarded,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? DesignTokens.surfaceDark
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  color: AppColors.emerald50,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text('🎉', style: TextStyle(fontSize: 36)),
              ),
              const SizedBox(height: 16),
              Text(
                'Misi Selesai!',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Query untuk "$title" berhasil dieksekusi dengan sempurna!',
                textAlign: TextAlign.center,
                style: AppTypography.bodySm,
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.amber50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.amber200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⭐', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      xpAwarded > 0
                          ? '+$xpAwarded XP Didapatkan!'
                          : 'Query Benar!',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.amber600,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald500,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Lihat Penjelasan & Lanjut 🚀',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleSound(bool currentlyEnabled) {
    ref
        .read(appStateProvider.notifier)
        .updatePreferences(soundEnabled: !currentlyEnabled);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final session = ref.watch(sqlChallengeControllerProvider(_challenge.id));
    final soundEnabled = ref.watch(
      appStateProvider.select((s) => s.soundEnabled),
    );
    final isOffline = ref.watch(
      appStateProvider.select(
        (s) => s.simulatedState == ScreenSimulatedState.offline,
      ),
    );

    return Scaffold(
      backgroundColor: isDark ? DesignTokens.bgDark : AppColors.questBackground,
      body: SafeArea(
        child: Column(
          children: [
            ChallengeTopBar(
              challenge: _challenge,
              soundEnabled: soundEnabled,
              onClose: _handleClose,
              onToggleSound: () => _toggleSound(soundEnabled),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final mission = ChallengeMissionSection(
                    challenge: _challenge,
                    remainingSeconds: session.remainingSeconds,
                  );
                  final workspace = _buildWorkspace(session, isOffline);

                  if (constraints.maxWidth >= _twoColumnBreakpoint) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.all(18),
                            child: mission,
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.all(18),
                            child: workspace,
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                    children: [mission, const SizedBox(height: 12), workspace],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkspace(SqlChallengeSession session, bool isOffline) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChallengeInputSection(
          challenge: _challenge,
          textController: _textController,
          isOffline: isOffline,
          onSubmit: _handleSubmit,
        ),
        const SizedBox(height: 12),
        HintsCard(
          challenge: _challenge,
          penaltyXp: ChallengeXpPolicy.hintPenalty(_challenge),
          onUnlockNext: _controller.unlockNextHint,
        ),
        if (session.revealsSolutionFor(_challenge)) ...[
          const SizedBox(height: 14),
          SolutionCard(
            challenge: _challenge,
            feedback: session.feedback,
            onResetAttempts: _controller.resetAttempts,
          ),
        ],
      ],
    );
  }
}
