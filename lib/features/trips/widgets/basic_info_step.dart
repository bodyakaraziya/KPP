import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/app_filter_dropdown.dart';
import '../../../features/profile/providers/settings_provider.dart';
import 'trip_form_helpers.dart';

/// Крок 1: Основна інформація (водойма, дата, час).
class BasicInfoStep extends StatelessWidget {
  final String selectedWaterBody;
  final List<String> waterBodyNames;
  final ValueChanged<String> onWaterBodyChanged;
  final TextEditingController dateCtrl;
  final TextEditingController startTimeCtrl;
  final TextEditingController endTimeCtrl;
  final String durationText;
  final VoidCallback onAddWaterBody;

  const BasicInfoStep({
    super.key,
    required this.selectedWaterBody,
    required this.waterBodyNames,
    required this.onWaterBodyChanged,
    required this.dateCtrl,
    required this.startTimeCtrl,
    required this.endTimeCtrl,
    required this.durationText,
    required this.onAddWaterBody,
  });

  /// Відкриває календар і записує дату у контролер у форматі ДД.ММ.РРРР.
  /// Нельзя обрати дату пізнішу за сьогоднішню.
  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && context.mounted) {
      dateCtrl.text =
          '${picked.day.toString().padLeft(2, '0')}.${picked.month.toString().padLeft(2, '0')}.${picked.year}';
    }
  }

  /// Спробує розпарсити дату у форматі ДД.ММ.РРРР.
  DateTime? _tryParseDate(String text) {
    try {
      final parts = text.trim().split('.');
      if (parts.length == 3) {
        return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      }
    } catch (_) {}
    return null;
  }

  /// Відкриває стандартний вибір часу і записує результат у контролер.
  /// Час не може бути пізнішим за зараз (для обраної дати).
  Future<void> _pickTime(
    BuildContext context,
    TextEditingController ctrl,
    TextEditingController dateCtrl,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && context.mounted) {
      final now = DateTime.now();
      final selectedDate = _tryParseDate(dateCtrl.text) ?? DateTime.now();
      final candidate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        picked.hour,
        picked.minute,
      );
      if (candidate.isAfter(now)) {
        showAppSnackBar(
          context,
          message: l10n.t('trips.error.time_future'),
          isError: true,
        );
        return;
      }
      ctrl.text =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    return TripSectionCard(
      stepNumber: '1',
      title: l10n.t('trips.add.step1.title'),
      initiallyExpanded: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripFieldLabel(label: l10n.t('trips.add.water_body')),
          AppFilterDropdown<String>(
            label: null,
            hint: l10n.t('trips.add.water_body_hint'),
            value: selectedWaterBody.isEmpty ? null : selectedWaterBody,
            items: waterBodyNames
                .map((name) => AppFilterItem(value: name, label: name))
                .toList(),
            onChanged: (val) {
              if (val != null) onWaterBodyChanged(val);
            },
          ),
          const SizedBox(height: 12),

          // Кнопка "+ Нова водойма"
          SizedBox(
            width: double.infinity,
            height: 46,
            child: TextButton.icon(
              onPressed: onAddWaterBody,
              style: TextButton.styleFrom(
                backgroundColor: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                foregroundColor: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                l10n.t('trips.add.new_water_body'),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TripFieldLabel(label: l10n.t('trips.add.date')),
          TripInputField(
            controller: dateCtrl,
            hintText: l10n.t('trips.add.date_hint'),
            maxLength: 10,
            readOnly: true,
            onTap: () => _pickDate(context),
          ),
          const SizedBox(height: 16),

          TripFieldLabel(label: l10n.t('trips.add.start_time')),
          TripInputField(
            controller: startTimeCtrl,
            hintText: l10n.t('trips.add.start_time_hint'),
            maxLength: 5,
            readOnly: true,
            onTap: () => _pickTime(context, startTimeCtrl, dateCtrl),
          ),
          const SizedBox(height: 16),

          TripFieldLabel(label: l10n.t('trips.add.end_time')),
          TripInputField(
            controller: endTimeCtrl,
            hintText: l10n.t('trips.add.end_time_hint'),
            maxLength: 5,
            readOnly: true,
            onTap: () => _pickTime(context, endTimeCtrl, dateCtrl),
          ),
          const SizedBox(height: 16),

          // Плашка Тривалість (перераховується автоматично при зміні часу)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: settings.isDarkTheme ? AppColors.cardBackgroundDark : const Color(0xFFEEF3F1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal, size: 20),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t('trips.add.duration'),
                      style: TextStyle(
                        fontSize: 12,
                        color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      durationText,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
