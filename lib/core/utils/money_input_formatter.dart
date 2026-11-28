import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Máscara de dinheiro estilo app de banco: os dígitos entram pela direita
/// (digitar 1 2 3 4 5 mostra "123,45"), com separadores da moeda escolhida.
///
/// O texto resultante continua compatível com `FormValidators.parseDecimal`.
class MoneyInputFormatter extends TextInputFormatter {
  MoneyInputFormatter({required this.locale, this.decimalDigits = 2});

  final String locale;
  final int decimalDigits;

  /// Limite para evitar overflow e valores absurdos (até 999 bilhões).
  static const _maxDigits = 14;

  /// Formata um valor já salvo para exibir no campo mascarado.
  static String formatValue(
    double? value, {
    required String locale,
    int decimalDigits = 2,
  }) {
    if (value == null || value == 0) return '';
    return _formatter(locale, decimalDigits).format(value);
  }

  static NumberFormat _formatter(String locale, int decimalDigits) {
    return NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = decimalDigits
      ..maximumFractionDigits = decimalDigits;
  }

  static String _digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = _digits(newValue.text);

    // Apagar só um separador não muda os dígitos: remove o último dígito
    // para o backspace não "travar".
    if (newValue.text.length < oldValue.text.length &&
        digits == _digits(oldValue.text) &&
        digits.isNotEmpty) {
      digits = digits.substring(0, digits.length - 1);
    }

    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > _maxDigits) return oldValue;

    final value = int.parse(digits) / math.pow(10, decimalDigits);
    final text = _formatter(locale, decimalDigits).format(value);

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
