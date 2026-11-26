import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

/// Estrutura das telas de acesso: barra com voltar + idioma, marca,
/// título e conteúdo rolável que respeita o teclado.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Row(
                  children: [
                    if (canPop)
                      AppIconButton(
                        icon: AppIcons.back,
                        semanticLabel: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    const Spacer(),
                    const Padding(
                      padding: EdgeInsets.only(right: AppSpacing.sm),
                      child: LanguageButton(),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const BrandMark(),
                          const SizedBox(height: AppSpacing.xxl),
                          Semantics(
                            header: true,
                            child: Text(title, style: AppTypography.titleLarge),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(subtitle!, style: AppTypography.callout),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          ...children,
                          if (footer != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Marca do app: símbolo geométrico + nome.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'DriveProfit',
      excludeSemantics: true,
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              borderRadius: AppRadius.smAll,
            ),
            child: const Icon(
              AppIcons.profit,
              size: 18,
              color: AppColors.onAccent,
            ),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            'DriveProfit',
            style: AppTypography.headline.copyWith(letterSpacing: -0.3),
          ),
        ],
      ),
    );
  }
}

/// Linha "Pergunta? Ação" no rodapé das telas de acesso.
class AuthSwitchPrompt extends StatelessWidget {
  const AuthSwitchPrompt({
    super.key,
    required this.question,
    required this.actionLabel,
    required this.onPressed,
  });

  final String question;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: AppTypography.callout),
        AppButton(
          label: actionLabel,
          variant: AppButtonVariant.ghost,
          size: AppButtonSize.compact,
          expand: false,
          onPressed: onPressed,
        ),
      ],
    );
  }
}
