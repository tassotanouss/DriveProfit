import 'package:flutter/material.dart';

/// Conjunto único de ícones do app (Material Symbols, traço arredondado).
///
/// As telas referenciam nomes semânticos, nunca `Icons.*` direto: trocar a
/// biblioteca (ex.: Lucide) exige mudar apenas este arquivo.
abstract final class AppIcons {
  // Navegação
  static const home = Icons.space_dashboard_outlined;
  static const homeActive = Icons.space_dashboard_rounded;
  static const entries = Icons.edit_note_rounded;
  static const entriesActive = Icons.edit_note_rounded;
  static const reports = Icons.bar_chart_rounded;
  static const reportsActive = Icons.bar_chart_rounded;
  static const goals = Icons.flag_outlined;
  static const goalsActive = Icons.flag_rounded;
  static const profile = Icons.person_outline_rounded;
  static const profileActive = Icons.person_rounded;

  // Ações
  static const back = Icons.arrow_back_ios_new_rounded;
  static const close = Icons.close_rounded;
  static const chevronRight = Icons.chevron_right_rounded;
  static const chevronLeft = Icons.chevron_left_rounded;
  static const chevronDown = Icons.keyboard_arrow_down_rounded;
  static const check = Icons.check_rounded;
  static const edit = Icons.edit_outlined;
  static const delete = Icons.delete_outline_rounded;
  static const search = Icons.search_rounded;
  static const clear = Icons.cancel_rounded;
  static const calendar = Icons.calendar_today_outlined;
  static const logout = Icons.logout_rounded;
  static const tune = Icons.tune_rounded;
  static const language = Icons.translate_rounded;
  static const visibility = Icons.visibility_outlined;
  static const visibilityOff = Icons.visibility_off_outlined;

  // Domínio
  static const revenue = Icons.payments_outlined;
  static const expense = Icons.receipt_long_outlined;
  static const profit = Icons.trending_up_rounded;
  static const loss = Icons.trending_down_rounded;
  static const distance = Icons.route_outlined;
  static const odometer = Icons.speed_rounded;
  static const rides = Icons.local_taxi_outlined;
  static const time = Icons.schedule_rounded;
  static const fuel = Icons.local_gas_station_outlined;
  static const wallet = Icons.account_balance_wallet_outlined;
  static const fixedCost = Icons.event_repeat_rounded;
  static const startDate = Icons.event_available_outlined;
  static const currency = Icons.currency_exchange_rounded;
  static const history = Icons.history_rounded;

  // Estados
  static const success = Icons.check_circle_rounded;
  static const error = Icons.error_rounded;
  static const info = Icons.info_rounded;
  static const warning = Icons.warning_amber_rounded;
  static const empty = Icons.inbox_outlined;
  static const lock = Icons.lock_outline_rounded;
  static const mail = Icons.mail_outline_rounded;
}
