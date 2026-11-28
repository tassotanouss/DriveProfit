import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Conjunto único de ícones do app (Lucide, traço fino).
///
/// As telas referenciam nomes semânticos, nunca `LucideIcons.*` direto:
/// trocar a biblioteca exige mudar apenas este arquivo.
abstract final class AppIcons {
  // Navegação (Lucide não tem variante preenchida: o estado ativo é
  // indicado pela cor e pelo indicador da barra).
  static const IconData home = LucideIcons.layoutDashboard;
  static const IconData homeActive = LucideIcons.layoutDashboard;
  static const IconData entries = LucideIcons.notebookPen;
  static const IconData entriesActive = LucideIcons.notebookPen;
  static const IconData reports = LucideIcons.chartColumn;
  static const IconData reportsActive = LucideIcons.chartColumn;
  static const IconData goals = LucideIcons.flag;
  static const IconData goalsActive = LucideIcons.flag;
  static const IconData profile = LucideIcons.user;
  static const IconData profileActive = LucideIcons.user;

  // Ações
  static const IconData back = LucideIcons.chevronLeft;
  static const IconData close = LucideIcons.x;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData chevronLeft = LucideIcons.chevronLeft;
  static const IconData chevronDown = LucideIcons.chevronDown;
  static const IconData check = LucideIcons.check;
  static const IconData edit = LucideIcons.pencil;
  static const IconData delete = LucideIcons.trash2;
  static const IconData search = LucideIcons.search;
  static const IconData clear = LucideIcons.circleX;
  static const IconData calendar = LucideIcons.calendar;
  static const IconData logout = LucideIcons.logOut;
  static const IconData tune = LucideIcons.slidersHorizontal;
  static const IconData language = LucideIcons.languages;
  static const IconData visibility = LucideIcons.eye;
  static const IconData visibilityOff = LucideIcons.eyeOff;
  static const IconData add = LucideIcons.plus;
  static const IconData undo = LucideIcons.undo2;
  static const IconData arrowUp = LucideIcons.arrowUpRight;
  static const IconData arrowDown = LucideIcons.arrowDownRight;

  // Aparência
  static const IconData themeSystem = LucideIcons.smartphone;
  static const IconData themeDark = LucideIcons.moon;
  static const IconData themeLight = LucideIcons.sun;
  static const IconData appearance = LucideIcons.sunMoon;

  // Domínio
  static const IconData revenue = LucideIcons.banknote;
  static const IconData expense = LucideIcons.receipt;
  static const IconData profit = LucideIcons.trendingUp;
  static const IconData loss = LucideIcons.trendingDown;
  static const IconData distance = LucideIcons.route;
  static const IconData odometer = LucideIcons.gauge;
  static const IconData rides = LucideIcons.car;
  static const IconData time = LucideIcons.clock;
  static const IconData fuel = LucideIcons.fuel;
  static const IconData wallet = LucideIcons.wallet;
  static const IconData fixedCost = LucideIcons.calendarSync;
  static const IconData startDate = LucideIcons.calendarCheck;
  static const IconData currency = LucideIcons.coins;
  static const IconData history = LucideIcons.history;
  static const IconData checklist = LucideIcons.listChecks;

  // Estados
  static const IconData success = LucideIcons.circleCheck;
  static const IconData error = LucideIcons.circleAlert;
  static const IconData info = LucideIcons.info;
  static const IconData warning = LucideIcons.triangleAlert;
  static const IconData empty = LucideIcons.inbox;
  static const IconData lock = LucideIcons.lock;
  static const IconData mail = LucideIcons.mail;
  static const IconData pending = LucideIcons.circle;
}
