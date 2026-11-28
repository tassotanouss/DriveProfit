import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/tab_reloadable.dart';
import '../../../core/widgets/widgets.dart';
import '../../dashboard/pages/dashboard_page.dart';
import '../../lancamentos/pages/lancamentos_page.dart';
import '../../metas/pages/metas_page.dart';
import '../../profile/pages/profile_page.dart';
import '../../relatorios/pages/relatorios_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  final _dashboardKey = GlobalKey();
  final _lancamentosKey = GlobalKey();
  final _relatoriosKey = GlobalKey();
  final _metasKey = GlobalKey();
  final _profileKey = GlobalKey();

  late final List<GlobalKey> _keys = [
    _dashboardKey,
    _lancamentosKey,
    _relatoriosKey,
    _metasKey,
    _profileKey,
  ];

  void _select(int index) {
    setState(() => currentIndex = index);

    final state = _keys[index].currentState;
    if (state is TabReloadable) {
      (state as TabReloadable).reloadOnTabFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final currencyController = CurrencyScope.controllerOf(context);

    return ValueListenableBuilder<CurrencyConfig>(
      valueListenable: currencyController,
      builder: (context, _, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(
            index: currentIndex,
            children: [
              DashboardPage(key: _dashboardKey, onNavigateTab: _select),
              LancamentosPage(key: _lancamentosKey),
              RelatoriosPage(key: _relatoriosKey),
              MetasPage(key: _metasKey),
              ProfilePage(key: _profileKey),
            ],
          ),
          bottomNavigationBar: AppBottomNavigation(
            currentIndex: currentIndex,
            onTap: _select,
            items: [
              AppNavItem(
                icon: AppIcons.home,
                activeIcon: AppIcons.homeActive,
                label: tr('Dashboard'),
              ),
              AppNavItem(
                icon: AppIcons.entries,
                activeIcon: AppIcons.entriesActive,
                label: tr('Lançamentos'),
              ),
              AppNavItem(
                icon: AppIcons.reports,
                activeIcon: AppIcons.reportsActive,
                label: tr('Relatórios'),
              ),
              AppNavItem(
                icon: AppIcons.goals,
                activeIcon: AppIcons.goalsActive,
                label: tr('Metas'),
              ),
              AppNavItem(
                icon: AppIcons.profile,
                activeIcon: AppIcons.profileActive,
                label: tr('Perfil'),
              ),
            ],
          ),
        );
      },
    );
  }
}
