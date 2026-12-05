import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/tackle.dart';
import '../../../core/widgets/tackle_card.dart';
import '../../tackle/providers/tackle_provider.dart';
import '../../profile/providers/settings_provider.dart';

/// Картка "Мій арсенал" на екрані Головна.
/// Показує реальні останні додані снасті з TackleProvider замість захардкоджених.
class ArsenalCard extends StatelessWidget {
  final VoidCallback onTackleTap;

  const ArsenalCard({super.key, required this.onTackleTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<TackleProvider>();
    final settings = context.watch<SettingsProvider>();
    final tackles = provider.allTackles;
    // Найпопулярніші снасті за кількістю виїздів (tripsCount)
    final popular = [...tackles]
      ..sort((a, b) => b.tripsCount.compareTo(a.tripsCount));
    final topPopular = popular.take(2).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.t('home.arsenal'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                l10n.t('home.arsenal_sub'),
                style: TextStyle(
                  fontSize: 13,
                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (topPopular.isEmpty) ...[
            // Порожній стан — снастей ще немає
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: settings.isDarkTheme ? const Color(0xFF1B2A28) : const Color(0xFFF3F8F6),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.set_meal_outlined,
                    color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    size: 32,
                  ),
                  SizedBox(height: 10),
                  Text(
                    l10n.t('home.no_tackle'),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    l10n.t('home.arsenal_add_first'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            ...topPopular.map((t) => _buildTackleItem(t, l10n, settings.isDarkTheme)),
          ],
          SizedBox(height: topPopular.isEmpty ? 30 : 18),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: TextButton(
              onPressed: onTackleTap,
              style: TextButton.styleFrom(
                backgroundColor: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                foregroundColor: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.t('home.arsenal_all'),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTackleItem(Tackle t, AppLocalizations l10n, bool isDark) {
    final style = TackleStyle.fromCategory(t.category);
    final localizedCategory = TackleStyle.localizedCategory(t.category, l10n);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: style.bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(style.icon, color: style.accentColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedCategory.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
