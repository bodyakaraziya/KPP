import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_fab.dart';
import '../../../core/widgets/app_filter_dropdown.dart';
import '../../../core/widgets/water_body_card.dart';
import '../providers/water_bodies_provider.dart';
import '../widgets/water_body_type_filter.dart';
import '../../../core/utils/ukrainian_plural.dart';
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
                      padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chevron_left,
                            color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                            size: 20,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Назад',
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
                      .map((type) => AppFilterItem(value: type, label: type))
                      .toList(),
                  onChanged: (val) => setState(() => _filterType = val),
                ),
                const SizedBox(height: 20),

                // Лічильник записів
                Text(
                  '${provider.totalCount} ${pluralize(provider.totalCount, 'запис', 'записи', 'записів')}',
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
                          '${wb.tripsCount} ${pluralize(wb.tripsCount, 'виїзд', 'виїзди', 'виїздів')}',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Водойми',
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
          'Місця, куди хочеться повертатися',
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
}
