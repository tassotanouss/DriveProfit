import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/app_preferences.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/tab_reloadable.dart';
import '../../../core/utils/custos_fixos_helper.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/lancamento_model.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    implements TabReloadable {
  bool carregando = true;
  double custoDiario = 0;
  double totalMensalCustosFixos = 0;
  int diasDoMesAtual = 30;

  double faturamentoHoje = 0;
  double lucroHoje = 0;
  double kmHoje = 0;
  int corridasHoje = 0;
  String horasHoje = '--:--';

  double metaDiaria = 0;
  double metaSemanal = 0;
  double metaMensal = 0;

  double faturamentoSemana = 0;
  double faturamentoMes = 0;
  double despesasMes = 0;
  double lucroMes = 0;

  double combustivelMes = 0;
  double extrasMes = 0;

  double custosFixosCobertosNoMes = 0;
  double custosFixosRestantesNoMes = 0;
  double lucroMedioDiarioNecessario = 0;

  List<LancamentoModel> ultimos7Dias = [];

  @override
  void initState() {
    super.initState();
    carregarDashboard();
  }

  @override
  Future<void> reloadOnTabFocus() => carregarDashboard();

  Future<void> carregarDashboard() async {
    final prefs = await AppPreferences.load();

    final agora = DateTime.now();
    final diasDoMes = CustosFixosHelper.obterDiasNoMes(agora);
    final totalCustosFixos = CustosFixosHelper.obterTotalMensalDosPrefs(prefs);
    final dataHoje = DateFormat('yyyy-MM-dd').format(agora);

    final inicioSemana = agora.subtract(Duration(days: agora.weekday - 1));

    final metaDiariaSalva = prefs.getDouble('metaDiaria') ?? 0;
    final metaSemanalSalva = prefs.getDouble('metaSemanal') ?? 0;
    final metaMensalSalva = prefs.getDouble('metaMensal') ?? 0;

    final listaString = prefs.getStringList('lancamentos') ?? [];
    final lista = listaString
        .map((item) => LancamentoModel.fromJson(jsonDecode(item)))
        .toList();

    final lancamentoHojeLista = lista
        .where((item) => item.data == dataHoje)
        .toList();

    double somaSemana = 0;
    double somaMesFaturamento = 0;
    double somaMesCombustivel = 0;
    double somaMesExtras = 0;
    double somaMesLucro = 0;
    double somaMesCustoFixoAplicado = 0;

    for (final item in lista) {
      final dataItem = DateTime.parse(item.data);

      final mesmoMes =
          dataItem.year == agora.year && dataItem.month == agora.month;

      final dentroDaSemana =
          !dataItem.isBefore(
            DateTime(inicioSemana.year, inicioSemana.month, inicioSemana.day),
          ) &&
          !dataItem.isAfter(
            DateTime(agora.year, agora.month, agora.day, 23, 59, 59),
          );

      if (mesmoMes) {
        somaMesFaturamento += item.faturamento;
        somaMesCombustivel += item.combustivel;
        somaMesExtras += item.extras;
        somaMesLucro += item.lucro;
        somaMesCustoFixoAplicado += item.custoFixoAplicado;
      }

      if (dentroDaSemana) {
        somaSemana += item.faturamento;
      }
    }

    final custoFixoDiarioCalculado = CustosFixosHelper.obterCustoDiario(
      agora,
      totalCustosFixos,
    );
    final custosCobertosNoMes = somaMesCustoFixoAplicado > totalCustosFixos
        ? totalCustosFixos
        : somaMesCustoFixoAplicado;
    final custosRestantesNoMes = totalCustosFixos - custosCobertosNoMes;
    final lucroDiarioNecessario = CustosFixosHelper.obterCustoDiario(
      agora,
      custosRestantesNoMes,
    );

    final listaOrdenada = [...lista];
    listaOrdenada.sort((a, b) => a.data.compareTo(b.data));

    final hojeSemHora = DateTime(agora.year, agora.month, agora.day);
    final inicio7Dias = hojeSemHora.subtract(const Duration(days: 6));

    final ultimos7 = listaOrdenada.where((item) {
      final data = DateTime.parse(item.data);
      final dataSemHora = DateTime(data.year, data.month, data.day);
      return !dataSemHora.isBefore(inicio7Dias) &&
          !dataSemHora.isAfter(hojeSemHora);
    }).toList();

    if (!mounted) return;

    setState(() {
      carregando = false;
      totalMensalCustosFixos = totalCustosFixos;
      custoDiario = custoFixoDiarioCalculado;
      diasDoMesAtual = diasDoMes;

      metaDiaria = metaDiariaSalva;
      metaSemanal = metaSemanalSalva;
      metaMensal = metaMensalSalva;

      faturamentoSemana = somaSemana;
      faturamentoMes = somaMesFaturamento;
      combustivelMes = somaMesCombustivel;
      extrasMes = somaMesExtras;

      despesasMes =
          somaMesCustoFixoAplicado + somaMesCombustivel + somaMesExtras;
      lucroMes = somaMesLucro;

      custosFixosCobertosNoMes = custosCobertosNoMes;
      custosFixosRestantesNoMes = custosRestantesNoMes;
      lucroMedioDiarioNecessario = lucroDiarioNecessario;

      ultimos7Dias = ultimos7;

      if (lancamentoHojeLista.isNotEmpty) {
        final hoje = lancamentoHojeLista.first;
        faturamentoHoje = hoje.faturamento;
        lucroHoje = hoje.lucro;
        kmHoje = hoje.km;
        corridasHoje = hoje.corridas;
        horasHoje = hoje.horas.isEmpty ? '--:--' : hoje.horas;
      } else {
        faturamentoHoje = 0;
        lucroHoje = 0;
        kmHoje = 0;
        corridasHoje = 0;
        horasHoje = '--:--';
      }
    });
  }

  double toDouble(String valor) {
    if (valor.isEmpty) return 0;
    return double.tryParse(valor.replaceAll(',', '.')) ?? 0;
  }

  String formatarMoeda(double valor) {
    return CurrencyScope.of(context).format(valor);
  }

  String abreviarDiaSemana(DateTime data) {
    final locale = AppLocalizations.dateLocaleOf(context);
    final abreviado = DateFormat(
      'EEE',
      locale,
    ).format(data).replaceAll('.', '');
    return capitalizar(abreviado);
  }

  String capitalizar(String texto) {
    if (texto.isEmpty) return texto;
    return '${texto[0].toUpperCase()}${texto.substring(1)}';
  }

  String formatarCabecalhoHoje() {
    final locale = AppLocalizations.dateLocaleOf(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final pattern = languageCode == 'en' ? 'EEEE, MMMM d' : "EEEE, d 'de' MMMM";
    return capitalizar(DateFormat(pattern, locale).format(DateTime.now()));
  }

  List<ChartBar> gerarSerieUltimos7Dias() {
    final agora = DateTime.now();
    final hojeSemHora = DateTime(agora.year, agora.month, agora.day);
    final mapaPorData = <String, LancamentoModel>{};

    for (final item in ultimos7Dias) {
      mapaPorData[item.data] = item;
    }

    return List.generate(7, (index) {
      final data = hojeSemHora.subtract(Duration(days: 6 - index));
      final chave = DateFormat('yyyy-MM-dd').format(data);
      final lancamento = mapaPorData[chave];

      return ChartBar(
        label: abreviarDiaSemana(data),
        detail: capitalizar(
          DateFormat(
            'EEEE, d MMM',
            AppLocalizations.dateLocaleOf(context),
          ).format(data),
        ),
        value: lancamento?.lucro ?? 0,
      );
    });
  }

  double progressoMeta(double arrecadado, double meta) {
    if (meta <= 0) return 0;
    return arrecadado / meta;
  }

  double valorFaltante(double arrecadado, double meta) {
    final faltante = meta - arrecadado;
    return faltante > 0 ? faltante : 0;
  }

  bool bateuMeta(double arrecadado, double meta) {
    if (meta <= 0) return false;
    return arrecadado >= meta;
  }

  Widget _hero(Translate tr) {
    final negativo = lucroHoje < 0;
    final progresso = progressoMeta(faturamentoHoje, metaDiaria);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                negativo ? AppIcons.loss : AppIcons.profit,
                size: 16,
                color: negativo ? AppColors.loss : AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                negativo ? tr('Prejuízo do dia') : tr('Lucro do dia'),
                style: AppTypography.label,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatarMoeda(lucroHoje),
              style: AppTypography.display.copyWith(
                color: negativo ? AppColors.loss : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            tr(
              'Faturamento: {value}',
              params: {'value': formatarMoeda(faturamentoHoje)},
            ),
            style: AppTypography.callout,
          ),
          if (metaDiaria > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            AppProgressBar(value: progresso, semanticLabel: tr('Meta diária')),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(
                      '{value}% da meta',
                      params: {
                        'value': (progresso * 100)
                            .clamp(0, 999)
                            .toStringAsFixed(0),
                      },
                    ),
                    style: AppTypography.caption,
                  ),
                ),
                Text(
                  tr(
                    'Meta: {value}',
                    params: {'value': formatarMoeda(metaDiaria)},
                  ),
                  style: AppTypography.caption,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _goalRow({
    required String titulo,
    required double meta,
    required double arrecadado,
    required Translate tr,
  }) {
    final definida = meta > 0;
    final concluiu = bateuMeta(arrecadado, meta);
    final progresso = progressoMeta(arrecadado, meta);

    final String status;
    final Color statusColor;
    if (!definida) {
      status = tr('Meta não definida');
      statusColor = AppColors.textTertiary;
    } else if (concluiu) {
      status = tr('Meta batida');
      statusColor = AppColors.success;
    } else {
      status = tr(
        'Falta: {value}',
        params: {'value': formatarMoeda(valorFaltante(arrecadado, meta))},
      );
      statusColor = AppColors.textSecondary;
    }

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(titulo, style: AppTypography.body)),
                if (definida)
                  Text(
                    '${(progresso * 100).clamp(0, 999).toStringAsFixed(0)}%',
                    style: AppTypography.bodyStrong,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppProgressBar(
              value: progresso,
              color: concluiu ? AppColors.success : AppColors.accent,
              semanticLabel: titulo,
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.sm,
                runSpacing: 2,
                children: [
                  Text(
                    status,
                    style: AppTypography.caption.copyWith(color: statusColor),
                  ),
                  Text(
                    definida
                        ? '${formatarMoeda(arrecadado)} / ${formatarMoeda(meta)}'
                        : formatarMoeda(arrecadado),
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _custosFixos(Translate tr) {
    final progresso = totalMensalCustosFixos <= 0
        ? 0.0
        : custosFixosCobertosNoMes / totalMensalCustosFixos;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('Custos fixos restantes no mês'), style: AppTypography.label),
          const SizedBox(height: AppSpacing.xs),
          Text(
            formatarMoeda(custosFixosRestantesNoMes),
            style: AppTypography.metric,
          ),
          const SizedBox(height: AppSpacing.md),
          AppProgressBar(
            value: progresso,
            color: AppColors.success,
            semanticLabel: tr('Custos fixos'),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            tr(
              '{covered} de {total} já cobertos',
              params: {
                'covered': formatarMoeda(custosFixosCobertosNoMes),
                'total': formatarMoeda(totalMensalCustosFixos),
              },
            ),
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Text(
            tr(
              'Média diária necessária neste mês: {value}',
              params: {'value': formatarMoeda(lucroMedioDiarioNecessario)},
            ),
            style: AppTypography.callout,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            tr(
              'Baseado em {days} dias no mês atual',
              params: {'days': diasDoMesAtual.toString()},
            ),
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;

    return ScreenContainer(
      title: tr('Hoje'),
      subtitle: formatarCabecalhoHoje(),
      onRefresh: carregarDashboard,
      children: carregando
          ? const [ScreenSkeleton()]
          : [
              _hero(tr),
              const SizedBox(height: AppSpacing.sm),
              BentoGrid(
                children: [
                  MetricTile(
                    icon: AppIcons.rides,
                    label: tr('Corridas'),
                    value: corridasHoje.toString(),
                  ),
                  MetricTile(
                    icon: AppIcons.distance,
                    label: tr('KM rodados'),
                    value: '${kmHoje.toStringAsFixed(1)} km',
                  ),
                  MetricTile(
                    icon: AppIcons.time,
                    label: tr('Horas'),
                    value: horasHoje,
                  ),
                  MetricTile(
                    icon: AppIcons.fixedCost,
                    label: tr('Custo fixo diário'),
                    value: formatarMoeda(custoDiario),
                  ),
                ],
              ),
              SectionHeader(title: tr('Metas')),
              AppListGroup(
                children: [
                  _goalRow(
                    titulo: tr('Meta diária'),
                    meta: metaDiaria,
                    arrecadado: faturamentoHoje,
                    tr: tr,
                  ),
                  _goalRow(
                    titulo: tr('Meta semanal'),
                    meta: metaSemanal,
                    arrecadado: faturamentoSemana,
                    tr: tr,
                  ),
                  _goalRow(
                    titulo: tr('Meta mensal'),
                    meta: metaMensal,
                    arrecadado: faturamentoMes,
                    tr: tr,
                  ),
                ],
              ),
              SectionHeader(
                title: tr('Últimos 7 dias'),
                subtitle: tr('Lucro dos últimos 7 dias'),
              ),
              AppCard(
                child: ultimos7Dias.isEmpty
                    ? EmptyState(
                        compact: true,
                        icon: AppIcons.reports,
                        title: tr('Nenhum lançamento salvo ainda.'),
                        message: tr(
                          'Ainda não há lançamentos suficientes para mostrar o gráfico.',
                        ),
                      )
                    : AppBarChart(
                        bars: gerarSerieUltimos7Dias(),
                        formatValue: formatarMoeda,
                      ),
              ),
              SectionHeader(title: tr('Resumo mensal')),
              AppListGroup(
                children: [
                  AppListItem(
                    icon: AppIcons.revenue,
                    title: tr('Faturamento Mensal'),
                    value: formatarMoeda(faturamentoMes),
                  ),
                  AppListItem(
                    icon: AppIcons.expense,
                    title: tr('Despesas Mensais'),
                    value: formatarMoeda(despesasMes),
                  ),
                  AppListItem(
                    icon: lucroMes < 0 ? AppIcons.loss : AppIcons.profit,
                    title: tr('Lucro Mensal'),
                    value: formatarMoeda(lucroMes),
                    valueColor: lucroMes < 0
                        ? AppColors.loss
                        : AppColors.profit,
                    emphasized: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _custosFixos(tr),
            ],
    );
  }
}
