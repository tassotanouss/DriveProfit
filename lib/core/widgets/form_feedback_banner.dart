import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_tokens.dart';

enum FormFeedbackType { success, error, info }

/// Aviso inline de formulário. Erros e sucessos rolam a tela até o aviso,
/// garantindo que a mensagem seja vista mesmo com o botão no fim da página.
class FormFeedbackBanner extends StatefulWidget {
  const FormFeedbackBanner({
    super.key,
    required this.title,
    required this.message,
    required this.type,
  });

  final String title;
  final String message;
  final FormFeedbackType type;

  @override
  State<FormFeedbackBanner> createState() => _FormFeedbackBannerState();
}

class _FormFeedbackBannerState extends State<FormFeedbackBanner> {
  @override
  void initState() {
    super.initState();
    _revealIfNeeded();
  }

  @override
  void didUpdateWidget(covariant FormFeedbackBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title ||
        oldWidget.message != widget.message ||
        oldWidget.type != widget.type) {
      _revealIfNeeded();
    }
  }

  void _revealIfNeeded() {
    if (widget.type == FormFeedbackType.info) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0,
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.curve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (widget.type) {
      FormFeedbackType.success => (AppIcons.success, AppColors.success),
      FormFeedbackType.error => (AppIcons.error, AppColors.error),
      FormFeedbackType.info => (AppIcons.info, AppColors.textSecondary),
    };

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: widget.type == FormFeedbackType.info
              ? AppColors.surface
              : AppColors.tint(color, 0.08),
          borderRadius: AppRadius.lgAll,
          border: Border.all(
            color: widget.type == FormFeedbackType.info
                ? AppColors.border
                : AppColors.tint(color, 0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: AppTypography.bodyStrong.copyWith(
                      color: widget.type == FormFeedbackType.info
                          ? AppColors.textPrimary
                          : color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(widget.message, style: AppTypography.callout),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
