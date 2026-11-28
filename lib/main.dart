import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'core/localization/app_locale_scope.dart';
import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme_controller.dart';
import 'core/theme/drive_profit_theme.dart';
import 'core/utils/currency_scope.dart';
import 'features/auth/services/firebase_bootstrap.dart';
import 'features/auth/widgets/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();
  await initializeDateFormatting();

  final firebaseBootstrap = await FirebaseBootstrapResult.initialize();
  final currencyController = await CurrencyController.load();
  final localeController = await AppLocaleController.load();
  final themeController = await AppThemeController.load();

  runApp(
    DriveProfitApp(
      currencyController: currencyController,
      localeController: localeController,
      themeController: themeController,
      firebaseBootstrap: firebaseBootstrap,
    ),
  );
}

class DriveProfitApp extends StatefulWidget {
  const DriveProfitApp({
    super.key,
    required this.currencyController,
    required this.localeController,
    required this.themeController,
    required this.firebaseBootstrap,
  });

  final CurrencyController currencyController;
  final AppLocaleController localeController;
  final AppThemeController themeController;
  final FirebaseBootstrapResult firebaseBootstrap;

  @override
  State<DriveProfitApp> createState() => _DriveProfitAppState();
}

class _DriveProfitAppState extends State<DriveProfitApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.themeController.addListener(_applyPalette);
    _applyPalette(rebuild: false);
  }

  @override
  void dispose() {
    widget.themeController.removeListener(_applyPalette);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _applyPalette();

  /// Troca a paleta global e reconstrói a árvore inteira, preservando o
  /// estado das telas (as cores são lidas de [AppColors] em cada build).
  void _applyPalette({bool rebuild = true}) {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final palette = widget.themeController.paletteFor(brightness);
    final changed = palette != AppColors.palette;
    AppColors.palette = palette;
    SystemChrome.setSystemUIOverlayStyle(DriveProfitTheme.systemOverlay);
    if (!rebuild || !changed || !mounted) return;

    setState(() {});
    void markAll(Element element) {
      element.markNeedsBuild();
      element.visitChildren(markAll);
    }

    (context as Element).visitChildren(markAll);
  }

  @override
  Widget build(BuildContext context) {
    return AppThemeScope(
      controller: widget.themeController,
      child: AppLocaleScope(
        controller: widget.localeController,
        child: CurrencyScope(
          controller: widget.currencyController,
          child: ValueListenableBuilder<Locale>(
            valueListenable: widget.localeController,
            builder: (context, locale, _) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'DriveProfit',
                theme: DriveProfitTheme.build(),
                builder: (context, child) =>
                    AnnotatedRegion<SystemUiOverlayStyle>(
                      value: DriveProfitTheme.systemOverlay,
                      child: child ?? const SizedBox.shrink(),
                    ),
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: AuthGate(
                  bootstrap: widget.firebaseBootstrap,
                  currencyController: widget.currencyController,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
