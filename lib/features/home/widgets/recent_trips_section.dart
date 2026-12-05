import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/models/trip.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../features/profile/providers/settings_provider.dart';
import '../../trips/providers/trips_provider.dart';
import '../../trips/screens/trip_detail_screen.dart';
import 'recent_trip_card.dart';

/// Секція "Останні виїзди" на екрані Головна.
/// Показує реально три останні виїзди з TripsProvider; якщо виїздів немає — повідомляє користувача.
class RecentTripsSection extends StatelessWidget {
  const RecentTripsSection({super.key});

  String _formatTripDate(BuildContext context, Trip trip) {
    final l10n = AppLocalizations.of(context);
    final h = trip.date.hour.toString().padLeft(2, '0');
    final m = trip.date.minute.toString().padLeft(2, '0');
    return '${trip.date.day} ${l10n.monthShort(trip.date.month)} · $h:$m';
  }

  String _catchSummary(BuildContext context, Trip trip) {
    final l10n = AppLocalizations.of(context);
    if (trip.maxWeightFishName.isNotEmpty && trip.maxWeight.isNotEmpty) {
      final weight = trip.maxWeight.replaceAll(RegExp(r'\s*(кг|kg)\s*$', caseSensitive: false), '').trim();
      return '${trip.maxWeightFishName} · $weight ${l10n.t('unit.kg')}';
    }
    final first = trip.fishNames.isNotEmpty ? trip.fishNames.first : '';
    return first.isNotEmpty ? first : l10n.t('home.no_catch');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    final tripsProvider = context.watch<TripsProvider>();
    final allTrips = tripsProvider.trips;

    // Три останні виїзди (найсвіжіші за датою)
    final sorted = List<Trip>.of(allTrips)..sort((a, b) => b.date.compareTo(a.date));
    final recent = sorted.take(3).toList();

    Widget sectionHeader() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('home.recent_trips'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.t('home.recent_trips_sub'),
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary),
          ),
        ],
      );
    }

    if (recent.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeader(),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardBackgroundDark : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.event_busy_outlined,
                  size: 40,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.t('trips.empty'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.t('home.add_first_trip'),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Картки останніх виїздів з відступом між ними
    final cardWidgets = <Widget>[];
    for (int i = 0; i < recent.length; i++) {
      final trip = recent[i];
      cardWidgets.add(RecentTripCard(
        title: trip.waterBodyName,
        date: _formatTripDate(context, trip),
        catchSummary: _catchSummary(context, trip),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TripDetailScreen(trip: trip),
            ),
          );
        },
      ));
      if (i < recent.length - 1) {
        cardWidgets.add(const SizedBox(height: 16));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeader(),
        const SizedBox(height: 16),
        ...cardWidgets,
      ],
    );
  }
}
