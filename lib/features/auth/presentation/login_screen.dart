import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/typography.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/k_button.dart';
import '../application/auth_providers.dart';
import 'widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.redirect});

  /// Куда вернуться после входа (например `/checkout`).
  final String? redirect;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).login(_email.text.trim(), _password.text);
      if (!mounted) return;
      final r = widget.redirect;
      if (r != null && r.isNotEmpty) {
        context.pushReplacement(r);
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go('/account');
      }
    } on ApiException catch (e) {
      setState(() {
        _error = e.code == 'email_not_confirmed'
            ? 'Аккаунт не подтверждён. Перейдите по ссылке из письма.'
            : e.isOffline
                ? e.userMessage
                : 'Неверный email или пароль.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Вход',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Нет аккаунта? ', style: KText.muted),
          TextButton(
              onPressed: () => context.pushReplacement('/register'),
              child: const Text('Зарегистрироваться')),
        ],
      ),
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ErrorBox(_error!),
                const FieldLabel('Email'),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email, AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(hintText: 'you@example.com'),
                  validator: (v) => (v ?? '').contains('@') ? null : 'Введите корректный email',
                ),
                const SizedBox(height: 14),
                const FieldLabel('Пароль'),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _obscure ? 'Показать пароль' : 'Скрыть пароль',
                    ),
                  ),
                  validator: (v) => (v ?? '').isEmpty ? 'Введите пароль' : null,
                ),
                const SizedBox(height: 18),
                KButton(
                    label: _busy ? 'Входим…' : 'Войти',
                    loading: _busy,
                    expanded: true,
                    onPressed: _submit),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
