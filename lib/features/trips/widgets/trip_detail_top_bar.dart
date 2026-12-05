import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../features/profile/providers/settings_provider.dart';

/// Верхня панель навігації та дій (кнопки "Назад", "Редагувати", "Видалити").
class TripDetailTopBar extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TripDetailTopBar({super.key, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chevron_left,
                  color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                  size: 22,
                ),
                SizedBox(width: 4),
                Text(
                  l10n.t('back'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            _buildActionIconButton(icon: Icons.edit_outlined, onTap: onEdit, isDark: isDark),
            const SizedBox(width: 8),
            _buildActionIconButton(icon: Icons.delete_outline, onTap: onDelete, isDark: isDark),
          ],
        ),
      ],
    );
  }

  Widget _buildActionIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardBackgroundDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
            width: 1.2,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
        ),
      ),
    );
  }
}
