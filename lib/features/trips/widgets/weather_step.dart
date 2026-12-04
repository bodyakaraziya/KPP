import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/app_filter_dropdown.dart';
import 'trip_form_helpers.dart';

/// Крок 2: Погода.
class WeatherStep extends StatelessWidget {
  final String selectedWeather;
  final ValueChanged<String> onWeatherChanged;
  final TextEditingController temperatureCtrl;
  final TextEditingController windCtrl;
  final TextEditingController pressureCtrl;

  const WeatherStep({
    super.key,
    required this.selectedWeather,
    required this.onWeatherChanged,
    required this.temperatureCtrl,
    required this.windCtrl,
    required this.pressureCtrl,
  });

  static const List<String> _weatherOptions = [
    'Сонячно',
    'Хмарно',
    'Дощ',
    'Вітряно',
    'Туман',
  ];

  String _weatherKey(String w) {
    switch (w) {
      case 'Сонячно':
        return 'weather.sunny';
      case 'Хмарно':
        return 'weather.cloudy';
      case 'Дощ':
        return 'weather.rainy';
      case 'Вітряно':
        return 'weather.windy';
      case 'Туман':
        return 'weather.foggy';
      default:
        return 'weather.sunny';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TripSectionCard(
      stepNumber: '2',
      title: l10n.t('trips.add.step2.title'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripFieldLabel(label: l10n.t('trips.add.temperature')),
          TripInputField(
            controller: temperatureCtrl,
            prefixIcon: Icons.wb_sunny_outlined,
          ),
          const SizedBox(height: 16),

          TripFieldLabel(label: l10n.t('trips.add.conditions')),
          AppFilterDropdown<String>(
            label: null,
            hint: l10n.t('trips.add.conditions_hint'),
            value: selectedWeather.isEmpty ? null : selectedWeather,
            items: _weatherOptions
                .map((w) => AppFilterItem(
                      value: w,
                      label: l10n.t(_weatherKey(w)),
                    ))
                .toList(),
            onChanged: (val) {
              if (val != null) onWeatherChanged(val);
            },
          ),
          const SizedBox(height: 16),

          TripFieldLabel(label: l10n.t('trips.add.wind')),
          TripInputField(
            controller: windCtrl,
            prefixIcon: Icons.air,
          ),
          const SizedBox(height: 16),

          TripFieldLabel(label: l10n.t('trips.add.pressure')),
          TripInputField(controller: pressureCtrl),
        ],
      ),
    );
  }
}
