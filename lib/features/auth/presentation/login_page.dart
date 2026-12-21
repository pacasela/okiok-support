import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/oki_button.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_logo.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).signIn(
          email: _email.text.trim(),
          password: _password.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final auth = ref.watch(authControllerProvider);
    final loading = auth.isLoading;
    final error = auth.hasError ? errorMessage(auth.error!) : null;
    final baseUrl = ref.watch(apiBaseUrlProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 84,
                          height: 84,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(child: OkiLogo(fontSize: 30)),
                    const SizedBox(height: 18),
                    Text(
                      'Вход для сотрудников',
                      textAlign: TextAlign.center,
                      style: context.texts.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Поддержка и администрирование OkiOk',
                      textAlign: TextAlign.center,
                      style: context.texts.bodySmall?.copyWith(color: c.muted),
                    ),
                    const SizedBox(height: 28),
                    OkiCard(
                      padding: const EdgeInsets.all(OkiSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _email,
                            enabled: !loading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.username],
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'name@example.com',
                              prefixIcon: Icon(Icons.alternate_email_rounded),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Введите email';
                              if (!v.contains('@')) return 'Некорректный email';
                              return null;
                            },
                          ),
                          const SizedBox(height: OkiSpacing.md),
                          TextFormField(
                            controller: _password,
                            enabled: !loading,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: 'Пароль',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                  size: 19,
                                ),
                              ),
                            ),
                            validator: (value) =>
                                (value ?? '').isEmpty ? 'Введите пароль' : null,
                          ),
                          if (error != null) ...[
                            const SizedBox(height: OkiSpacing.md),
                            Container(
                              padding: const EdgeInsets.all(OkiSpacing.md),
                              decoration: BoxDecoration(
                                color: c.errorBg,
                                borderRadius: BorderRadius.circular(OkiRadii.sm),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.error_outline_rounded, size: 18, color: c.error),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      error,
                                      style: context.texts.bodySmall?.copyWith(color: c.error),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: OkiSpacing.lg),
                          OkiButton(
                            label: 'Войти',
                            icon: Icons.login_rounded,
                            loading: loading,
                            onPressed: loading ? null : _submit,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: OkiSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shield_outlined, size: 15, color: c.muted),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Доступ только для сотрудников OkiOk',
                            style: context.texts.bodySmall?.copyWith(color: c.muted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Сервер: ${Uri.parse(baseUrl).host}',
                      textAlign: TextAlign.center,
                      style: context.texts.bodySmall?.copyWith(
                        color: c.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
