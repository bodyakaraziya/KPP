import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../features/profile/providers/settings_provider.dart';

/// Модальне вікно "Вибрати фото".
/// Дозволяє зняти фото камерою або обрати з галереї, повертаючи вибраний
/// локальний файл (XFile). Завантаження у Supabase Storage відбувається пізніше
/// — лише при збереженні виїзду або водойми.
class PhotoPickerDialog extends StatefulWidget {
  /// Викликається коли користувач натискає «Скинути фото» — очікується, що
  /// викликаючий код очистить поточне фото (поділюся станом) та покаже сірий плейсхолдер.
  final VoidCallback? onReset;

  const PhotoPickerDialog({super.key, this.onReset});

  @override
  State<PhotoPickerDialog> createState() => _PhotoPickerDialogState();
}

class _PhotoPickerDialogState extends State<PhotoPickerDialog> {
  Future<XFile?> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      return await picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1024,
      );
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: '${AppLocalizations.of(context).t('photo_picker.error_select')}: $e',
          isError: true,
        );
      }
      return null;
    }
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required ImageSource source,
    required bool isDark,
  }) {
    return Expanded(
      child: TextButton.icon(
        onPressed: () async {
          final file = await _pickImage(source);
          if (mounted && file != null) {
            Navigator.pop(context, file);
          }
        },
        style: TextButton.styleFrom(
          backgroundColor: isDark ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
          foregroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    return Dialog(
      backgroundColor: isDark ? AppColors.cardBackgroundDark : Colors.white,
      surfaceTintColor: isDark ? AppColors.cardBackgroundDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.t('photo_picker.title'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.t('photo_picker.subtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _buildActionButton(
                  icon: Icons.camera_alt_outlined,
                  label: l10n.t('photo_picker.camera'),
                  source: ImageSource.camera,
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                _buildActionButton(
                  icon: Icons.image_outlined,
                  label: l10n.t('photo_picker.gallery'),
                  source: ImageSource.gallery,
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: widget.onReset == null
                        ? null
                        : () {
                            widget.onReset?.call();
                            Navigator.pop(context);
                          },
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFB3261E),
                      size: 18,
                    ),
                    label: Text(
                      l10n.t('photo_picker.reset'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB3261E),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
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
          ],
        ),
      ),
    );
  }
}
