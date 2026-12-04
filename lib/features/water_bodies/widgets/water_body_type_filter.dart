import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/app_filter_dropdown.dart';
import '../../../features/profile/providers/settings_provider.dart';

/// Фільтр водойм за типом — кастомний випадаючий список.
///
/// Стан фільтра керується викликаючим екраном; цей віджет лише приймає
/// поточне значення та викликає колбек при зміні.
class WaterBodyTypeFilter extends StatelessWidget {
  final String? type;
  final List<AppFilterItem<String>> items;
  final ValueChanged<String?> onChanged;

  const WaterBodyTypeFilter({
    super.key,
    required this.type,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('water_bodies.filter_title'),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        AppFilterDropdown<String>(
          label: null,
          hint: l10n.t('water_bodies.filter_hint'),
          allOptionLabel: l10n.t('water_bodies.filter_all'),
          value: type,
          searchable: items.length > 6,
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
