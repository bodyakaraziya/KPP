import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/app_fab.dart';
import '../../../core/widgets/app_filter_dropdown.dart';
import '../../../core/widgets/water_body_card.dart';
import '../providers/water_bodies_provider.dart';
import '../widgets/water_body_type_filter.dart';
import '../../profile/providers/settings_provider.dart';

class WaterBodiesScreen extends StatefulWidget {
  const WaterBodiesScreen({super.key});

  @override
  State<WaterBodiesScreen> createState() => _WaterBodiesScreenState();
}

class _WaterBodiesScreenState extends State<WaterBodiesScreen> {
  String? _filterType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<WaterBodiesProvider>();
    final settings = context.watch<SettingsProvider>();
    final waterBodies = provider.filterWaterBodies(type: _filterType);

    final bool canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: settings.isDarkTheme
          ? AppColors.backgroundBottomDark
          : AppColors.backgroundBottom,
      body: Container(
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
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (canPop) ...[
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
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
                ],

                // Шапка
                _buildHeader(context, settings),
                const SizedBox(height: 16),

                // Фільтр за типом водойми (стан керується локально на цьому екрані)
                WaterBodyTypeFilter(
                  type: _filterType,
                  items: provider.types
                      .map((type) => AppFilterItem(
                          value: type,
                          label: WaterBodyCard.localizedType(type, l10n)))
                      .toList(),
                  onChanged: (val) => setState(() => _filterType = val),
                ),
                const SizedBox(height: 20),

                // Лічильник записів
                Text(
                  '${provider.totalCount} ${_pluralizeWaterBodyCount(provider.totalCount, l10n)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),

                // Список карток водойм (даних з WaterBodiesProvider)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: waterBodies.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final wb = waterBodies[index];
                    return WaterBodyCard(
                      imageUrl: wb.imageUrl,
                      type: wb.type,
                      name: wb.name,
                      location: wb.location,
                      notes: wb.notes,
                      tripsCount:
                          '${wb.tripsCount} ${_pluralizeTripCount(wb.tripsCount, l10n)}',
                      onTap: () => showWaterBodyFormSheet(
                            context,
                            isEditing: true,
                            id: wb.id,
                            initialTripsCount: wb.tripsCount,
                            onSave: (updated) =>
                                context
                                    .read<WaterBodiesProvider>()
                                    .updateWaterBody(wb.id, updated),
                            initialName: wb.name,
                            initialType: wb.type,
                            initialLocation: wb.location,
                            initialNotes: wb.notes,
                            initialImageUrl: wb.imageUrl,
                          ),
                      onEdit: () => showWaterBodyFormSheet(
                        context,
                        isEditing: true,
                        id: wb.id,
                        initialTripsCount: wb.tripsCount,
                        onSave: (updated) =>
                            context.read<WaterBodiesProvider>().updateWaterBody(wb.id, updated),
                        initialName: wb.name,
                        initialType: wb.type,
                        initialLocation: wb.location,
                        initialNotes: wb.notes,
                        initialImageUrl: wb.imageUrl,
                      ),
                      onDelete: () => showDeleteWaterBodyDialog(
                        context,
                        onDelete: () =>
                            context.read<WaterBodiesProvider>().deleteWaterBody(wb.id),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: AppFab(
        heroTag: 'water_bodies_screen_fab',
        onPressed: () => showWaterBodyFormSheet(
          context,
          onSave: (body) =>
              context.read<WaterBodiesProvider>().addWaterBody(body),
        ),
        icon: Icons.add,
      ),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
    );
  }

  Widget _buildHeader(BuildContext context, SettingsProvider settings) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('water_bodies.title'),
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
          l10n.t('water_bodies.subtitle'),
          style: TextStyle(
            fontSize: 14,
            color: settings.isDarkTheme
                ? AppColors.textSecondaryDark
                : AppColors.textSecondary,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  String _pluralizeWaterBodyCount(int count, AppLocalizations l10n) {
    final locale = l10n.locale.languageCode;
    final n = count.abs();
    if (locale == 'uk') {
      if (n % 100 >= 11 && n % 100 <= 14) return l10n.t('water_body_count_many');
      switch (n % 10) {
        case 1: return l10n.t('water_body_count_one');
        case 2:
        case 3:
        case 4: return l10n.t('water_body_count_few');
        default: return l10n.t('water_body_count_many');
      }
    } else {
      return l10n.t(n == 1 ? 'water_body_count_one' : 'water_body_count_many');
    }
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
