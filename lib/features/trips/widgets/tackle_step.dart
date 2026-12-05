import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/tackle.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/app_filter_dropdown.dart';
import '../../../features/profile/providers/settings_provider.dart';
import 'trip_form_helpers.dart';

/// Крок 3: Спорядження (снасті).
/// За замовчуванням показуються лише кілька найпопулярніших (за лічильником
/// виїздів). Решта доступні після натискання «Показати всі снасті».
class TackleStep extends StatefulWidget {
  final Set<String> selectedTackle;
  final ValueChanged<String> onTackleToggle;
  final VoidCallback onAddTackle;
  final List<Tackle> tackles;

  const TackleStep({
    super.key,
    required this.selectedTackle,
    required this.onTackleToggle,
    required this.onAddTackle,
    required this.tackles,
  });

  @override
  State<TackleStep> createState() => _TackleStepState();
}

class _TackleStepState extends State<TackleStep> {
  bool _showAll = false;
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _categoryFilter;

  static final Map<String, String> _categoryKeyMap = {
    'вудка': 'rod',
    'котушка': 'reel',
    'приманка': 'lure',
    'наживка': 'bait',
    'інше': 'other',
  };

  String _localizedCategory(String category, AppLocalizations l10n) {
    final key = _categoryKeyMap[category.toLowerCase()];
    return key != null ? l10n.t('tackle.category.$key') : category;
  }

  /// Базовий порядок категорій.
  static const List<String> _categoryOrder = [
    'Вудка',
    'Котушка',
    'Приманка',
    'Наживка',
    'Інше',
  ];

  /// Найпопулярніші снасті (за лічильником виїздів) — перші троє.
  List<Tackle> get _popularTackles {
    final sorted = List<Tackle>.from(widget.tackles)
      ..sort((a, b) => b.tripsCount.compareTo(a.tripsCount));
    return sorted.take(3).toList();
  }

  /// Снасті для скороченого вигляду: популярні плюс вибрані,
  /// щоб новододана снасть відразу була видна як вибрана.
  List<Tackle> get _visibleDefaultTackles {
    final popularIds = _popularTackles.map((t) => t.id).toSet();
    final selectedOthers = widget.tackles.where((t) =>
        widget.selectedTackle.contains(t.name) && !popularIds.contains(t.id))
        .toList();
    return [..._popularTackles, ...selectedOthers];
  }

  /// Усі снасті з урахуванням пошуку та фільтра (для розгорнутого вигляду).
  List<Tackle> get _allFilteredTackles {
    final q = _query.trim().toLowerCase();
    return widget.tackles.where((tackle) {
      if (_categoryFilter != null && tackle.category != _categoryFilter) {
        return false;
      }
      if (q.isNotEmpty && !tackle.name.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  List<String> _tackleFilterCategories() {
    final cats = widget.tackles.map((t) => t.category).toSet().toList()..sort();
    return cats;
  }

  Map<String, List<Tackle>> get _allByCategory {
    final result = <String, List<Tackle>>{};
    for (final tackle in _allFilteredTackles) {
      result.putIfAbsent(tackle.category, () => []).add(tackle);
    }
    return result;
  }

  List<String> _sortedCategories() {
    final present = _allByCategory.keys.toSet();
    final ordered = <String>[];
    for (final cat in _categoryOrder) {
      if (present.contains(cat)) ordered.add(cat);
    }
    final others = present.toList()..sort()..removeWhere((c) => _categoryOrder.contains(c));
    ordered.addAll(others);
    return ordered;
  }

  Color _categoryColor(String category, bool isDark) {
    final teal = isDark ? AppColors.primaryTealDark : AppColors.primaryTeal;
    switch (category) {
      case 'Вудка':
        return teal;
      case 'Котушка':
        return AppColors.accentGreen;
      case 'Приманка':
        return AppColors.accentAmber;
      case 'Наживка':
        return const Color(0xFF5E4B8B);
      default:
        return teal;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Вудка':
        return Icons.set_meal_outlined;
      case 'Котушка':
        return Icons.wb_sunny_outlined;
      case 'Приманка':
        return Icons.set_meal_outlined;
      case 'Наживка':
        return Icons.water_drop_outlined;
      default:
        return Icons.label_outlined;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    final visible = _visibleDefaultTackles;

    return TripSectionCard(
      stepNumber: '3',
      title: l10n.t('trips.add.step3.title'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок Снасті + лічильник вибраних + кнопка "+ Нова снасть"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.t('tackle.title'),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check,
                          size: 14,
                          color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.t('tackle.step.selected', {'count': widget.selectedTackle.length.toString()}),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: widget.onAddTackle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                      side: BorderSide(
                        color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                        width: 1,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 15),
                    label: Text(
                      l10n.t('trips.add.tackle_new'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Найпопулярніші снасті — завжди видимі
          if (visible.isNotEmpty) ...[
            TripFieldLabel(label: l10n.t('trips.add.tackle_popular')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: visible.map((tackle) {
                return TripTackleChip(
                  label: tackle.name,
                  isSelected: widget.selectedTackle.contains(tackle.name),
                  onTap: () => widget.onTackleToggle(tackle.name),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Кнопка показу усіх інших снастей
          SizedBox(
            width: double.infinity,
            height: 40,
            child: TextButton.icon(
              onPressed: () => setState(() => _showAll = !_showAll),
              style: TextButton.styleFrom(
                foregroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                _showAll ? Icons.expand_less : Icons.expand_more,
                size: 18,
              ),
              label: Text(
                _showAll ? l10n.t('trips.add.tackle_hide_all') : l10n.t('trips.add.tackle_show_all'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (_showAll) ...[
            // Фільтр за типом снасті
            TripFieldLabel(label: l10n.t('trips.add.tackle_type')),
            AppFilterDropdown<String>(
              label: null,
              hint: l10n.t('trips.add.tackle_type_hint'),
              allOptionLabel: l10n.t('trips.add.tackle_type_all'),
              value: _categoryFilter,
              items: _tackleFilterCategories()
                  .map((c) => AppFilterItem(value: c, label: _localizedCategory(c, l10n)))
                  .toList(),
              onChanged: (val) => setState(() => _categoryFilter = val),
            ),
            const SizedBox(height: 16),

            // Пошук по назві снасті
            TripFieldLabel(label: l10n.t('trips.add.tackle_search')),
            TripInputField(
              controller: _searchCtrl,
              hintText: l10n.t('trips.add.tackle_search_hint'),
              onChanged: (_) => setState(() => _query = _searchCtrl.text),
            ),
            const SizedBox(height: 16),

            if (_allFilteredTackles.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    _query.isNotEmpty || _categoryFilter != null
                        ? l10n.t('trips.add.tackle_no_match')
                        : l10n.t('trips.add.tackle_none'),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              ..._sortedCategories().expand((category) {
                final color = _categoryColor(category, isDark);
                return [
                  TripTackleCategoryHeader(
                    icon: _categoryIcon(category),
                    color: color,
                    title: _localizedCategory(category, l10n).toUpperCase(),
                  ),
                  ..._allByCategory[category]!.map((tackle) {
                    return TripTackleChip(
                      label: tackle.name,
                      isSelected: widget.selectedTackle.contains(tackle.name),
                      onTap: () => widget.onTackleToggle(tackle.name),
                    );
                  }),
                  const SizedBox(height: 12),
                ];
              }),
          ],
        ],
      ),
    );
  }
}
