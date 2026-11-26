import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/app_preferences.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../services/auth_service.dart';
import '../widgets/auth_layout.dart';
import 'forgot_password_page.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _authService = const AuthService();
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool tentouEnviar = false;
  bool enviando = false;
  FormFeedbackType? feedbackType;
  String? feedbackTitle;
  String? feedbackMessage;

  void mostrarFeedback({
    required FormFeedbackType type,
    required String title,
    required String message,
  }) {
    setState(() {
      feedbackType = type;
      feedbackTitle = title;
      feedbackMessage = message;
    });
  }

  Future<void> entrar() async {
    final l = AppLocalizations.of(context);
    final tr = l.text;
    final navigator = Navigator.of(context);
    final currencyController = CurrencyScope.controllerOf(context);

    setState(() {
      tentouEnviar = true;
      enviando = true;
    });

    if (!_formKey.currentState!.validate()) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Revise seus dados'),
        message: tr('Confira o e-mail e a senha antes de continuar.'),
      );
      setState(() {
        enviando = false;
      });
      return;
    }

    final email = FormValidators.normalizeEmail(emailController.text);
    final senha = senhaController.text;

    try {
      final credential = await _authService.signIn(
        email: email,
        password: senha,
      );
      final prefs = await AppPreferences.load(userId: credential.user?.uid);
      final currentUser = _authService.currentUserOrNull;

      await prefs.setString('userEmail', currentUser?.email ?? email);

      final savedName = prefs.getString('userName')?.trim() ?? '';
      final displayName = currentUser?.displayName?.trim() ?? '';
      if (savedName.isEmpty && displayName.isNotEmpty) {
        await prefs.setString('userName', displayName);
      }

      final startDate = prefs.getString('userStartDate')?.trim() ?? '';
      if (startDate.isEmpty) {
        await prefs.setString(
          'userStartDate',
          DateFormat('yyyy-MM-dd').format(DateTime.now()),
        );
      }

      if (!mounted) {
        return;
      }

      await currencyController.reloadForCurrentUser();
      if (!mounted) {
        return;
      }

      mostrarFeedback(
        type: FormFeedbackType.success,
        title: tr('Login realizado com sucesso.'),
        message: tr('Sua sessão foi restaurada com segurança neste aparelho.'),
      );
      navigator.popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (error) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Acesso não autorizado'),
        message: mapAuthErrorMessage(exception: error, translate: tr),
      );
    } catch (_) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Não foi possível entrar'),
        message: tr('Tente novamente em alguns instantes.'),
      );
    } finally {
      if (mounted) {
        setState(() {
          enviando = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final autovalidate = tentouEnviar
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;

    return AuthLayout(
      title: tr('Acesse sua conta'),
      subtitle: tr('Use seu e-mail e sua senha cadastrados para continuar.'),
      footer: AuthSwitchPrompt(
        question: tr('Ainda não tem conta?'),
        actionLabel: tr('Criar conta'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SignupPage()),
          );
        },
      ),
      children: [
        if (feedbackType != null &&
            feedbackTitle != null &&
            feedbackMessage != null)
          FormFeedbackBanner(
            title: feedbackTitle!,
            message: feedbackMessage!,
            type: feedbackType!,
          ),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: tr('E-mail de acesso'),
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                hint: tr('nome@exemplo.com'),
                prefixIcon: AppIcons.mail,
                autofillHints: const [AutofillHints.email],
                autovalidateMode: autovalidate,
                validator: (value) =>
                    FormValidators.validateEmail(value, translate: tr),
              ),
              AppTextField(
                label: tr('Senha'),
                controller: senhaController,
                obscureText: true,
                hint: tr('Sua senha de acesso'),
                prefixIcon: AppIcons.lock,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                autovalidateMode: autovalidate,
                bottomSpacing: AppSpacing.xxs,
                onSubmitted: (_) {
                  if (!enviando) entrar();
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return tr('Informe sua senha para entrar.');
                  }
                  return null;
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: AppButton(
                  label: tr('Esqueci minha senha'),
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.compact,
                  expand: false,
                  onPressed: enviando
                      ? null
                      : () {
                          final normalizedEmail = FormValidators.normalizeEmail(
                            emailController.text,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ForgotPasswordPage(
                                initialEmail: normalizedEmail,
                              ),
                            ),
                          );
                        },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: tr('Entrar no aplicativo'),
                loading: enviando,
                onPressed: entrar,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
