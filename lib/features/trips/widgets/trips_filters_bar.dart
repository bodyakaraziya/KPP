import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/app_filter_dropdown.dart';
import '../../../features/profile/providers/settings_provider.dart';

/// Панель фільтрів виїздів (Водойма, Дата, Вид риби) зі сховаючим розгортанням.
///
/// Стан фільтрації керується викликаючим екраном; цей віджет лише приймає
/// поточні значення та викликає колбеки при зміні.
class TripsFiltersBar extends StatefulWidget {
  final String? waterBody;
  final String? period;
  final DateTimeRange? customDateRange;
  final String? fishType;
  final List<AppFilterItem<String>> waterBodyItems;
  final List<AppFilterItem<String>> fishTypeItems;
  final ValueChanged<String?> onWaterBodyChanged;
  final ValueChanged<String?> onPeriodChanged;
  final ValueChanged<DateTimeRange?> onDateRangeChanged;
  final ValueChanged<String?> onFishTypeChanged;
  final VoidCallback? onReset;

  const TripsFiltersBar({
    super.key,
    required this.waterBody,
    required this.period,
    required this.customDateRange,
    required this.fishType,
    required this.waterBodyItems,
    required this.fishTypeItems,
    required this.onWaterBodyChanged,
    required this.onPeriodChanged,
    required this.onDateRangeChanged,
    required this.onFishTypeChanged,
    this.onReset,
  });

  @override
  State<TripsFiltersBar> createState() => _TripsFiltersBarState();
}

class _TripsFiltersBarState extends State<TripsFiltersBar> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    final customRange = widget.customDateRange;
    final periodItems = [
      l10n.t('trips.filters.period_week'),
      l10n.t('trips.filters.period_month'),
      l10n.t('trips.filters.period_year'),
    ];

    String periodHint;
    if (customRange != null) {
      periodHint = l10n.t('trips.filters.period_custom', {
        'start': _fmt(customRange.start),
        'end': _fmt(customRange.end),
      });
    } else {
      periodHint = l10n.t('trips.filters.period_hint');
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Верхня шапка (клікабельна)
          InkWell(
            onTap: () => setState(() => isExpanded = !isExpanded),
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.filter_alt_outlined,
                      color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.t('trips.filters.title'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isExpanded
                              ? l10n.t('trips.filters.expanded_sub')
                              : l10n.t('trips.filters.sub'),
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),

          // Розгорнута частина
          if (isExpanded) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Divider(
                color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
                height: 1,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Фільтр за водоймою
                  AppFilterDropdown<String>(
                    label: l10n.t('trips.filters.water_body'),
                    hint: l10n.t('trips.filters.water_body_hint'),
                    allOptionLabel: l10n.t('trips.filters.water_body_all'),
                    value: widget.waterBody,
                    items: widget.waterBodyItems,
                    onChanged: widget.onWaterBodyChanged,
                  ),
                  const SizedBox(height: 14),
                  // Період + календар (власна дата)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('trips.filters.period'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: AppFilterDropdown<String>(
                              label: null,
                              hint: periodHint,
                              allOptionLabel: l10n.t('trips.filters.period_all'),
                              value: widget.period,
                              forceActiveColor: widget.customDateRange != null,
                              items: periodItems
                                  .map((name) => AppFilterItem(
                                        value: name,
                                        label: name,
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val == null) {
                                  widget.onPeriodChanged(null);
                                  widget.onDateRangeChanged(null);
                                } else {
                                  widget.onPeriodChanged(val);
                                  widget.onDateRangeChanged(null);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          _buildCalendarButton(isDark: isDark),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppFilterDropdown<String>(
                    label: l10n.t('trips.filters.fish_type'),
                    hint: l10n.t('trips.filters.fish_type_hint'),
                    allOptionLabel: l10n.t('trips.filters.fish_type_all'),
                    value: widget.fishType,
                    items: widget.fishTypeItems,
                    onChanged: widget.onFishTypeChanged,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: widget.onReset,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                            side: BorderSide(
                              color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
                              width: 1.2,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: SizedBox(
                            child: Center(
                              child: Text(
                                l10n.t('reset'),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => isExpanded = false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            l10n.t('apply'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Кнопка календаря для вибору власного періоду (свої дати).
  Widget _buildCalendarButton({required bool isDark}) {
    final range = widget.customDateRange;
    return InkWell(
      onTap: () => _pickCustomDateRange(isDark: isDark),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: range != null
              ? (isDark ? AppColors.primaryTealDark : AppColors.primaryTeal)
              : (isDark ? AppColors.cardBackgroundDark.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.55)),
          borderRadius: BorderRadius.circular(14),
          border: range == null
              ? Border.all(color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder, width: 1.2)
              : null,
        ),
        child: Icon(
          Icons.calendar_today,
          size: 20,
          color: range != null
              ? Colors.white
              : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondary),
        ),
      ),
    );
  }

  /// Вибір власного проміжку дат через календар.
  Future<void> _pickCustomDateRange({required bool isDark}) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: widget.customDateRange ??
          DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 7)),
            end: DateTime.now(),
          ),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      cancelText: l10n.t('statistics.date_picker.cancel'),
      confirmText: l10n.t('statistics.date_picker.confirm'),
      helpText: l10n.t('statistics.date_picker.help'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: AppColors.primaryTealDark,
                    onPrimary: Colors.white,
                    onSurface: AppColors.textPrimaryDark,
                  )
                : const ColorScheme.light(
                    primary: AppColors.primaryTeal,
                    onPrimary: Colors.white,
                    onSurface: AppColors.textPrimary,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      widget.onDateRangeChanged(picked);
      widget.onPeriodChanged(null);
    }
  }

  String _fmt(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }
}
