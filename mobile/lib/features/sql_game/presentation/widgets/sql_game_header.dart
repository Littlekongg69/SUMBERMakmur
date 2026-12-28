import 'package:flutter/material.dart';
import 'package:sqlquest/core/theme/app_colors.dart';
import 'package:sqlquest/core/theme/app_typography.dart';
import 'package:sqlquest/core/theme/design_tokens.dart';

/// Header layar daftar challenge bergaya test-mobile3 dengan pil progres.
class SqlGameHeader extends StatelessWidget {
  const SqlGameHeader({
    super.key,
    required this.completedCount,
    required this.totalCount,
  });

  final int completedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Game',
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
                      color: AppColors.emerald500,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'SQL COOKING QUEST • SANDBOX',
                style: AppTypography.caption.copyWith(
                  color: AppColors.brand600.withValues(alpha: 0.85),
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.emerald500.withValues(alpha: 0.2)
                : AppColors.emerald50,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? AppColors.emerald500.withValues(alpha: 0.35)
                  : AppColors.emerald100,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 14,
                color: AppColors.emerald500,
              ),
              const SizedBox(width: 5),
              Text(
                '$completedCount/$totalCount Selesai',
                style: AppTypography.caption.copyWith(
                  color: AppColors.emerald600,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
