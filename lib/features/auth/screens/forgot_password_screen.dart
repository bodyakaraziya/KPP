import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/auth_background.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validators.dart';
import '../repositories/auth_repository.dart';
import '../../profile/providers/settings_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final AuthRepository? authRepository;

  const ForgotPasswordScreen({super.key, this.authRepository});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  late final AuthRepository _authRepository;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authRepository = widget.authRepository ?? AuthRepository();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authRepository.sendPasswordResetEmail(
        _emailController.text.trim(),
      );

      if (!mounted) return;

      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).t('auth.password_reset_sent'),
        isError: false,
      );
    } catch (e) {
      if (!mounted) return;

      showAppSnackBar(
        context,
        title: AppLocalizations.of(context).t('auth.error.password_reset_failed'),
        message: authErrorMessage(context, e),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context);
    return AuthBackground(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: _isLoading ? null : () => Navigator.pop(context),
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
            const SizedBox(height: 12),

            Text(
              l10n.t('auth.forgot_password.title'),
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.t('auth.forgot_password.subtitle'),
              style: TextStyle(
                fontSize: 14,
                color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 24),

            AppTextField(
              label: l10n.t('auth.forgot_password.email_label'),
              hintText: 'you@example.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
              textCapitalization: TextCapitalization.none,
              maxLength: 254,
              validator: (val) => emailValidator(context)(val),
            ),
            const SizedBox(height: 24),

            _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    ),
                  )
                : AppButton(
                    text: l10n.t('auth.forgot_password.send'),
                    onPressed: _handleResetPassword,
                  ),
          ],
        ),
      ),
    );
  }
}
