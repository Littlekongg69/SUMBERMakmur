import 'package:flutter/material.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';

import '../../domain/entities/challenge_difficulty.dart';

/// Baris chip pill horizontal untuk memfilter challenge per tingkat kesulitan.
class DifficultyFilterBar extends StatelessWidget {
  const DifficultyFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ChallengeDifficulty selected;
  final ValueChanged<ChallengeDifficulty> onSelected;

  static const List<ChallengeDifficulty> _options = ChallengeDifficulty.values;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final difficulty = _options[index];
          final isSelected = difficulty == selected;
          return InkWell(
            onTap: () => onSelected(difficulty),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.brand500
                    : (isDark ? DesignTokens.surfaceDark : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brand500
                      : (isDark ? DesignTokens.borderDark : AppColors.slate200),
                ),
              ),
              child: Text(
                difficulty.displayLabel,
                style: AppTypography.caption.copyWith(
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? DesignTokens.textSecondaryDark
                          : AppColors.slate600),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
