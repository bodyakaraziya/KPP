import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_localizations.dart';

/// Діалогове вікно підтвердження пароля перед зміною Email.
/// Використовується на екрані Профіль.
class PasswordConfirmationDialog extends StatefulWidget {
  const PasswordConfirmationDialog({super.key});

  @override
  State<PasswordConfirmationDialog> createState() =>
      _PasswordConfirmationDialogState();
}

class _PasswordConfirmationDialogState
    extends State<PasswordConfirmationDialog> {
  late final TextEditingController _passwordCtrl;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _passwordCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _passwordCtrl.text.trim();
    if (password.isNotEmpty) {
      Navigator.pop(context, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.t('password_confirm.title')),
      content: TextField(
        controller: _passwordCtrl,
        textCapitalization: TextCapitalization.none,
        autofocus: true,
        obscureText: _obscurePassword,
        inputFormatters: [LengthLimitingTextInputFormatter(128)],
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.t('password_confirm.label'),
          hintText: l10n.t('password_confirm.hint'),
          suffixIcon: Transform.translate(
            offset: const Offset(0, 7),
            child: IconButton(
              tooltip: _obscurePassword
                  ? l10n.t('password_confirm.tooltip_show')
                  : l10n.t('password_confirm.tooltip_hide'),
              iconSize: 20,
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.t('cancel')),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.t('password_confirm.confirm'))),
      ],
    );
  }
}
