import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/trips/providers/trips_provider.dart';
import '../models/water_body.dart';
import '../repositories/storage_repository.dart';
import '../theme/app_theme.dart';
import 'app_filter_dropdown.dart';
import '../utils/app_snackbar.dart';
import '../../features/profile/providers/settings_provider.dart';
import '../../features/trips/widgets/photo_picker_dialog.dart';
import '../l10n/app_localizations.dart';

class WaterBodyCard extends StatelessWidget {
  final String imageUrl;
  final String type;
  final String name;
  final String location;
  final String notes;
  final String tripsCount;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  static final Map<String, String> typeKeyMap = {
    'Море': 'more',
    'Озеро': 'lake',
    'Річка': 'river',
    'Річкова затока': 'river_bay',
    'Водосховище': 'reservoir',
    'Ставок': 'pond',
  };

  static String localizedType(String type, AppLocalizations l10n) {
    final key = typeKeyMap[type];
    return key != null ? l10n.t('water_bodies.type.$key') : type;
  }

  const WaterBodyCard({
    super.key,
    required this.imageUrl,
    required this.type,
    required this.name,
    required this.location,
    required this.notes,
    required this.tripsCount,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            // Квадратне фото водойми зліва
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                width: 84,
                height: 84,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 84,
                  height: 84,
                  color: settings.isDarkTheme ? const Color(0xFF4A5555) : Colors.grey[300],
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.image,
                    size: 28,
                    color: settings.isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Інформація посередині
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        WaterBodyCard.localizedType(type, l10n).toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tripsCount,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    ),
                  ),
                  if (location.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Кнопки Редагувати (олівець) та Видалити (кошик) справа
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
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
      ),
    );
  }
}

/// Нижнє модальне вікно (Bottom Sheet) для додавання або редагування водойми
Future<void> showWaterBodyFormSheet(
  BuildContext context, {
  bool isEditing = false,
  String? id,
  int initialTripsCount = 0,
  ValueChanged<WaterBody>? onSave,
  String? initialName,
  String? initialType,
  String? initialLocation,
  String? initialNotes,
  String? initialImageUrl,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) {
      return _WaterBodyFormSheetContent(
        isEditing: isEditing,
        id: id,
        initialTripsCount: initialTripsCount,
        onSave: onSave,
        initialName: initialName,
        initialType: initialType,
        initialLocation: initialLocation,
        initialNotes: initialNotes,
        initialImageUrl: initialImageUrl,
      );
    },
  );
}

class _WaterBodyFormSheetContent extends StatefulWidget {
  final bool isEditing;
  final String? id;
  final int initialTripsCount;
  final ValueChanged<WaterBody>? onSave;
  final String? initialName;
  final String? initialType;
  final String? initialLocation;
  final String? initialNotes;
  final String? initialImageUrl;

  const _WaterBodyFormSheetContent({
    required this.isEditing,
    this.id,
    this.initialTripsCount = 0,
    this.onSave,
    this.initialName,
    this.initialType,
    this.initialLocation,
    this.initialNotes,
    this.initialImageUrl,
  });

  @override
  State<_WaterBodyFormSheetContent> createState() =>
      _WaterBodyFormSheetContentState();
}

class _WaterBodyFormSheetContentState
    extends State<_WaterBodyFormSheetContent> {
  late String _selectedType;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _notesCtrl;
  String? _customImageUrl; // існуюче посилання (з initialImageUrl)
  XFile? _customImageFile; // ново вибране локальне фото (ще не завантажене у хмару)
  bool _photoReset = false; // фото скинуто користувачем — не показувати дефолтне
  String? _photoUrlToDelete; // URL фото, яке треба видалити зі сховища при збереженні


  final List<String> _waterTypes = const [
    'Море',
    'Озеро',
    'Річка',
    'Річкова затока',
    'Водосховище',
    'Ставок',
  ];

  static final Map<String, String> _typeKeyMap = {
    'Море': 'more',
    'Озеро': 'lake',
    'Річка': 'river',
    'Річкова затока': 'river_bay',
    'Водосховище': 'reservoir',
    'Ставок': 'pond',
  };

  @override
  void initState() {
    super.initState();
    _selectedType =
        (widget.initialType != null && _waterTypes.contains(widget.initialType))
        ? widget.initialType!
        : 'Озеро';
    _nameCtrl = TextEditingController(text: widget.initialName ?? '');
    _locationCtrl = TextEditingController(text: widget.initialLocation ?? '');
    _notesCtrl = TextEditingController(text: widget.initialNotes ?? '');
    _customImageUrl = widget.initialImageUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await showDialog<XFile?>(
      context: context,
      builder: (_) => PhotoPickerDialog(
        onReset: () {
          setState(() {
            _photoUrlToDelete = _customImageUrl;
            _customImageUrl = null;
            _customImageFile = null;
            _photoReset = true;
          });
        },
      ),
    );
    if (mounted && file != null) {
      setState(() => _customImageFile = file);
    }
  }

  /// Плейсхолдер, коли фото водойми немає (після скидання або ще не додано).
  Widget _waterBodyPhotoPlaceholder(SettingsProvider settings) => Container(
        width: double.infinity,
        height: 110,
        color: settings.isDarkTheme ? const Color(0xFF1B2A28) : const Color(0xFFF3F8F6),
        alignment: Alignment.center,
        child: Icon(
          Icons.add_a_photo,
          color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.primaryTeal,
          size: 32,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom > media.viewPadding.bottom
        ? media.viewInsets.bottom
        : media.viewPadding.bottom;
    final String photoUrl =
        _photoReset
            ? ''
            : (_customImageUrl != null && _customImageUrl!.isNotEmpty)
                ? _customImageUrl!
                : (widget.initialImageUrl != null && widget.initialImageUrl!.isNotEmpty)
                    ? widget.initialImageUrl!
                    : (widget.isEditing
                        ? ''
                        : 'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=900&q=80');
    final bool hasPhoto = _customImageFile != null || photoUrl.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: EdgeInsets.fromLTRB(22, 12, 22, bottomInset),
      decoration: BoxDecoration(
        color: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Сірий індикатор зверху (drag handle)
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Заголовок + іконка стрілочки справа
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.isEditing
                      ? l10n.t('water_bodies.add_editing')
                      : l10n.t('water_bodies.add'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              widget.isEditing
                  ? l10n.t('water_bodies.add_editing_sub')
                  : l10n.t('water_bodies.add_sub'),
              style: TextStyle(
                fontSize: 13,
                color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),

            // Банер фотографії з кнопкою зміни фото
            SizedBox(
              height: 110,
              width: double.infinity,
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    // Фото водойми або плейсхолдер
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: _customImageFile != null
                          ? Image.file(
                              File(_customImageFile!.path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 110,
                            )
                          : hasPhoto
                              ? Image.network(
                                  photoUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 110,
                                  errorBuilder: (context, error, stackTrace) => _waterBodyPhotoPlaceholder(settings),
                                )
                              : _waterBodyPhotoPlaceholder(settings),
                    ),
                    // Накладка з кнопкою зміни фото (тільки як є фото)
                    if (hasPhoto)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.black.withValues(alpha: 0.45),
                        ),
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
                              l10n.t('water_bodies.change_photo'),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Поле: Назва
            _buildLabel(l10n.t('water_bodies.name'), settings),
            _buildTextField(
              controller: _nameCtrl,
              hintText: l10n.t('water_bodies.name_hint'),
              settings: settings,
            ),
            const SizedBox(height: 14),

            // Поле: Тип (випадаючий список в стилі решти форми)
            _buildLabel(l10n.t('water_bodies.type'), settings),
            AppFilterDropdown<String>(
              hint: l10n.t('water_bodies.type_hint'),
              items: _waterTypes
                  .map((t) => AppFilterItem(
                      value: t,
                      label: l10n.t('water_bodies.type.${_typeKeyMap[t] ?? t}')))
                  .toList(),
              value: _selectedType,
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),
            const SizedBox(height: 14),

            // Поле: Локація
            _buildLabel(l10n.t('water_bodies.location'), settings),
            _buildTextField(
              controller: _locationCtrl,
              hintText: l10n.t('water_bodies.location_hint'),
              prefixIcon: Icons.map_outlined,
              settings: settings,
            ),
            const SizedBox(height: 14),

            // Поле: Нотатки
            _buildLabel(l10n.t('water_bodies.notes'), settings),
            _buildTextField(
              controller: _notesCtrl,
              hintText: l10n.t('water_bodies.notes_hint'),
              maxLines: 2,
              maxLength: 500,
              settings: settings,
            ),
            const SizedBox(height: 22),

            // Основна кнопка ("+ Додати водойму" або "✓ Зберегти зміни")
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final name = _nameCtrl.text.trim();
                  if (name.isEmpty) {
                    showAppSnackBar(
                      context,
                      message: l10n.t('water_bodies.error.name_required'),
                      isError: true,
                    );
                    return;
                  }
                  // Збираємо всі значення, що потребують context, до будь-яких await.
                  final uid = context.read<AuthProvider>().user?.uid ?? '';
                  final storage = context.read<StorageRepository>();

                  String? uploadedUrl;
                  if (_customImageFile != null) {
                    final path =
                        '$uid/water_body_photos/${DateTime.now().millisecondsSinceEpoch}.jpg';
                    try {
                      uploadedUrl = await storage.uploadFile(
                        _customImageFile!,
                        path,
                      );
                    } catch (e) {
                      if (!mounted) return;
                                      showAppSnackBar(
                        context, // ignore: use_build_context_synchronously
                        message: l10n.t('water_bodies.error.photo_upload',
                            {'{error}': e.toString()}),
                        isError: true,
                      );
                      return;
                    }
                  }

                  // Якщо завантажено нове фото і було старе — видаляємо старе зі сховища.
                  if (uploadedUrl != null &&
                      _customImageUrl != null &&
                      _customImageUrl!.isNotEmpty) {
                    final oldPath =
                        TripsProvider.storagePathFromUrl(_customImageUrl!);
                    if (oldPath != null) {
                      try {
                        await storage.deleteFile(oldPath);
                      } catch (_) {
                        // Фото вже видалене або недоступне — продовжуємо.
                      }
                    }
                  }

                  // Якщо фото скинуто і було старе — видаляємо старе зі сховища.
                  if (_photoUrlToDelete != null) {
                    final oldPath =
                        TripsProvider.storagePathFromUrl(_photoUrlToDelete!);
                    if (oldPath != null) {
                      try {
                        await storage.deleteFile(oldPath);
                      } catch (_) {
                        // Фото вже видалене або недоступне — продовжуємо.
                      }
                    }
                  }

                  final body = WaterBody(
                    id: widget.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                    userId: uid,
                    name: name,
                    type: _selectedType,
                    location: _locationCtrl.text.trim(),
                    notes: _notesCtrl.text.trim(),
                    imageUrl: uploadedUrl ?? _customImageUrl ?? photoUrl,
                    tripsCount: widget.initialTripsCount,
                  );
                  widget.onSave?.call(body);
                  if (!mounted) return;
                  showAppSnackBar(
                    context, // ignore: use_build_context_synchronously
                    message: widget.isEditing
                        ? l10n.t('water_bodies.saved_updated')
                        : l10n.t('water_bodies.saved_added'),
                    isError: false,
                  );
                  if (!mounted) return;
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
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
                      ? l10n.t('water_bodies.save_editing')
                      : l10n.t('water_bodies.save'),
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
                    color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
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
          color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildTextField({
    String? initialValue,
    TextEditingController? controller,
    required String hintText,
    IconData? prefixIcon,
    int maxLines = 1,
    int maxLength = 100,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
    required SettingsProvider settings,
  }) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary, size: 20)
            : null,
        filled: true,
        fillColor: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

/// Діалогове вікно підтвердження видалення водойми (відповідно до макета Figma)
Future<void> showDeleteWaterBodyDialog(
  BuildContext context, {
  VoidCallback? onDelete,
}) {
  return showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) {
      final l10n = AppLocalizations.of(context);
      final settings = ctx.watch<SettingsProvider>();
      return Dialog(
        backgroundColor: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
        surfaceTintColor: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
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
                l10n.t('water_bodies.delete.title'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.t('water_bodies.delete.message'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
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
                        color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onDelete?.call();
                      showAppSnackBar(
                        context,
                        message: l10n.t('water_bodies.delete.deleted'),
                        isError: false,
                      );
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
