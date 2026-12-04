import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/auth_background.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validators.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/providers/settings_provider.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final auth = context.read<AuthProvider>();
    await auth.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      displayName: _nameController.text.trim(),
    );

    if (!mounted) return;

    if (auth.error != null) {
      showAppSnackBar(
        context,
        title: AppLocalizations.of(context).t('auth.error.registration_failed'),
        message: authErrorMessage(context, auth.error!),
        isError: true,
      );
      auth.clearError();
      return;
    }

    await auth.sendEmailVerification();

    if (!mounted) return;

    if (auth.error != null) {
      showAppSnackBar(
        context,
        title: AppLocalizations.of(context).t('auth.error.registration_failed'),
        message: authErrorMessage(context, auth.error!),
        isError: true,
      );
      auth.clearError();
      return;
    }

    final l10n = AppLocalizations.of(context);
    showAppSnackBar(
      context,
      message:
          l10n.t('auth.email_verification_sent', {'email': _emailController.text.trim()}),
      isError: false,
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    final isLoading = auth.isLoading;

    return AuthBackground(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: isLoading ? null : () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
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

            Text(
              l10n.t('auth.register.title'),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              l10n.t('auth.register.subtitle'),
              style: TextStyle(
                fontSize: 14,
                color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: l10n.t('auth.register.name'),
              hintText: l10n.t('auth.register.name_hint'),
              prefixIcon: Icons.person_outline,
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [
                LengthLimitingTextInputFormatter(20),
              ],
              validator: (val) => requiredValidator(context, fieldName: l10n.t('auth.register.name'))(val),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: l10n.t('auth.register.email'),
              hintText: 'you@example.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
              textCapitalization: TextCapitalization.none,
              maxLength: 254,
              validator: (val) => emailValidator(context)(val),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: l10n.t('auth.register.password'),
              hintText: l10n.t('auth.login.password_hint'),
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              suffixIcon: Icons.visibility_off,
              controller: _passwordController,
              textCapitalization: TextCapitalization.none,
              maxLength: 128,
              validator: (val) => passwordValidator(context, minLength: 8)(val),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: l10n.t('auth.register.confirm_password'),
              hintText: l10n.t('auth.register.confirm_password_hint'),
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              suffixIcon: Icons.visibility_off,
              controller: _confirmPasswordController,
              textCapitalization: TextCapitalization.none,
              maxLength: 128,
              validator: (val) => confirmPasswordValidator(context, () => _passwordController.text)(val),
            ),
            const SizedBox(height: 22),

            isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    ),
                  )
                : AppButton(
                    text: l10n.t('auth.register.button'),
                    onPressed: _handleRegister,
                  ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.t('auth.register.has_account'),
                  style: TextStyle(
                    fontSize: 13,
                    color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: isLoading ? null : () => Navigator.pop(context),
                  child: Text(
                    l10n.t('auth.register.login'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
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
