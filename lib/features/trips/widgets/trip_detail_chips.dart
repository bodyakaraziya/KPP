import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../features/profile/providers/settings_provider.dart';

/// Чіп погоди (сонячно, температура і т.п.).
class TripDetailWeatherChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isHighlighted;

  const TripDetailWeatherChip({
    super.key,
    required this.icon,
    required this.label,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: isHighlighted
            ? (isDark ? AppColors.primaryTealDark.withValues(alpha: 0.35) : AppColors.lightTealBg)
            : (isDark ? AppColors.cardBackgroundDark : const Color(0xFFF3F7F6)),
        borderRadius: BorderRadius.circular(12),
        border: isHighlighted
            ? null
            : Border.all(
                color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
                width: 1,
              ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isHighlighted
                ? (isDark ? AppColors.primaryTealDark : AppColors.primaryTeal)
                : (isDark ? AppColors.textSecondaryDark : AppColors.textPrimary),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isHighlighted
                  ? (isDark ? AppColors.primaryTealDark : AppColors.primaryTeal)
                  : (isDark ? AppColors.textSecondaryDark : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Чіп спорядження (вудка, котушка, приманка).
class TripDetailGearChip extends StatelessWidget {
  final String text;

  const TripDetailGearChip({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : const Color(0xFFF3F7F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.wb_sunny_outlined,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
