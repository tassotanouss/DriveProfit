import 'package:app/core/theme/app_theme_controller.dart';
import 'package:app/core/theme/app_tokens.dart';
import 'package:app/core/utils/form_validators.dart';
import 'package:app/core/utils/money_input_formatter.dart';
import 'package:app/core/widgets/animated_number.dart';
import 'package:app/core/widgets/profit_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

TextEditingValue _type(MoneyInputFormatter f, String old, String next) {
  return f.formatEditUpdate(
    TextEditingValue(text: old),
    TextEditingValue(text: next),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting());

  group('MoneyInputFormatter', () {
    final brl = MoneyInputFormatter(locale: 'pt_BR');
    final usd = MoneyInputFormatter(locale: 'en_US');

    test('digitos entram pela direita com separadores da moeda', () {
      expect(_type(brl, '', '1').text, '0,01');
      expect(_type(brl, '0,01', '0,012').text, '0,12');
      expect(_type(brl, '123,45', '123,456').text, '1.234,56');
      expect(_type(usd, '', '123456').text, '1,234.56');
    });

    test('apagar um separador remove o ultimo digito', () {
      expect(_type(brl, '1.234,56', '1.23456').text, '123,45');
    });

    test('limpar o campo zera o texto', () {
      expect(_type(brl, '0,01', '').text, '');
      expect(_type(brl, '0,01', '0,0').text, '');
    });

    test('texto mascarado continua legivel pelo parser existente', () {
      for (final f in [brl, usd]) {
        final text = _type(f, '', '123456789').text;
        expect(FormValidators.parseDecimal(text), 1234567.89);
      }
      expect(
        MoneyInputFormatter.formatValue(1500, locale: 'pt_BR'),
        '1.500,00',
      );
      expect(MoneyInputFormatter.formatValue(0, locale: 'pt_BR'), '');
    });
  });

  group('AppThemeController', () {
    test('padrao e escuro e a escolha fica salva', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = await AppThemeController.load();
      expect(controller.value, ThemeMode.dark);
      expect(controller.paletteFor(Brightness.light), AppPalette.dark);

      await controller.setMode(ThemeMode.light);
      final reloaded = await AppThemeController.load();
      expect(reloaded.value, ThemeMode.light);
      expect(reloaded.paletteFor(Brightness.dark), AppPalette.light);
    });

    test('modo sistema segue o brilho do aparelho', () {
      final controller = AppThemeController(ThemeMode.system);
      expect(controller.paletteFor(Brightness.light), AppPalette.light);
      expect(controller.paletteFor(Brightness.dark), AppPalette.dark);
    });
  });

  testWidgets('AnimatedNumber termina no valor exato', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedNumber(
          value: 1234.5,
          format: (v) => v.toStringAsFixed(2),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1234.50'), findsOneWidget);
  });

  testWidgets('DeltaBadge mostra variacao e caso sem base', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            DeltaBadge(
              current: 120,
              previous: 100,
              label: 'vs. ontem',
              emptyLabel: 'sem base',
            ),
            DeltaBadge(
              current: 50,
              previous: 0,
              label: 'vs. ontem',
              emptyLabel: 'sem base',
            ),
          ],
        ),
      ),
    );
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('sem base'), findsOneWidget);
  });

  testWidgets('ProfitCalendar abre o dia tocado', (tester) async {
    DateTime? tocado;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfitCalendar(
            month: DateTime(2026, 6),
            values: const {3: 150, 4: -20},
            weekdayLabels: const ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'],
            formatValue: (v) => v.toStringAsFixed(0),
            dayLabel: (d) => '${d.day}',
            onDayTap: (d) => tocado = d,
          ),
        ),
      ),
    );
    // Junho/2026 tem 30 dias.
    expect(find.text('30'), findsOneWidget);
    expect(find.text('31'), findsNothing);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(tocado, DateTime(2026, 6, 3));
  });
}
