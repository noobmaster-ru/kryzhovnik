import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/k_button.dart';
import '../application/auth_providers.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_scaffold.dart';

/// Регистрация: ФИО, email, пароль ×2, согласие ПДн → письмо → поллинг подтверждения → автологин.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _fio = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  bool _consent = false;
  bool _busy = false;
  bool _sent = false;
  String? _error;
  Timer? _poll;

  @override
  void dispose() {
    _poll?.cancel();
    _fio.dispose();
    _email.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (!_consent) {
      setState(() => _error = 'Необходимо согласие на обработку персональных данных.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).register(
            fio: _fio.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );
      setState(() => _sent = true);
      _startPolling();
    } on ApiException catch (e) {
      setState(() {
        _error = switch (e.code) {
          'email_exists' => 'Пользователь с таким email уже зарегистрирован.',
          'bad_email' => 'Введите корректный email.',
          'weak_password' => 'Слишком простой пароль — минимум 8 символов, буквы и цифры.',
          'email_failed' => 'Не удалось отправить письмо. Попробуйте позже.',
          _ => e.isOffline ? e.userMessage : 'Не удалось зарегистрироваться.',
        };
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 3), (t) async {
      try {
        final ok = await ref.read(authRepositoryProvider).registrationConfirmed(_email.text.trim());
        if (!ok || !mounted) return;
        t.cancel();
        try {
          await ref.read(authProvider.notifier).login(_email.text.trim(), _password.text);
        } catch (_) {}
        if (!mounted) return;
        context.go('/account');
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return AuthScaffold(
        title: 'Подтвердите email',
        children: [
          Text(
            'Мы отправили письмо на ${_email.text.trim()}. Перейдите по ссылке из письма — и вы автоматически войдёте в аккаунт.',
            style: KText.bodyText,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          const Center(
              child: SizedBox(
                  width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
          const SizedBox(height: 8),
          Text('Ждём подтверждения…', style: KText.small, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          KButton(
              label: 'Войти позже',
              kind: KButtonKind.ghost,
              expanded: true,
              onPressed: () => context.pushReplacement('/login')),
        ],
      );
    }
    return AuthScaffold(
      title: 'Регистрация',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Уже есть аккаунт? ', style: KText.muted),
          TextButton(
              onPressed: () => context.pushReplacement('/login'), child: const Text('Войти')),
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
                const FieldLabel('ФИО'),
                TextFormField(
                  controller: _fio,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v ?? '').trim().length < 2 ? 'Введите имя' : null,
                ),
                const SizedBox(height: 14),
                const FieldLabel('Email'),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v ?? '').contains('@') ? null : 'Введите корректный email',
                ),
                const SizedBox(height: 14),
                const FieldLabel('Пароль'),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v ?? '').length < 8 ? 'Минимум 8 символов' : null,
                ),
                const SizedBox(height: 14),
                const FieldLabel('Повторите пароль'),
                TextFormField(
                  controller: _password2,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => v != _password.text ? 'Пароли не совпадают.' : null,
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  value: _consent,
                  onChanged: (v) => setState(() => _consent = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: KColors.forest,
                  title: Text.rich(
                    const TextSpan(
                      text: 'Я согласен на ',
                      children: [
                        TextSpan(
                          text: 'обработку персональных данных',
                          style: TextStyle(
                              color: KColors.forest, decoration: TextDecoration.underline),
                        ),
                      ],
                    ),
                    style: KText.inter(13),
                  ),
                ),
                const SizedBox(height: 10),
                KButton(
                    label: 'Создать аккаунт', loading: _busy, expanded: true, onPressed: _submit),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
