import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/catch_item.dart';
import '../../../core/models/trip.dart';
import '../../../core/widgets/trip_card.dart';
import '../providers/trips_provider.dart';
import '../../tackle/providers/tackle_provider.dart';
import '../../water_bodies/providers/water_bodies_provider.dart';
import '../widgets/trip_detail_catch_item.dart';
import '../widgets/trip_detail_chips.dart';
import '../widgets/trip_detail_hero_card.dart';
import '../widgets/trip_detail_section_card.dart';
import '../widgets/trip_detail_top_bar.dart';
import '../../profile/providers/settings_provider.dart';
import 'add_trip_screen.dart';

String _formatTripDate(BuildContext context, DateTime date, String startTime) {
  final l10n = AppLocalizations.of(context);
  return '${date.day} ${l10n.monthShort(date.month)} · $startTime';
}

/// Екран деталей виїзду — приймає повний об’єкт [Trip] і відображає
/// реальні збережені дані замість захардкожених значень.
class TripDetailScreen extends StatelessWidget {
  final Trip trip;

  const TripDetailScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateStr = _formatTripDate(context, trip.date, trip.startTime);
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              settings.isDarkTheme ? AppColors.backgroundTopDark : AppColors.backgroundTop,
              settings.isDarkTheme ? AppColors.backgroundBottomDark : AppColors.backgroundBottom,
            ],
            stops: [0.0, 0.35],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Верхня панель навігації та дій
                TripDetailTopBar(
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddTripScreen(trip: trip),
                      ),
                    );
                  },
                  onDelete: () => showDeleteTripDialog(
                    context,
                    onDelete: () async {
                      final waterBodiesProvider = context
                          .read<WaterBodiesProvider>();
                      final tackleProvider = context.read<TackleProvider>();
                      final tripsProvider = context.read<TripsProvider>();
                      await waterBodiesProvider.decrementTripsCount(
                        trip.waterBodyName,
                      );
                      // Зменшуємо лічильники виїздів для всіх снастей цього виїзду.
                      for (final tackleName in trip.tackle) {
                        await tackleProvider.decrementTripsCount(tackleName);
                      }
                      await tripsProvider.deleteTrip(trip.id);

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Головне фото виїзду (Hero Card)
                TripDetailHeroCard(
                  imageUrl: trip.imageUrl,
                  temperature: trip.temperature,
                  tripDate: dateStr,
                  tripLocation: trip.location,
                ),
                const SizedBox(height: 16),

                // 3. Картка "Погода"
                TripDetailSectionCard(
                  title: l10n.t('trips.detail.weather'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TripDetailWeatherChip(
                        icon: Icons.wb_sunny_outlined,
                        label: trip.weather,
                        isHighlighted: true,
                      ),
                      TripDetailWeatherChip(
                        icon: Icons.wb_sunny_outlined,
                        label: trip.temperature,
                        isHighlighted: true,
                      ),
                      TripDetailWeatherChip(
                        icon: Icons.air,
                        label: trip.wind,
                        isHighlighted: true,
                      ),
                      TripDetailWeatherChip(
                        icon: Icons.access_time,
                        label: trip.pressure,
                        isHighlighted: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Картка "Снасті"
                TripDetailSectionCard(
                  title: l10n.t('trips.detail.tackle'),
                  child: trip.tackle.isEmpty
                      ? Text(
                          l10n.t('trips.detail.no_tackle'),
                          style: TextStyle(
                            fontSize: 14,
                            color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (int i = 0; i < trip.tackle.length; i++) ...[
                              TripDetailGearChip(text: trip.tackle[i]),
                              if (i < trip.tackle.length - 1)
                                const SizedBox(height: 8),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: 16),

                // 5. Картка "Улов"
                StreamBuilder<List<CatchItem>>(
                  stream: context.read<TripsProvider>().watchCatches(trip.id),
                  builder: (context, snapshot) {
                    final catches = snapshot.data ?? [];
                    return TripDetailSectionCard(
                      title: l10n.t('trips.detail.catch'),
                      badgeText: '${catches.length} ${_pluralizeCatchCount(catches.length, l10n)}',
                      child: catches.isEmpty
                          ? Text(
                              l10n.t('trips.detail.no_catch'),
                              style: TextStyle(
                                fontSize: 14,
                                color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                              ),
                            )
                          : Column(
                              children: [
                                for (int i = 0; i < catches.length; i++) ...[
                                  TripDetailCatchItem(
                                    imageUrl: catches[i].imageUrl,
                                    fishName: catches[i].fishName,
                                    weight: catches[i].weight,
                                    length: catches[i].length,
                                    time: catches[i].time,
                                  ),
                                  if (i < catches.length - 1)
                                    const SizedBox(height: 12),
                                ],
                              ],
                            ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // 6. Картка "Нотатки"
                TripDetailSectionCard(
                  title: l10n.t('trips.detail.notes'),
                  child: Text(
                    trip.notes.isNotEmpty ? trip.notes : l10n.t('trips.detail.no_notes'),
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _pluralizeCatchCount(int count, AppLocalizations l10n) {
    final locale = l10n.locale.languageCode;
    final n = count.abs();
    if (locale == 'uk') {
      if (n % 100 >= 11 && n % 100 <= 14) return l10n.t('catch_count_many');
      switch (n % 10) {
        case 1: return l10n.t('catch_count_one');
        case 2:
        case 3:
        case 4: return l10n.t('catch_count_few');
        default: return l10n.t('catch_count_many');
      }
    } else {
      return l10n.t(n == 1 ? 'catch_count_one' : 'catch_count_many');
    }
  }
}
