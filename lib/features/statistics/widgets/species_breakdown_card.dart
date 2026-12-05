import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../profile/providers/settings_provider.dart';

/// Картка "Рекорди за видами" із прогрес-барами найвагомих трофейів.
class SpeciesBreakdownCard extends StatelessWidget {
  final Map<String, dynamic> stats;

  const SpeciesBreakdownCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    final List<Map<String, dynamic>> records = List<Map<String, dynamic>>.from(
      stats['records'] as List,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.t('statistics.species'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
              Icon(
                Icons.emoji_events_outlined,
                color: settings.isDarkTheme ? AppColors.primaryTealDark.withValues(alpha: 0.8) : AppColors.primaryTeal.withValues(alpha: 0.8),
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.t('statistics.species_trophies'),
            style: TextStyle(
              fontSize: 13,
              color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          ...records.asMap().entries.map((entry) {
            final int index = entry.key;
            final Map<String, dynamic> item = entry.value;
            final bool isTopRecord = index == 0;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == records.length - 1 ? 0 : 16,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              item['name'] as String,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '• ${item['spot']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isTopRecord
                              ? AppColors.primaryTeal.withValues(alpha: 0.12)
                              : (settings.isDarkTheme ? const Color(0xFF2B3A3A) : const Color(0xFFF3F7F6)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item['weight'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isTopRecord
                                ? AppColors.primaryTeal
                                : (settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0.0,
                        end: item['share'] as double,
                      ),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: settings.isDarkTheme
                              ? const Color(0xFF2B3A3A)
                              : const Color(0xFFE9EFED),
                          color: isTopRecord
                              ? AppColors.primaryTeal
                              : AppColors.primaryTeal.withValues(alpha: 0.65),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
