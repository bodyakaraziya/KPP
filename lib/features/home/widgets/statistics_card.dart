import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/catch_item.dart';
import '../../../core/models/trip.dart';
import '../../trips/providers/trips_provider.dart';
import '../../statistics/models/statistics_data.dart';
import '../../profile/providers/settings_provider.dart';

/// Картка "Статистика сезону" на екрані Головна.
/// Показує реальну узагальнену статистику з TripsProvider за весь час,
/// завантажуючи улови з підколекції `catches` кожного виїзду.
class StatisticsCard extends StatefulWidget {
  final VoidCallback onStatisticsTap;

  const StatisticsCard({super.key, required this.onStatisticsTap});

  @override
  State<StatisticsCard> createState() => _StatisticsCardState();
}

class _StatisticsCardState extends State<StatisticsCard> {
  Future<Map<String, List<CatchItem>>>? _catchesFuture;
  String? _tripsKey;

  /// Завантажує улов для кожного виїзду з підколекції `trips/{tripId}/catches`
  /// і повертає мапу, ключовану за id виїзду.
  Future<Map<String, List<CatchItem>>> _loadCatches(List<Trip> trips) async {
    final result = <String, List<CatchItem>>{};
    final tripsProvider = context.read<TripsProvider>();
    for (final t in trips) {
      try {
        result[t.id] = await tripsProvider.getCatches(t.id);
      } catch (_) {
        result[t.id] = const <CatchItem>[];
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tripsProvider = context.watch<TripsProvider>();
    final settings = context.watch<SettingsProvider>();
    final trips = tripsProvider.trips;

    // Перезавантажуємо улови, якщо список виїздів змінився, оновився улов або змінився період статистики.
    final period = StatPeriod.yearToDate;
    final key = '${trips.map((t) => t.id).join('|')}|${tripsProvider.catchUpdateVersion}|$period';
    if (_catchesFuture == null || _tripsKey != key) {
      _tripsKey = key;
      _catchesFuture = _loadCatches(trips);
    }

    return FutureBuilder<Map<String, List<CatchItem>>>(
      future: _catchesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder, width: 1.2),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final catchesByTripId = snapshot.data ?? const <String, List<CatchItem>>{};
        final stats = computeStats(
          trips: trips,
          period: period,
          catchesByTripId: catchesByTripId,
          t: l10n.t,
        );
        final records = stats['records'] as List;
        final topRecord = records.isNotEmpty ? records.first as Map<String, dynamic> : null;
        final bestCatch = stats['bestCatch'] as String?;
        final hasBestCatch = bestCatch != null && bestCatch != '—';

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('home.season_stats'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    l10n.t('home.season_stats_subtitle'),
                    style: TextStyle(fontSize: 13, color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildStatMiniBox(
                      icon: Icons.calendar_today_outlined,
                      iconBgColor: AppColors.lightTealBg,
                      iconColor: AppColors.primaryTeal,
                      label: l10n.t('home.season_stats_sub'),
                      value: stats['tripsCount'] as String,
                      isDark: settings.isDarkTheme,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatMiniBox(
                      icon: Icons.set_meal_outlined,
                      iconBgColor: AppColors.lightGreenBg,
                      iconColor: AppColors.accentGreen,
                      label: l10n.t('home.total_catch'),
                      value: stats['totalWeight'] as String,
                      isDark: settings.isDarkTheme,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.lightAmberBg.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.lightAmberBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.emoji_events_outlined,
                        color: AppColors.accentAmber,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('home.best_trophy'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                              letterSpacing: 0.4,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            topRecord != null &&
                                    topRecord['name'] != null &&
                                    (topRecord['name'] as String).isNotEmpty
                                ? '${topRecord['name']} · ${topRecord['spot']}'
                                : '—',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasBestCatch) ...[
                      const SizedBox(width: 8),
                      Text(
                        bestCatch,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentAmber,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton(
                  onPressed: widget.onStatisticsTap,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.lightTealBg,
                    foregroundColor: AppColors.primaryTeal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.t('home.detailed_stats'),
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatMiniBox({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : const Color(0xFFF7FAF9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: (isDark ? AppColors.cardBorderDark : AppColors.cardBorder)
              .withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
