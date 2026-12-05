import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/validators.dart';
import '../../profile/providers/settings_provider.dart';

/// Форматер цифр мобільного номера України (без префікса +380).
///
/// Префікс `+380 ` відображається окремою нередагованою стрічкою, тому
/// користувач ніколи не може поставити курсор на саме `+380` — лише на
/// цифри. Цифри групуються за шаблоном 2-3-2-2 і обмежуються дев'ятю.
class PhoneDigitsFormatter extends TextInputFormatter {
  static const _maxDigits = 9;
  static const _groups = [2, 3, 2, 2];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final local = digits.length > _maxDigits
        ? digits.substring(0, _maxDigits)
        : digits;

    final groups = <String>[];
    int i = 0;
    for (final len in _groups) {
      if (i >= local.length) break;
      final end = local.length < i + len ? local.length : i + len;
      groups.add(local.substring(i, end));
      i = end;
    }
    if (i < local.length) {
      groups.add(local.substring(i));
    }

    final formatted = groups.join(' ');

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Відформатований вигляд мобільного номера для читання:
/// `+380 551234567` → `+380 (55) 123-45-67`.
///
/// Пара `+380` відображається окрамі, а дев'ять цифр номера групуються
/// за українським зразком: (код оператора) три дві дві. Якщо номер
/// порожній або не виглядає як дев'ять цифр — повертається вхідний рядок
/// (або «Не вказано» для порожнього).
String formatPhoneForDisplay(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  final local = digits.startsWith('380') && digits.length == 12
      ? digits.substring(3)
      : digits;
  if (local.length != 9) {
    return phone.trim().isEmpty ? 'Не вказано' : phone;
  }
  return '+380 (${local.substring(0, 2)}) '
      '${local.substring(2, 5)}-${local.substring(5, 7)}-${local.substring(7, 9)}';
}

class PersonalDataCard extends StatelessWidget {
  final String name;
  final String email;
  final String phone;
  final bool isExpanded;
  final bool isEditing;
  final VoidCallback onExpandToggle;
  final VoidCallback onEditTap;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final TextEditingController firstNameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;

  const PersonalDataCard({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.isExpanded,
    required this.isEditing,
    required this.onExpandToggle,
    required this.onEditTap,
    required this.onSave,
    required this.onCancel,
    required this.firstNameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
  });

  Widget _buildInfoRow(IconData icon, String value, SettingsProvider settings) {
    return Row(
      children: [
        Icon(icon, size: 18, color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 15,
              color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String text, SettingsProvider settings) {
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

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData prefixIcon,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    FormFieldValidator<String>? validator,
    List<TextInputFormatter>? formatters,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
    required SettingsProvider settings,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      inputFormatters: formatters,
      autovalidateMode: AutovalidateMode.onUserInteraction,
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
        prefixIcon: Icon(
          prefixIcon,
          color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
          size: 20,
        ),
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        errorStyle: const TextStyle(fontSize: 12, color: Colors.red),
        errorMaxLines: 1,
      ),
    );
  }

  Widget _buildPhoneField({
    required TextEditingController controller,
    required FormFieldValidator<String>? validator,
    required SettingsProvider settings,
    required AppLocalizations l10n,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(l10n.t('profile.phone'), settings),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          validator: validator,
          inputFormatters: [PhoneDigitsFormatter()],
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.phone_outlined,
              color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
              size: 20,
            ),
            prefixText: '+380 ',
            prefixStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
            ),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            errorStyle: const TextStyle(fontSize: 12, color: Colors.red),
            errorMaxLines: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyView(BuildContext context, SettingsProvider settings) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _buildInfoRow(Icons.person_outline, name, settings),
        Divider(
          color: settings.isDarkTheme ? AppColors.cardBorderDark : Color(0xFFEEF3F1),
          height: 24,
        ),
        _buildInfoRow(Icons.mail_outline, email, settings),
        Divider(
          color: settings.isDarkTheme ? AppColors.cardBorderDark : Color(0xFFEEF3F1),
          height: 24,
        ),
        _buildInfoRow(
          Icons.phone_outlined,
          phone.isEmpty ? l10n.t('profile.not_specified') : formatPhoneForDisplay(phone),
          settings,
        ),
        Divider(
          color: settings.isDarkTheme ? AppColors.cardBorderDark : Color(0xFFEEF3F1),
          height: 24,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: TextButton.icon(
            onPressed: onEditTap,
            style: TextButton.styleFrom(
              backgroundColor: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
              foregroundColor: AppColors.primaryTeal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: Icon(
              Icons.edit_outlined,
              size: 18,
              color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
            ),
            label: Text(
              l10n.t('profile.edit_profile'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm(BuildContext context, SettingsProvider settings) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(l10n.t('profile.name'), settings),
        _buildInputField(
          controller: firstNameCtrl,
          prefixIcon: Icons.person_outline,
          hintText: l10n.t('personal_data.name_hint'),
          formatters: [LengthLimitingTextInputFormatter(20)],
          settings: settings,
        ),
        const SizedBox(height: 14),
        _buildFieldLabel(l10n.t('profile.email'), settings),
        _buildInputField(
          controller: emailCtrl,
          prefixIcon: Icons.mail_outline,
          hintText: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          textCapitalization: TextCapitalization.none,
          formatters: [LengthLimitingTextInputFormatter(254)],
          settings: settings,
        ),
        const SizedBox(height: 14),
        _buildPhoneField(
          controller: phoneCtrl,
          validator: phoneValidator(context),
          settings: settings,
          l10n: AppLocalizations.of(context),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(
                    l10n.t('save'),
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: onCancel,
                style: TextButton.styleFrom(
                  backgroundColor: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                  foregroundColor: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  l10n.t('cancel'),
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onExpandToggle,
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.lightTealBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.person_outline,
                        color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('profile.personal_data'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isEditing
                                ? l10n.t('profile.editing_active')
                                : '$name · $email',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(
              color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
              height: 1,
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: isEditing ? _buildEditForm(context, settings) : _buildReadOnlyView(context, settings),
            ),
          ],
        ],
      ),
    );
  }
}
