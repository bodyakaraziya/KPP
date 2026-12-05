import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/repositories/storage_repository.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../features/profile/providers/settings_provider.dart';

class PhotoPickerDialog extends StatefulWidget {
  final ValueChanged<String?> onSelect;
  final StorageRepository storage;
  final String userId;

  const PhotoPickerDialog({
    super.key,
    required this.onSelect,
    required this.storage,
    required this.userId,
  });

  @override
  State<PhotoPickerDialog> createState() => _PhotoPickerDialogState();
}

class _PhotoPickerDialogState extends State<PhotoPickerDialog> {
  final _urlController = TextEditingController();
  String? _urlError;
  XFile? _pickedImage;
  bool _isUploading = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  bool get _hasSelection => _pickedImage != null || _urlController.text.trim().isNotEmpty;

  Future<void> _pickFromSource(ImageSource source) async {
    if (_isUploading) return;
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
      );
      if (picked == null) return;
      if (!mounted) return;
      setState(() {
        _pickedImage = picked;
        _urlController.clear();
        _urlError = null;
      });
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        title: AppLocalizations.of(context).t('photo_picker.error_select'),
        message: AppLocalizations.of(context).t('photo_picker.error_select'),
        isError: true,
      );
    }
  }

  Future<void> _setAvatar() async {
    if (!_hasSelection || _isUploading) return;

    String? url;

    final picked = _pickedImage;
    if (picked != null) {
      setState(() => _isUploading = true);
      try {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        url = await widget.storage.uploadFile(
          picked,
          '${widget.userId}/avatar_$timestamp.jpg',
        );
      } catch (e) {
        if (!mounted) return;
        showAppSnackBar(
          context,
          title: AppLocalizations.of(context).t('photo_picker.error_upload'),
          message: AppLocalizations.of(context).t('photo_picker.error_upload'),
          isError: true,
        );
        setState(() => _isUploading = false);
        return;
      }
    } else {
      final raw = _urlController.text.trim();
      if (raw.isEmpty) return;
      url = raw.contains('://') ? raw : 'https://$raw';
      final uri = Uri.tryParse(url);
      if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
        setState(() => _urlError = AppLocalizations.of(context).t('photo_picker.error_url'));
        return;
      }
    }

    if (!mounted) return;
    widget.onSelect(url);
    Navigator.pop(context);
  }

  Widget _buildPreview({required bool isDark}) {
    final picked = _pickedImage;
    if (picked != null) {
      return _imagePreview(
        Image.file(File(picked.path), width: 120, height: 120, fit: BoxFit.cover),
        isDark: isDark,
      );
    }
    final text = _urlController.text.trim();
    if (text.isNotEmpty) {
      var value = text;
      if (!value.contains('://')) value = 'https://$value';
      final uri = Uri.tryParse(value);
      if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
        return _imagePreview(
          Image.network(value, width: 120, height: 120, fit: BoxFit.cover),
          isDark: isDark,
        );
      }
    }
    return const SizedBox.shrink();
  }

  Widget _imagePreview(Image image, {required bool isDark}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          AppLocalizations.of(context).t('preview'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        ClipOval(
          child: image,
        ),
      ],
    );
  }

  Widget _buildSourceButton({
    required IconData icon,
    required String label,
    required ImageSource source,
    required bool isDark,
  }) {
    return Expanded(
      child: TextButton.icon(
        onPressed: _isUploading ? null : () => _pickFromSource(source),
        style: TextButton.styleFrom(
          backgroundColor: isDark ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
          foregroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: _isUploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.t('photo_picker.title'),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.t('photo_picker.subtitle'),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _buildSourceButton(
                    icon: Icons.camera_alt_outlined,
                    label: l10n.t('photo_picker.camera'),
                    source: ImageSource.camera,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _buildSourceButton(
                    icon: Icons.image_outlined,
                    label: l10n.t('photo_picker.gallery'),
                    source: ImageSource.gallery,
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  inputFormatters: [LengthLimitingTextInputFormatter(2048)],
                  decoration: InputDecoration(
                    labelText: l10n.t('photo_picker.url_label'),
                    labelStyle: const TextStyle(fontSize: 12),
                    hintText: l10n.t('photo_picker.avatar_hint'),
                    prefixIcon: Icon(
                      Icons.link,
                      size: 20,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                    errorText: _urlError,
                    filled: true,
                    fillColor: isDark ? AppColors.cardBackgroundDark : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onChanged: (_) {
                    setState(() {
                      _urlError = null;
                      _pickedImage = null;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              _buildPreview(isDark: isDark),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _hasSelection && !_isUploading ? _setAvatar : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(l10n.t('photo_picker.set_avatar')),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: _isUploading
                          ? null
                          : () {
                              widget.onSelect(null);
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
                        size: 18),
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
                      onPressed: _isUploading ? null : () => Navigator.pop(context),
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
                          fontWeight: FontWeight.w600,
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
      ),
    );
  }
}

Future<void> showPhotoPickerDialog({
  required BuildContext context,
  required ValueChanged<String?> onSelect,
  required StorageRepository storage,
  required String userId,
}) {
  return showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) => PhotoPickerDialog(
      onSelect: onSelect,
      storage: storage,
      userId: userId,
    ),
  );
}
