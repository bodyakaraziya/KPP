import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../profile/providers/settings_provider.dart';

/// Шапка профілю: заголовок + кнопка розгортання меню.
class ProfileHeader extends StatelessWidget {
  final VoidCallback onMenuTap;
  final bool isMenuOpen;

  const ProfileHeader({
    super.key,
    required this.onMenuTap,
    required this.isMenuOpen,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 70.0,
      child: Stack(
        children: [
          // Заголовок
          Positioned(
            left: 0,
            right: 60, // місце під кнопку меню
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.t('profile.title'),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  l10n.t('profile.subtitle'),
                  style: TextStyle(fontSize: 14, color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary),
                ),
              ],
            ),
          ),
          // Кнопка меню
          Positioned(
            right: 0,
            child: GestureDetector(
              onTap: onMenuTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
                    width: 1.2,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return RotationTransition(
                      turns: Tween<double>(begin: 0.0, end: 0.5).animate(animation),
                      child: child,
                    );
                  },
                  child: isMenuOpen
                      ? Icon(
                          Icons.clear,
                          color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                          size: 22,
                        )
                      : Icon(
                          Icons.menu_rounded,
                          color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                          size: 22,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
