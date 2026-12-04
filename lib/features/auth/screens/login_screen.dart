import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/auth_background.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validators.dart';
import '../../auth/providers/auth_provider.dart';
import '../../main/screens/main_screen.dart';
import '../../profile/providers/settings_provider.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final auth = context.read<AuthProvider>();
    await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (auth.error != null) {
      showAppSnackBar(
        context,
        title: AppLocalizations.of(context).t('auth.error.auth_failed'),
        message: authErrorMessage(context, auth.error!),
        isError: true,
      );
      auth.clearError();
      return;
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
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
            Text(
              l10n.t('auth.login.welcome'),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.t('auth.login.subtitle'),
              style: TextStyle(
                fontSize: 14,
                color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            AppTextField(
              label: l10n.t('auth.login.email'),
              hintText: 'you@example.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
              textCapitalization: TextCapitalization.none,
              maxLength: 254,
              validator: (val) => emailValidator(context)(val),
            ),
            const SizedBox(height: 14),

            AppTextField(
              label: l10n.t('auth.login.password'),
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

            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: isLoading
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.t('auth.login.forgot_password'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                    ),
                  )
                : AppButton(text: l10n.t('auth.login.button'), onPressed: _handleLogin),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.t('auth.login.no_account'),
                  style: TextStyle(
                    fontSize: 13,
                    color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: isLoading
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                  child: Text(
                    l10n.t('auth.login.signup'),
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
