import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/auth_background.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validators.dart';
import '../../auth/providers/auth_provider.dart';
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
        title: 'Помилка реєстрації',
        message: auth.error!,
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
        title: 'Помилка реєстрації',
        message: auth.error!,
        isError: true,
      );
      auth.clearError();
      return;
    }

    showAppSnackBar(
      context,
      message:
          'Лист для підтвердження пошти надіслано на ${_emailController.text.trim()}. Будь ласка, підтвердьте адресу перед входом.',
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
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chevron_left,
                      color: AppColors.primaryTeal,
                      size: 20,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Назад до входу',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Text(
              'Створіть акаунт',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const Text(
              'Почніть зберігати свої рибальські історії',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: "Ім'я",
              hintText: "Ваше ім'я",
              prefixIcon: Icons.person_outline,
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [
                LengthLimitingTextInputFormatter(20),
                _NameCapitalizationFormatter(),
              ],
              validator: requiredValidator(fieldName: "ім'я"),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: 'Email',
              hintText: 'you@example.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
              textCapitalization: TextCapitalization.none,
              maxLength: 254,
              validator: emailValidator(),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: 'Пароль',
              hintText: 'Щонайменше 8 символів',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              suffixIcon: Icons.visibility_off,
              controller: _passwordController,
              textCapitalization: TextCapitalization.none,
              maxLength: 128,
              validator: passwordValidator(minLength: 8),
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: 'Підтвердження пароля',
              hintText: 'Повторіть пароль',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              suffixIcon: Icons.visibility_off,
              controller: _confirmPasswordController,
              textCapitalization: TextCapitalization.none,
              maxLength: 128,
              validator: confirmPasswordValidator(() => _passwordController.text),
            ),
            const SizedBox(height: 22),

            isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryTeal,
                    ),
                  )
                : AppButton(
                    text: 'Зареєструватися',
                    onPressed: _handleRegister,
                  ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Вже маєте акаунт? ',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: isLoading ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Увійти',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryTeal,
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

/// Форматер для поля імені: автоматично робить першу літеру кожного слова великою.
/// Довжина рядка не змінюється, тому позиція курсора залишається на місці.
class _NameCapitalizationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue previous,
    TextEditingValue current,
  ) {
    if (current.text.isEmpty) {
      return current;
    }

    final capitalized = current.text.split(' ').map((word) {
      if (word.isEmpty) {
        return word;
      }
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');

    if (capitalized == current.text) {
      return current;
    }

    return current.copyWith(text: capitalized);
  }
}
