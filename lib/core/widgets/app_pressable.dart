import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';

enum AppHaptic { none, selection, light, medium }

void triggerHaptic(AppHaptic haptic) {
  switch (haptic) {
    case AppHaptic.none:
      return;
    case AppHaptic.selection:
      HapticFeedback.selectionClick();
    case AppHaptic.light:
      HapticFeedback.lightImpact();
    case AppHaptic.medium:
      HapticFeedback.mediumImpact();
  }
}

/// Base de toda superfície tocável: feedback de pressão (escala + opacidade),
/// háptico opcional, foco por teclado/controle e semântica de botão.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.haptic = AppHaptic.none,
    this.semanticLabel,
    this.selected,
    this.borderRadius = AppRadius.mdAll,
    this.pressedScale = 0.98,
    this.isButton = true,
    this.excludeChildSemantics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final AppHaptic haptic;
  final String? semanticLabel;
  final bool? selected;
  final BorderRadius borderRadius;
  final double pressedScale;
  final bool isButton;
  final bool excludeChildSemantics;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    triggerHaptic(widget.haptic);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.fast);

    return Semantics(
      button: widget.isButton,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.excludeChildSemantics,
      child: FocusableActionDetector(
        enabled: _enabled,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (widget.onTap != null) _handleTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: widget.onTap == null ? null : _handleTap,
          onLongPress: widget.onLongPress,
          child: AnimatedScale(
            scale: _pressed ? widget.pressedScale : 1,
            duration: duration,
            curve: AppMotion.curve,
            child: AnimatedOpacity(
              opacity: _pressed ? 0.72 : 1,
              duration: duration,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: widget.borderRadius,
                  border: _focused
                      ? Border.all(color: AppColors.accentForeground, width: 2)
                      : null,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
