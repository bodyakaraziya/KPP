import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../l10n/app_localizations.dart';
import '../models/tackle.dart';
import '../theme/app_theme.dart';
import '../utils/app_snackbar.dart';
import '../../features/profile/providers/settings_provider.dart';

/// Допоміжний клас для стилізації різних категорій снастей
class TackleStyle {
  final IconData icon;
  final Color bgColor;
  final Color accentColor;

  const TackleStyle({
    required this.icon,
    required this.bgColor,
    required this.accentColor,
  });

  static final Map<String, String> categoryKeyMap = {
    'вудка': 'rod',
    'котушка': 'reel',
    'приманка': 'lure',
    'наживка': 'bait',
    'інше': 'other',
  };

  static String localizedCategory(String category, AppLocalizations l10n) {
    final key = categoryKeyMap[category.toLowerCase()];
    return key != null ? l10n.t('tackle.category.$key') : category;
  }

  static TackleStyle fromCategory(String category) {
    switch (category.toLowerCase()) {
      case 'вудка':
        return const TackleStyle(
          icon: Icons.set_meal_outlined,
          bgColor: AppColors.lightTealBg,
          accentColor: AppColors.primaryTeal,
        );
      case 'котушка':
        return const TackleStyle(
          icon: Icons.wb_sunny_outlined,
          bgColor: AppColors.lightGreenBg,
          accentColor: AppColors.accentGreen,
        );
      case 'приманка':
        return const TackleStyle(
          icon: Icons.set_meal_outlined,
          bgColor: AppColors.lightAmberBg,
          accentColor: AppColors.accentAmber,
        );
      case 'наживка':
        return const TackleStyle(
          icon: Icons.water_drop_outlined,
          bgColor: Color(0xFFEDE7F6),
          accentColor: Color(0xFF5E4B8B),
        );
      default:
        return const TackleStyle(
          icon: Icons.wb_sunny_outlined,
          bgColor: Color(0xFFE8ECEB),
          accentColor: AppColors.textSecondary,
        );
    }
  }
}

class TackleCard extends StatelessWidget {
  final String category;
  final String name;
  final String notes;
  final String tripsCount;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TackleCard({
    super.key,
    required this.category,
    required this.name,
    required this.notes,
    required this.tripsCount,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final style = TackleStyle.fromCategory(category);
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    final localizedCategory = TackleStyle.localizedCategory(category, l10n);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      decoration: BoxDecoration(
        color: settings.isDarkTheme
            ? AppColors.cardBackgroundDark
            : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: settings.isDarkTheme
              ? AppColors.cardBorderDark
              : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Ділова частина картки (іконка + інформація) — дотик відкриває редагування.
          // Умисно знаходиться поза GestureDetector-кнопками дій, щоб тап по «Видалити»
          // не потрапляв в одну gesture-arenu з картковим onTap і не блокувався ним.
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  // Іконка категорії зліва
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: style.bgColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(style.icon, color: style.accentColor, size: 24),
                  ),
                  const SizedBox(width: 14),

                  // Основна інформація посередині
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Верхній рядок: Бейдж категорії + кількість виїздів
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: style.bgColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                localizedCategory.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: style.accentColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 13,
                                  color: settings.isDarkTheme
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  tripsCount,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: settings.isDarkTheme
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        // Назва снасті
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: settings.isDarkTheme
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimary,
                          ),
                        ),
                        if (notes.isNotEmpty) ...[
                          // Нотатки / опис
                          Text(
                            notes,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: settings.isDarkTheme
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Кнопки дій справа (Редагувати та Видалити) — саместні обробники натискання,
          // не потрапляють в gesture-arену карткового onTap.
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: onEdit,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: settings.isDarkTheme
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimary,
                ),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(height: 8),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: Color(0xFFB3261E),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Нижнє модальне вікно (Bottom Sheet) для додавання або редагування снасті
Future<void> showTackleFormSheet(
  BuildContext context, {
  bool isEditing = false,
  String? id,
  int initialTripsCount = 0,
  Future<void> Function(Tackle item)? onSave,
  String? initialCategory,
  String? initialName,
  String? initialNotes,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) {
      return _TackleFormSheetContent(
        isEditing: isEditing,
        id: id,
        initialTripsCount: initialTripsCount,
        onSave: onSave,
        initialCategory: initialCategory,
        initialName: initialName,
        initialNotes: initialNotes,
      );
    },
  );
}

class _TackleFormSheetContent extends StatefulWidget {
  final bool isEditing;
  final String? id;
  final int initialTripsCount;
  final Future<void> Function(Tackle item)? onSave;
  final String? initialCategory;
  final String? initialName;
  final String? initialNotes;

  const _TackleFormSheetContent({
    required this.isEditing,
    this.id,
    this.initialTripsCount = 0,
    this.onSave,
    this.initialCategory,
    this.initialName,
    this.initialNotes,
  });

  @override
  State<_TackleFormSheetContent> createState() =>
      _TackleFormSheetContentState();
}

class _TackleFormSheetContentState extends State<_TackleFormSheetContent> {
  late String _selectedCategory;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _notesCtrl;

  final List<String> _categories = const [
    'Вудка',
    'Котушка',
    'Приманка',
    'Наживка',
    'Інше',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory =
        (widget.initialCategory != null &&
            _categories.contains(widget.initialCategory))
        ? widget.initialCategory!
        : 'Вудка';
    _nameCtrl = TextEditingController(text: widget.initialName ?? '');
    _notesCtrl = TextEditingController(text: widget.initialNotes ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom > media.viewPadding.bottom
        ? media.viewInsets.bottom
        : media.viewPadding.bottom;
    return Container(
      margin: const EdgeInsets.only(top: 60),
      padding: EdgeInsets.fromLTRB(22, 12, 22, bottomInset),
      decoration: BoxDecoration(
        color: settings.isDarkTheme
            ? AppColors.cardBackgroundDark
            : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Верхній сірий індикатор (drag handle)
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: settings.isDarkTheme
                      ? AppColors.cardBorderDark
                      : AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Заголовок + стрілочка закриття
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.isEditing
                      ? l10n.t('tackle.add_editing')
                      : l10n.t('tackle.add'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: settings.isDarkTheme
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary,
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      color: settings.isDarkTheme
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimary,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              widget.isEditing
                  ? l10n.t('tackle.add_editing_sub')
                  : l10n.t('tackle.add_sub'),
              style: TextStyle(
                fontSize: 13,
                color: settings.isDarkTheme
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // Чіпи вибору категорії снасті
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final bool isSelected = _selectedCategory == cat;
                final catStyle = TackleStyle.fromCategory(cat);

                return InkWell(
                  onTap: () => setState(() => _selectedCategory = cat),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? catStyle.bgColor
                          : (settings.isDarkTheme
                                ? AppColors.cardBackgroundDark
                                : Colors.white),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? catStyle.accentColor
                            : (settings.isDarkTheme
                                  ? AppColors.cardBorderDark
                                  : AppColors.cardBorder),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          catStyle.icon,
                          size: 16,
                          color: isSelected
                              ? catStyle.accentColor
                              : (settings.isDarkTheme
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondary),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          TackleStyle.localizedCategory(cat, l10n),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? catStyle.accentColor
                                : (settings.isDarkTheme
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            // Поле: Назва або модель
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel(l10n.t('tackle.name'), settings),
                _buildTextField(
                  controller: _nameCtrl,
                  hintText: l10n.t('tackle.name_hint'),
                  settings: settings,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Поле: Нотатки (необов'язково)
            _buildLabel(l10n.t('tackle.notes'), settings),
            _buildTextField(
              controller: _notesCtrl,
              hintText: l10n.t('tackle.notes_hint'),
              maxLines: 3,
              maxLength: 500,
              settings: settings,
            ),
            const SizedBox(height: 22),

            // Основна кнопка ("+ Зберегти снасть" або "✓ Зберегти зміни")
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final name = _nameCtrl.text.trim();
                  if (name.isEmpty) {
                    showAppSnackBar(
                      context,
                      message: l10n.t('tackle.error.name_required'),
                      isError: true,
                    );
                    return;
                  }
                  final item = Tackle(
                    id:
                        widget.id ??
                        DateTime.now().millisecondsSinceEpoch.toString(),
                    userId: context.read<AuthProvider>().user?.uid ?? '',
                    category: _selectedCategory,
                    name: name,
                    notes: _notesCtrl.text.trim(),
                    tripsCount: widget.initialTripsCount,
                  );
                  try {
                    await widget.onSave?.call(item);
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      message: widget.isEditing
                          ? l10n.t('tackle.saved_updated')
                          : l10n.t('tackle.saved_added'),
                      isError: false,
                    );
                    Navigator.pop(context);
                  } catch (e) {
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      message: l10n.t('tackle.error.save_failed', {
                        'error': e.toString(),
                      }),
                      isError: true,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: settings.isDarkTheme
                      ? AppColors.primaryTealDark
                      : AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: Icon(
                  widget.isEditing ? Icons.check : Icons.add,
                  size: 20,
                ),
                label: Text(
                  widget.isEditing
                      ? l10n.t('tackle.save_editing')
                      : l10n.t('tackle.save'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Кнопка "Скасувати"
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l10n.t('cancel'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: settings.isDarkTheme
                        ? AppColors.primaryTealDark
                        : AppColors.primaryTeal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, SettingsProvider settings) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: settings.isDarkTheme
              ? AppColors.textSecondaryDark
              : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildTextField({
    String? initialValue,
    TextEditingController? controller,
    required String hintText,
    int maxLines = 1,
    int maxLength = 100,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
    required SettingsProvider settings,
  }) {
    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: settings.isDarkTheme
            ? AppColors.textPrimaryDark
            : AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: settings.isDarkTheme
              ? AppColors.textSecondaryDark
              : AppColors.textSecondary,
        ),
        filled: true,
        fillColor: settings.isDarkTheme
            ? AppColors.cardBackgroundDark
            : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: settings.isDarkTheme
                ? AppColors.cardBorderDark
                : AppColors.cardBorder,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: settings.isDarkTheme
                ? AppColors.primaryTealDark
                : AppColors.primaryTeal,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

/// Діалогове вікно підтвердження видалення снасті (відповідно до макета Figma)
Future<void> showDeleteTackleDialog(
  BuildContext context, {
  Future<void> Function()? onDelete,
}) {
  final l10n = AppLocalizations.of(context);
  final settings = context.read<SettingsProvider>();
  return showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) {
      return Dialog(
        backgroundColor: settings.isDarkTheme
            ? AppColors.cardBackgroundDark
            : Colors.white,
        surfaceTintColor: settings.isDarkTheme
            ? AppColors.cardBackgroundDark
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.delete_outline,
                color: Color(0xFFB3261E),
                size: 30,
              ),
              const SizedBox(height: 18),
              Text(
                l10n.t('tackle.delete.title'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: settings.isDarkTheme
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.t('tackle.delete.message'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: settings.isDarkTheme
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(
                      l10n.t('cancel'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: settings.isDarkTheme
                            ? AppColors.primaryTealDark
                            : AppColors.primaryTeal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      try {
                        await onDelete?.call();
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          message: l10n.t('tackle.deleted'),
                          isError: false,
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          message: l10n.t('tackle.error.delete_failed', {'error': e.toString()}),
                          isError: true,
                        );
                      }
                    },
                    child: Text(
                      l10n.t('delete'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB3261E),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
