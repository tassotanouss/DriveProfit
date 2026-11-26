import 'package:flutter/material.dart';

/// Design tokens do DriveProfit (Dark Minimal).
///
/// Toda cor, espaçamento, raio, tipografia e duração usada nas telas deve vir
/// daqui. Telas não devem declarar `Color(0x...)` nem números mágicos de layout.
abstract final class AppColors {
  // Superfícies
  static const background = Color(0xFF0D0D0D);
  static const backgroundSecondary = Color(0xFF141414);
  static const surface = Color(0xFF1A1A1A);
  static const surfaceElevated = Color(0xFF222222);
  static const border = Color(0xFF2A2A2A);

  // Texto
  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFFA1A1AA);
  static const textTertiary = Color(0xFF71717A);

  // Marca e estados
  static const accent = Color(0xFFB6F36B);
  static const onAccent = Color(0xFF0D0D0D);
  static const success = Color(0xFF4ADE80);
  static const warning = Color(0xFFFBBF24);
  static const error = Color(0xFFF87171);

  /// Lucro e prejuízo usam as cores semânticas, não o accent: o accent fica
  /// reservado para ação principal, estado ativo e indicadores.
  static const profit = success;
  static const loss = error;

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

/// Hierarquia tipográfica. Usa a fonte nativa da plataforma
/// (SF Pro no iOS, Roboto no Android) e números tabulares para valores.
abstract final class AppTypography {
  static const _tabular = [FontFeature.tabularFigures()];

  /// Valor principal de uma tela (ex.: lucro de hoje).
  static const display = TextStyle(
    fontSize: 40,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.2,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  /// Título grande de tela raiz.
  static const titleLarge = TextStyle(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: AppColors.textPrimary,
  );

  static const title = TextStyle(
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  static const headline = TextStyle(
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  static const metric = TextStyle(
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  static const body = TextStyle(
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const bodyStrong = TextStyle(
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  static const callout = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const label = TextStyle(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  /// Rótulos de seção em caixa alta (uso pontual).
  static const overline = TextStyle(
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: AppColors.textTertiary,
  );

  static const caption = TextStyle(
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: _tabular,
  );
}
