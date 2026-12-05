import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/catch_item.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../features/profile/providers/settings_provider.dart';
import 'trip_form_helpers.dart';
import 'photo_picker_dialog.dart';

/// Крок 4: Улов.
class CatchStep extends StatefulWidget {
  final List<CatchItem> catchItems;
  final VoidCallback onAddFish;
  final ValueChanged<int> onRemoveFish;
  /// Редагувати існуючу позицію улову за індексом.
  final ValueChanged<int>? onEditFish;
  /// Чи розгорнута панель зараз (керується батьківським екраном).
  final bool expanded;
  /// Викликається при натисканні на заголовок (розгорнути / згорнути).
  final VoidCallback? onToggle;

  const CatchStep({
    super.key,
    required this.catchItems,
    required this.onAddFish,
    required this.onRemoveFish,
    this.onEditFish,
    this.expanded = false,
    this.onToggle,
  });

  @override
  State<CatchStep> createState() => _CatchStepState();
}

class _CatchStepState extends State<CatchStep> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          // Заголовок — клік згортає / розгортає секцію
          InkWell(
            onTap: widget.onToggle ?? () => setState(() {}),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      // Номер підрозділа замість кількості улову
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '4',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.t('trips.add.catch'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: widget.onAddFish,
                        style: TextButton.styleFrom(
                          backgroundColor: isDark ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                          foregroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(
                          l10n.t('trips.add.catch_add_fish'),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        widget.expanded ? Icons.expand_less : Icons.expand_more,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Зміст секції — анімоване з'явлення / зникнення
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: widget.expanded
                ? Padding(
                    padding: const EdgeInsets.only(
                      left: 18,
                      right: 18,
                      bottom: 18,
                      top: 18,
                    ),
                    child: _buildContent(context),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.catchItems.isEmpty) ...[
          // Порожній стан улову
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardBackgroundDark : const Color(0xFFF3F8F6),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.set_meal_outlined,
                  color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                  size: 32,
                ),
                SizedBox(height: 10),
                Text(
                  l10n.t('trips.add.catch_empty'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.t('trips.add.catch_empty_sub'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ] else
          Column(
            children: List.generate(
              widget.catchItems.length,
              (index) => _buildCatchItem(context, index, widget.catchItems[index]),
            ),
          ),
      ],
    );
  }

  Widget _buildCatchItem(BuildContext context, int index, CatchItem item) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : const Color(0xFFF3F8F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: widget.onEditFish != null
                ? GestureDetector(
                    onTap: () => widget.onEditFish!(index),
                    behavior: HitTestBehavior.opaque,
                    child: _buildCatchItemContent(context, item),
                  )
                : _buildCatchItemContent(context, item),
          ),
          if (widget.onEditFish != null)
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                size: 20,
              ),
              color: Colors.transparent,
              onPressed: () => widget.onEditFish!(index),
              tooltip: l10n.t('catch.edit_title'),
              visualDensity: VisualDensity.compact,
            ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFFB3261E),
              size: 20,
            ),
            color: Colors.transparent,
            onPressed: () => widget.onRemoveFish(index),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildCatchItemContent(BuildContext context, CatchItem item) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox.fromSize(
            size: const Size(56, 56),
            child: item.imageFile != null
                ? Image.file(
                    File(item.imageFile!.path),
                    fit: BoxFit.cover,
                  )
                : item.imageUrl.isNotEmpty
                    ? Image.network(
                        item.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _fishPhotoPlaceholder(isDark),
                      )
                    : _fishPhotoPlaceholder(isDark),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.fishName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  if (item.weight.isNotEmpty) CatchItem.formatWeight(item.weight, unit: l10n.t('unit.kg')),
                  if (item.length.isNotEmpty) CatchItem.formatLength(item.length, unit: l10n.t('unit.cm')),
                  if (item.time.isNotEmpty) item.time,
                ].join(' · '),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fishPhotoPlaceholder(bool isDark) => Container(
        color: isDark ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
        child: Icon(
          Icons.set_meal_outlined,
          color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
          size: 24,
        ),
      );
}

/// Діалог створення або редагування однієї позиції улову.
/// Оформлено аналогічно формі додавання снасті: підпис окремо від поля,
/// фото зверху, кнопки «Зберегти» / «Скасувати» підійшли вертикально.
/// Коли передано [item], форма відкривається в режимі редагування з
/// попередньо заповненими даними цієї позиції.
class FishItemFormDialog extends StatefulWidget {
  final String? initialImageUrl;
  /// Існуюча позиція улову для редагування. Якщо null — форма створення нового улову.
  final CatchItem? item;
  /// Час початку виїзду (HH:MM) — межа для валідації часу лову.
  final String startTime;
  /// Час кінця виїзду (HH:MM) — межа для валідації часу лову.
  final String endTime;

  const FishItemFormDialog({
    super.key,
    this.initialImageUrl,
    this.item,
    required this.startTime,
    required this.endTime,
  });

  @override
  State<FishItemFormDialog> createState() => _FishItemFormDialogState();
}

class _FishItemFormDialogState extends State<FishItemFormDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _lengthCtrl;
  late final TextEditingController _timeCtrl;
  String? _imageUrl; // існуюче посилання (з initialImageUrl або item)
  XFile? _imageFile; // нове вибране локальне фото (ще не завантажене у хмару)

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameCtrl = TextEditingController(text: item?.fishName ?? '');
    _weightCtrl = TextEditingController(text: item?.weight ?? '');
    _lengthCtrl = TextEditingController(text: item?.length ?? '');
    _timeCtrl = TextEditingController(text: item?.time ?? '');
    _imageUrl = item?.imageUrl ?? widget.initialImageUrl;
  }

  /// Перетворює рядок часу HH:MM на хвилини від півночі (або null, якщо невірний формат).
  int? _timeToMinutes(String t) {
    try {
      final parts = t.trim().split(':');
      if (parts.length == 2) {
        return int.parse(parts[0]) * 60 + int.parse(parts[1]);
      }
    } catch (_) {}
    return null;
  }

  /// Перевіряє, чи час лову лежить в межах часу виїзду [startTime, endTime].
  bool _catchTimeInTripRange(String time) {
    final start = _timeToMinutes(widget.startTime);
    final end = _timeToMinutes(widget.endTime);
    final minutes = _timeToMinutes(time);
    if (start == null || end == null || minutes == null) return true;
    return minutes >= start && minutes <= end;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _lengthCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await showDialog<XFile?>(
      context: context,
      builder: (_) => PhotoPickerDialog(
        onReset: () {
          setState(() {
            _imageFile = null;
            _imageUrl = null;
          });
        },
      ),
    );
    if (mounted && file != null) {
      setState(() => _imageFile = file);
    }
  }

  /// Обирає час лову через системний годинник, замість ручного введення.
  /// Годинник завжди повертає коректний час, додаткова валідація не потрібна.
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (mounted && picked != null) {
      setState(() {
        _timeCtrl.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      showAppSnackBar(
        context,
        message: l10n.t('catch.error.name_required'),
        isError: true,
      );
      return;
    }
    final weight = _weightCtrl.text.trim().replaceAll(RegExp(r'\s*кг\s*$', caseSensitive: false), '').replaceAll('.', ',');
    final length = _lengthCtrl.text.trim().replaceAll(RegExp(r'\s*см\s*$', caseSensitive: false), '').replaceAll('.', ',');
    if (weight.isNotEmpty && !_isNumeric(weight)) {
      showAppSnackBar(
        context,
        message: l10n.t('catch.error.weight_invalid'),
        isError: true,
      );
      return;
    }
    if (length.isNotEmpty && !_isNumeric(length)) {
      showAppSnackBar(
        context,
        message: l10n.t('catch.error.length_invalid'),
        isError: true,
      );
      return;
    }
    final time = _timeCtrl.text.trim();
    if (time.isNotEmpty && !_catchTimeInTripRange(time)) {
      showAppSnackBar(
        context,
        message: l10n.t('catch.error.time_range', {
          'start': widget.startTime,
          'end': widget.endTime,
        }),
        isError: true,
      );
      return;
    }
    Navigator.pop(
      context,
      CatchItem(
        id: widget.item?.id ?? const Uuid().v4(),
        tripId: widget.item?.tripId ?? '',
        fishName: name,
        weight: weight,
        length: length,
        time: _timeCtrl.text.trim(),
        imageUrl: _imageUrl ?? widget.item?.imageUrl ?? '',
        imageFile: _imageFile,
      ),
    );
  }

  /// Перевіряє, чи рядок є коректним десятковим числом (дозволяється кому або крапку як роздільник).
  bool _isNumeric(String s) {
    final cleaned = s.trim().replaceAll(',', '.');
    return double.tryParse(cleaned) != null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom > media.viewPadding.bottom
        ? media.viewInsets.bottom
        : media.viewPadding.bottom;
    final bool isEditing = widget.item != null;
    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: EdgeInsets.fromLTRB(22, 12, 22, bottomInset),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Сігий індикатор зверху (drag handle)
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Заголовок + іконка закриття
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEditing ? l10n.t('catch.edit_title') : l10n.t('catch.add_title'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.chevron_right,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              l10n.t('catch.fill_data'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            // Фото риби — зверху, як у інших формах
            _buildLabel(l10n.t('trips.add.catch_photo')),
            GestureDetector(
              onTap: _pickPhoto,
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardBackgroundDark : const Color(0xFFF3F8F6),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? AppColors.cardBorderDark : AppColors.cardBorder,
                    width: 1.2,
                  ),
                ),
                child: (_imageFile != null)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          children: [
                            Image.file(
                              File(_imageFile!.path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 150,
                            ),
                            Positioned.fill(
                              child: Container(
                                color: Colors.black.withValues(alpha: 0.35),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.camera_alt_outlined,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      l10n.t('trips.add.catch_change_photo'),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : (_imageUrl ?? '').isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.network(
                              _imageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 150,
                              errorBuilder: (_, _, _) => _photoPlaceholder(l10n, isDark),
                            ),
                          )
                        : _photoPlaceholder(l10n, isDark),
              ),
            ),
            const SizedBox(height: 12),

            // Поле: Назва риби
            _buildLabel(l10n.t('trips.add.catch_name')),
            TripInputField(
              controller: _nameCtrl,
              hintText: l10n.t('trips.add.catch_name_hint'),
              maxLength: 50,
            ),
            const SizedBox(height: 16),

            // Поле: Вага (кг)
            _buildLabel(l10n.t('trips.add.catch_weight')),
            TripInputField(
              controller: _weightCtrl,
              hintText: l10n.t('trips.add.catch_weight_hint'),
              maxLength: 10,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              additionalInputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
              ],
            ),
            const SizedBox(height: 16),

            // Поле: Довжина (см)
            _buildLabel(l10n.t('trips.add.catch_length')),
            TripInputField(
              controller: _lengthCtrl,
              hintText: l10n.t('trips.add.catch_length_hint'),
              maxLength: 10,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              additionalInputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
              ],
            ),
            const SizedBox(height: 16),

            // Поле: Час лову
            _buildLabel(l10n.t('trips.add.catch_time')),
            TripInputField(
              controller: _timeCtrl,
              hintText: l10n.t('trips.add.catch_time_hint'),
              maxLength: 8,
              readOnly: true,
              onTap: _pickTime,
            ),
            const SizedBox(height: 22),

            // Кнопки дій
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: Icon(isEditing ? Icons.save : Icons.add, size: 18),
                label: Text(
                  isEditing ? l10n.t('trips.add.catch_save_editing') : l10n.t('trips.add.catch_save'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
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
                    color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _photoPlaceholder(AppLocalizations l10n, bool isDark) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_a_photo,
              color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.t('trips.add.catch_add_photo'),
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}
