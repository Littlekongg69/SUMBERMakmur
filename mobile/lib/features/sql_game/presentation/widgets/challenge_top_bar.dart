import 'package:flutter/material.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';
import 'package:sqlquest/shared/models/app_models.dart';
import 'package:sqlquest/shared/widgets/sqlquest_widgets.dart';

/// Bar atas Quest bergaya test-mobile3: tombol tutup bulat, progres emerald, hati, audio bulat.
class ChallengeTopBar extends StatelessWidget {
  const ChallengeTopBar({
    super.key,
    required this.challenge,
    required this.soundEnabled,
    required this.onClose,
    required this.onToggleSound,
  });

  final SqlChallengeModel challenge;
  final bool soundEnabled;
  final VoidCallback onClose;
  final VoidCallback onToggleSound;

  static const double _inProgressValue = 0.65;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      child: Row(
        children: [
          InkWell(
            onTap: onClose,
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
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 6,
                        ),
                      ],
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 20,
                color: AppColors.slate500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 14,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isDark
                    ? DesignTokens.borderDark
                    : AppColors.slate200.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: challenge.isCompleted ? 1.0 : _inProgressValue,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.emerald500,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          HeartsIndicator(
            remainingHearts: challenge.remainingHearts,
            maxHearts: challenge.maxHeartsDisplay,
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onToggleSound,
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
                soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                size: 20,
                color: soundEnabled ? AppColors.brand500 : AppColors.slate400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
