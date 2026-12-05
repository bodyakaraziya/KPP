import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';

/// Картка "Налаштування застосунку": тема та мова.
class AppSettingsCard extends StatelessWidget {
  final bool isDarkTheme;
  final String selectedLang;
  final VoidCallback onThemeLight;
  final VoidCallback onThemeDark;
  final ValueChanged<String> onLangChanged;

  const AppSettingsCard({
    super.key,
    required this.isDarkTheme,
    required this.selectedLang,
    required this.onThemeLight,
    required this.onThemeDark,
    required this.onLangChanged,
  });

  Widget _buildThemeOptionCard({
    required bool isLightCard,
    required bool isSelected,
    required VoidCallback onTap,
    required AppLocalizations l10n,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.lightTealBg
              : (isDarkTheme ? AppColors.cardBackgroundDark : Colors.white),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryTeal
                : (isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder),
            width: isSelected ? 1.6 : 1.2,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isLightCard
                    ? const Color(0xFFEAF2F0)
                    : const Color(0xFF152627),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: isLightCard
                          ? const Color(0xFFC5D5D2)
                          : const Color(0xFF2B4243),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: isLightCard
                          ? const Color(0xFFC5D5D2)
                          : const Color(0xFF2B4243),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Icon(
              isLightCard
                  ? Icons.wb_sunny_outlined
                  : Icons.nightlight_round_outlined,
              size: 18,
              color: isSelected
                  ? AppColors.primaryTeal
                  : (isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary),
            ),
            Text(
              isLightCard
                  ? l10n.t('settings.theme_light')
                  : l10n.t('settings.theme_dark'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? AppColors.primaryTeal
                    : (isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLangSegment({required String code, required String label}) {
    final bool isSelected = selectedLang == code;
    return GestureDetector(
      onTap: () => onLangChanged(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: isSelected ? AppColors.primaryTeal : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                color: isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                size: 20,
              ),
              SizedBox(width: 10),
              Text(
                l10n.t('settings.app_settings'),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Text(
            l10n.t('settings.theme'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildThemeOptionCard(
                  isLightCard: true,
                  isSelected: !isDarkTheme,
                  onTap: onThemeLight,
                  l10n: l10n,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildThemeOptionCard(
                  isLightCard: false,
                  isSelected: isDarkTheme,
                  onTap: onThemeDark,
                  l10n: l10n,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(
            color: isDarkTheme ? AppColors.cardBorderDark : Color(0xFFEEF3F1),
            height: 1,
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.language, color: isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal, size: 22),
                  SizedBox(width: 12),
                  Text(
                    l10n.t('profile.language'),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDarkTheme ? AppColors.cardBackgroundDark : const Color(0xFFE9EFED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildLangSegment(code: 'uk', label: l10n.t('profile.language.uk')),
                    _buildLangSegment(code: 'en', label: l10n.t('profile.language.en')),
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
