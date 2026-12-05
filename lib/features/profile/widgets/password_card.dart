import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/relative_time.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../profile/providers/settings_provider.dart';

/// Картка "Пароль": розгортається у форму зміни пароля з оком-перемикачем.
class PasswordCard extends StatelessWidget {
  final bool isOpen;
  final bool hasPassword;
  final DateTime? lastUpdated;
  final VoidCallback onToggle;
  final VoidCallback onForgotPassword;
  final VoidCallback onChangePassword;
  final TextEditingController currentPasswordCtrl;
  final TextEditingController newPasswordCtrl;
  final TextEditingController confirmPasswordCtrl;
  final FormFieldValidator<String>? currentPasswordValidator;
  final FormFieldValidator<String>? newPasswordValidator;
  final FormFieldValidator<String>? confirmPasswordValidator;

  const PasswordCard({
    super.key,
    required this.isOpen,
    required this.hasPassword,
    this.lastUpdated,
    required this.onToggle,
    required this.onForgotPassword,
    required this.onChangePassword,
    required this.currentPasswordCtrl,
    required this.newPasswordCtrl,
    required this.confirmPasswordCtrl,
    this.currentPasswordValidator,
    this.newPasswordValidator,
    this.confirmPasswordValidator,
  });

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
          // Заголовок акордеона
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onToggle,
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
                        Icons.lock_outline_rounded,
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
                            l10n.t('profile.password'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                            ),
                          ),
                          if (lastUpdated != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              l10n.t('profile.password_updated',
                                  {'time': formatRelativeTime(context, lastUpdated!)}),
                              style: TextStyle(
                                fontSize: 13,
                                color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      isOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isOpen) ...[
            Divider(
              color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder,
              height: 1,
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!hasPassword) ...[
                    Text(
                      l10n.t('profile.password_no_password_note'),
                      style: TextStyle(
                        fontSize: 13,
                        color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  AppTextField(
                    label: l10n.t('profile.current_password'),
                    hintText: l10n.t('profile.current_password_hint'),
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    suffixIcon: Icons.visibility_off,
                    controller: currentPasswordCtrl,
                    textCapitalization: TextCapitalization.none,
                    maxLength: 128,
                    validator: currentPasswordValidator,
                  ),
                  const SizedBox(height: 14),

                  AppTextField(
                    label: l10n.t('profile.new_password'),
                    hintText: l10n.t('profile.new_password_hint'),
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    suffixIcon: Icons.visibility_off,
                    controller: newPasswordCtrl,
                    textCapitalization: TextCapitalization.none,
                    maxLength: 128,
                    validator: newPasswordValidator,
                  ),
                  const SizedBox(height: 14),

                  AppTextField(
                    label: l10n.t('profile.confirm_password'),
                    hintText: l10n.t('profile.confirm_password_hint'),
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    suffixIcon: Icons.visibility_off,
                    controller: confirmPasswordCtrl,
                    textCapitalization: TextCapitalization.none,
                    maxLength: 128,
                    validator: confirmPasswordValidator,
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: onChangePassword,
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
                        l10n.t('profile.update_password'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onForgotPassword,
                      child: Text(
                        l10n.t('profile.forgot_password'),
                        style: TextStyle(
                          fontSize: 14,
                          color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
