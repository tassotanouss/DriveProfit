import 'package:flutter/material.dart';

/// Design tokens do DriveProfit (Dark Minimal).
///
/// Toda cor, espaçamento, raio, tipografia e duração usada nas telas deve vir
/// daqui. Telas não devem declarar `Color(0x...)` nem números mágicos de layout.
/// Paleta de cores de um tema (escuro ou claro).
@immutable
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.backgroundSecondary,
    required this.surface,
    required this.surfaceElevated,
    required this.overlay,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.onAccent,
    required this.accentForeground,
    required this.success,
    required this.warning,
    required this.error,
    required this.scrim,
  });

  final Brightness brightness;
  final Color background;
  final Color backgroundSecondary;
  final Color surface;

  /// Preenchimento sutil (botão secundário, trilhas, skeleton).
  final Color surfaceElevated;

  /// Fundo de camadas sobrepostas: bottom sheet, modal, toast.
  final Color overlay;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  /// Preenchimento de ação principal e indicadores.
  final Color accent;

  /// Texto/ícone sobre [accent].
  final Color onAccent;

  /// Accent usado como cor de texto/ícone sobre o fundo (no claro precisa
  /// ser mais escuro que o preenchimento para manter contraste).
  final Color accentForeground;
  final Color success;
  final Color warning;
  final Color error;
  final Color scrim;

  bool get isDark => brightness == Brightness.dark;

  /// Dark Minimal (padrão).
  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF0D0D0D),
    backgroundSecondary: Color(0xFF141414),
    surface: Color(0xFF1A1A1A),
    surfaceElevated: Color(0xFF222222),
    overlay: Color(0xFF222222),
    border: Color(0xFF2A2A2A),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA1A1AA),
    textTertiary: Color(0xFF71717A),
    accent: Color(0xFFB6F36B),
    onAccent: Color(0xFF0D0D0D),
    accentForeground: Color(0xFFB6F36B),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    scrim: Color(0xB3000000),
  );

  /// Versão clara com a mesma hierarquia. Os estados usam tons mais escuros
  /// para manter contraste AA sobre fundo branco.
  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFFAFAFA),
    backgroundSecondary: Color(0xFFF4F4F5),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEFEFF1),
    overlay: Color(0xFFFFFFFF),
    border: Color(0xFFE4E4E7),
    textPrimary: Color(0xFF0A0A0A),
    textSecondary: Color(0xFF52525B),
    textTertiary: Color(0xFF71717A),
    accent: Color(0xFFB6F36B),
    onAccent: Color(0xFF0D0D0D),
    accentForeground: Color(0xFF4D7C0F),
    success: Color(0xFF16A34A),
    warning: Color(0xFFB45309),
    error: Color(0xFFDC2626),
    scrim: Color(0x66000000),
  );
}

/// Cores do tema ativo. O app troca [palette] na raiz e reconstrói a árvore,
/// então as telas podem ler `AppColors.x` diretamente.
abstract final class AppColors {
  static AppPalette palette = AppPalette.dark;

  static bool get isDark => palette.isDark;

  // Superfícies
  static Color get background => palette.background;
  static Color get backgroundSecondary => palette.backgroundSecondary;
  static Color get surface => palette.surface;
  static Color get surfaceElevated => palette.surfaceElevated;
  static Color get overlay => palette.overlay;
  static Color get border => palette.border;
  static Color get scrim => palette.scrim;

  // Texto
  static Color get textPrimary => palette.textPrimary;
  static Color get textSecondary => palette.textSecondary;
  static Color get textTertiary => palette.textTertiary;

  // Marca e estados
  static Color get accent => palette.accent;
  static Color get onAccent => palette.onAccent;
  static Color get accentForeground => palette.accentForeground;
  static Color get success => palette.success;
  static Color get warning => palette.warning;
  static Color get error => palette.error;

  /// Lucro e prejuízo usam as cores semânticas, não o accent: o accent fica
  /// reservado para ação principal, estado ativo e indicadores.
  static Color get profit => success;
  static Color get loss => error;

  static Color tint(Color color, [double alpha = 0.12]) =>
      color.withValues(alpha: alpha);
}

/// Escala de espaçamento em múltiplos de 4.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Padding horizontal padrão das telas principais.
  static const double screen = 20;

  /// Largura máxima de conteúdo em tablets/telas grandes.
  static const double maxContentWidth = 640;

  /// Alvo de toque mínimo (Material 48 / Apple 44).
  static const double minTouchTarget = 48;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 200);
  static const slow = Duration(milliseconds: 320);
  static const curve = Curves.easeOutCubic;

  /// Respeita "remover animações" / "reduzir movimento" do sistema.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}

/// Hierarquia tipográfica em Inter (embutida no app), com números tabulares
/// para valores. As cores acompanham o tema ativo.
abstract final class AppTypography {
  static const fontFamily = 'Inter';
  static const _tabular = [FontFeature.tabularFigures()];

  /// Valor principal de uma tela (ex.: lucro de hoje).
  static TextStyle get display => TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.2,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  /// Título grande de tela raiz.
  static TextStyle get titleLarge => TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: AppColors.textPrimary,
  );

  static TextStyle get title => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  static TextStyle get headline => TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  static TextStyle get metric => TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  static TextStyle get body => TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static TextStyle get bodyStrong => TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  static TextStyle get callout => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextStyle get label => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  /// Rótulos de seção em caixa alta (uso pontual).
  static TextStyle get overline => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: AppColors.textTertiary,
  );

  static TextStyle get caption => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: _tabular,
  );
}
