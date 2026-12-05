import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/tackle.dart';
import '../../../core/widgets/app_fab.dart';
import '../../../core/widgets/tackle_card.dart';
import '../../trips/widgets/trip_form_helpers.dart';
import '../providers/tackle_provider.dart';
import '../widgets/tackle_category_filters.dart';
import '../../profile/providers/settings_provider.dart';

class TackleScreen extends StatefulWidget {
  const TackleScreen({super.key});

  @override
  State<TackleScreen> createState() => _TackleScreenState();
}

class _TackleScreenState extends State<TackleScreen> {
  late final TextEditingController _searchCtrl;
  String? _filterCategory;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Снасті беруться з TackleProvider.
    // Фільтрація керується локально на цьому екрані.
    final provider = context.watch<TackleProvider>();
    final settings = context.watch<SettingsProvider>();
    final tackles = provider.filterTackles(
      category: _filterCategory,
      searchQuery: _searchQuery,
    );

    return Scaffold(
      backgroundColor: settings.isDarkTheme
          ? AppColors.backgroundBottomDark
          : AppColors.backgroundBottom,
      floatingActionButton: AppFab(
        onPressed: () => showTackleFormSheet(
          context,
          onSave: (item) => context.read<TackleProvider>().addTackle(item),
        ),
        icon: Icons.add,
        heroTag: 'tackle_screen_fab',
      ),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              settings.isDarkTheme ? AppColors.backgroundTopDark : AppColors.backgroundTop,
              settings.isDarkTheme ? AppColors.backgroundBottomDark : AppColors.backgroundBottom,
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Кнопка "< Головна"
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.chevron_left,
                                color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.t('back'),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // 1. Шапка: Заголовок "Снасті" + Кнопка "+ Додати снасть"
                      _buildHeader(context, settings),
                      const SizedBox(height: 20),

                      // 2. Фільтри категорій з лічильниками (стан керується локально)
                      TackleCategoryFilters(
                        category: _filterCategory,
                        allTackles: provider.allTackles,
                        onChanged: (val) => setState(() => _filterCategory = val),
                      ),
                      const SizedBox(height: 18),

                      // 3. Пошук снасті за назвою (стан керується локально)
                      TripFieldLabel(label: l10n.t('tackle.search')),
                      TripInputField(
                        controller: _searchCtrl,
                        hintText: l10n.t('tackle.name_hint'),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                      const SizedBox(height: 20),

                      Divider(
                        color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
                        height: 1,
                      ),
                      const SizedBox(height: 20),

                      // 4. Заголовок "Мій арсенал [N]"
                      Row(
                        children: [
                          Text(
                            l10n.t('tackle.subtitle'),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: settings.isDarkTheme
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: settings.isDarkTheme
                                  ? AppColors.cardBackgroundDark
                                  : AppColors.lightTealBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${tackles.length}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index.isOdd) return const SizedBox(height: 14);
                      final tackleIndex = index ~/ 2;
                      return _buildTackleCard(context, l10n, tackles[tackleIndex]);
                    },
                    childCount: tackles.isEmpty ? 0 : tackles.length * 2 - 1,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SettingsProvider settings) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t('tackle.title'),
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: settings.isDarkTheme
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 6),
            Text(
              l10n.t('tackle.subtitle_desc'),
              style: TextStyle(
                fontSize: 14,
                color: settings.isDarkTheme
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Картка однієї снасті у списку на екрані.
  Widget _buildTackleCard(BuildContext context, AppLocalizations l10n, Tackle t) {
    return TackleCard(
      category: t.category,
      name: t.name,
      notes: t.notes,
      tripsCount: '${t.tripsCount} ${_pluralizeTripCount(t.tripsCount, l10n)}',
      onTap: () => showTackleFormSheet(
        context,
        isEditing: true,
        id: t.id,
        initialTripsCount: t.tripsCount,
        onSave: (updated) =>
            context.read<TackleProvider>().updateTackle(t.id, updated),
        initialCategory: t.category,
        initialName: t.name,
        initialNotes: t.notes,
      ),
      onEdit: () => showTackleFormSheet(
        context,
        isEditing: true,
        id: t.id,
        initialTripsCount: t.tripsCount,
        onSave: (updated) =>
            context.read<TackleProvider>().updateTackle(t.id, updated),
        initialCategory: t.category,
        initialName: t.name,
        initialNotes: t.notes,
      ),
      onDelete: () => showDeleteTackleDialog(
        context,
        onDelete: () => context.read<TackleProvider>().deleteTackle(t.id),
      ),
    );
  }

  String _pluralizeTripCount(int count, AppLocalizations l10n) {
    final locale = l10n.locale.languageCode;
    final n = count.abs();
    if (locale == 'uk') {
      if (n % 100 >= 11 && n % 100 <= 14) return l10n.t('trip_count_many');
      switch (n % 10) {
        case 1: return l10n.t('trip_count_one');
        case 2:
        case 3:
        case 4: return l10n.t('trip_count_few');
        default: return l10n.t('trip_count_many');
      }
    } else {
      return l10n.t(n == 1 ? 'trip_count_one' : 'trip_count_many');
    }
  }
}
