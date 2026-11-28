import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_tokens.dart';

export 'app_tokens.dart';

/// Tema Material derivado dos tokens. Os componentes de `core/widgets` usam
/// os tokens diretamente; este tema cobre os widgets nativos que ainda
/// aparecem (date picker, dropdown, scrollbars, seleção de texto etc.).
abstract final class DriveProfitTheme {
  /// Barras do sistema acompanhando o tema ativo.
  static SystemUiOverlayStyle get systemOverlay {
    final dark = AppColors.isDark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
    );
  }

  /// Tema Material da paleta ativa ([AppColors.palette]).
  static ThemeData build() {
    final brightness = AppColors.palette.brightness;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      secondary: AppColors.accent,
      onSecondary: AppColors.onAccent,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.backgroundSecondary,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surfaceElevated,
      surfaceContainerHighest: AppColors.surfaceElevated,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      error: AppColors.error,
      onError: AppColors.isDark ? AppColors.onAccent : Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme
          .copyWith(
            headlineSmall: AppTypography.titleLarge,
            titleLarge: AppTypography.title,
            titleMedium: AppTypography.headline,
            bodyLarge: AppTypography.body,
            bodyMedium: AppTypography.callout,
            bodySmall: AppTypography.caption,
            labelLarge: AppTypography.bodyStrong,
          )
          .apply(
            bodyColor: AppColors.textPrimary,
            displayColor: AppColors.textPrimary,
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: systemOverlay,
        titleTextStyle: AppTypography.headline,
      ),
      iconTheme: IconThemeData(color: AppColors.textSecondary, size: 22),
      dividerTheme: DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      dividerColor: AppColors.border,
      inputDecorationTheme: inputDecorationTheme,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.accentForeground,
        selectionColor: AppColors.tint(AppColors.accent, 0.3),
        selectionHandleColor: AppColors.accentForeground,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.accentForeground,
        linearTrackColor: AppColors.surfaceElevated,
        circularTrackColor: Colors.transparent,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          textStyle: AppTypography.bodyStrong,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.overlay,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xlAll,
          side: BorderSide(color: AppColors.border),
        ),
        titleTextStyle: AppTypography.headline,
        contentTextStyle: AppTypography.callout,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.overlay,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.overlay,
        headerForegroundColor: AppColors.textPrimary,
        dividerColor: AppColors.border,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        todayBorder: BorderSide(color: AppColors.accentForeground),
        todayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.onAccent
              : AppColors.accentForeground,
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.onAccent
              : states.contains(WidgetState.disabled)
              ? AppColors.textTertiary
              : AppColors.textPrimary,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.accent
              : Colors.transparent,
        ),
        yearForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.onAccent
              : AppColors.textPrimary,
        ),
        yearBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.accent
              : Colors.transparent,
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.accentForeground,
        ),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.overlay,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.scrim,
        showDragHandle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.overlay,
        contentTextStyle: AppTypography.body,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: AppColors.border),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.overlay,
        surfaceTintColor: Colors.transparent,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.border),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(
            backgroundColor: AppColors.background,
          ),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static InputDecorationTheme get inputDecorationTheme => InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    hintStyle: AppTypography.body.copyWith(color: AppColors.textTertiary),
    prefixStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
    helperStyle: AppTypography.caption,
    helperMaxLines: 3,
    errorStyle: AppTypography.caption.copyWith(color: AppColors.error),
    errorMaxLines: 3,
    prefixIconColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? AppColors.textPrimary
          : AppColors.textTertiary,
    ),
    suffixIconColor: AppColors.textTertiary,
    isDense: false,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: 14,
    ),
    border: _outline(AppColors.border),
    enabledBorder: _outline(AppColors.border),
    disabledBorder: _outline(AppColors.backgroundSecondary),
    focusedBorder: _outline(AppColors.accentForeground, width: 1.5),
    errorBorder: _outline(AppColors.error),
    focusedErrorBorder: _outline(AppColors.error, width: 1.5),
  );

  static OutlineInputBorder _outline(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.mdAll,
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
