import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/app_preferences.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/tab_reloadable.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/lancamento_model.dart';

class RelatoriosPage extends StatefulWidget {
  const RelatoriosPage({super.key});

  @override
  State<RelatoriosPage> createState() => _RelatoriosPageState();
}

class _RelatoriosPageState extends State<RelatoriosPage>
    implements TabReloadable {
  bool carregando = true;

  String filtroSelecionado = 'dia';

  DateTime dataSelecionada = DateTime.now();
  DateTime mesSelecionado = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime semanaSelecionada = DateTime.now();

  List<LancamentoModel> todosLancamentos = [];
  List<LancamentoModel> lancamentosFiltrados = [];

  double faturamento = 0;
  double despesasTotais = 0;
  double lucroLiquido = 0;
  double mediaPorDia = 0;
  double kmRodados = 0;
  double combustivel = 0;
  double porHora = 0;
  int diasTrabalhados = 0;
  String horasTotalFormatada = '00:00';

  @override
  void initState() {
    super.initState();
    carregarRelatorio();
  }

  @override
  Future<void> reloadOnTabFocus() => carregarRelatorio();

  double toDouble(String valor) {
    if (valor.isEmpty) return 0;
    return double.tryParse(valor.replaceAll(',', '.')) ?? 0;
  }

  String formatarMoeda(double valor) {
    return CurrencyScope.of(context).format(valor);
  }

  String formatarData(DateTime data) {
    final locale = AppLocalizations.dateLocaleOf(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final pattern = languageCode == 'en' ? 'MM/dd/yyyy' : 'dd/MM/yyyy';
    return DateFormat(pattern, locale).format(data);
  }

  String formatarMesAno(DateTime data) {
    final locale = AppLocalizations.dateLocaleOf(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final pattern = languageCode == 'en' ? 'MMMM yyyy' : "MMMM 'de' yyyy";
    return DateFormat(pattern, locale).format(data);
  }

  String formatarDataCurta(DateTime data) {
    final locale = AppLocalizations.dateLocaleOf(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final pattern = languageCode == 'en' ? 'MM/dd' : 'dd/MM';
    return DateFormat(pattern, locale).format(data);
  }

  String formatarHoras(double horasDecimais) {
    final totalMinutos = (horasDecimais * 60).round();
    final horas = totalMinutos ~/ 60;
    final minutos = totalMinutos % 60;
    return '${horas.toString().padLeft(2, '0')}:${minutos.toString().padLeft(2, '0')}';
  }

  double converterHoraTextoParaDecimal(String valor) {
    if (valor.trim().isEmpty) return 0;

    if (valor.contains(':')) {
      final partes = valor.split(':');
      if (partes.length == 2) {
        final horas = int.tryParse(partes[0]) ?? 0;
        final minutos = int.tryParse(partes[1]) ?? 0;
        return horas + (minutos / 60);
      }
    }

    return double.tryParse(valor.replaceAll(',', '.')) ?? 0;
  }

  Future<void> carregarRelatorio() async {
    final prefs = await AppPreferences.load();

    final listaString = prefs.getStringList('lancamentos') ?? [];
    final lista = listaString
        .map((item) => LancamentoModel.fromJson(jsonDecode(item)))
        .toList();

    lista.sort((a, b) => a.data.compareTo(b.data));

    if (!mounted) return;

    todosLancamentos = lista;
    carregando = false;

    aplicarFiltro();
  }

  void aplicarFiltro() {
    List<LancamentoModel> filtrados = [];

    if (filtroSelecionado == 'dia') {
      filtrados = todosLancamentos.where((item) {
        final data = DateTime.parse(item.data);
        return data.year == dataSelecionada.year &&
            data.month == dataSelecionada.month &&
            data.day == dataSelecionada.day;
      }).toList();
    }

    if (filtroSelecionado == 'semana') {
      final inicioSemana = semanaSelecionada.subtract(
        Duration(days: semanaSelecionada.weekday - 1),
      );
      final fimSemana = inicioSemana.add(const Duration(days: 6));

      filtrados = todosLancamentos.where((item) {
        final data = DateTime.parse(item.data);
        final dataLimpa = DateTime(data.year, data.month, data.day);
        return !dataLimpa.isBefore(
              DateTime(inicioSemana.year, inicioSemana.month, inicioSemana.day),
            ) &&
            !dataLimpa.isAfter(
              DateTime(fimSemana.year, fimSemana.month, fimSemana.day),
            );
      }).toList();
    }

    if (filtroSelecionado == 'mes') {
      filtrados = todosLancamentos.where((item) {
        final data = DateTime.parse(item.data);
        return data.year == mesSelecionado.year &&
            data.month == mesSelecionado.month;
      }).toList();
    }

    double somaFaturamento = 0;
    double somaDespesas = 0;
    double somaLucro = 0;
    double somaKm = 0;
    double somaCombustivel = 0;
    double somaHoras = 0;

    for (final item in filtrados) {
      somaFaturamento += item.faturamento;
      somaDespesas += item.custoFixoAplicado + item.combustivel + item.extras;
      somaLucro += item.lucro;
      somaKm += item.km;
      somaCombustivel += item.combustivel;
      somaHoras += converterHoraTextoParaDecimal(item.horas);
    }

    final int dias = filtrados.length;
    final double media = dias > 0 ? somaFaturamento / dias : 0.0;
    final double ganhoPorHora = somaHoras > 0 ? somaLucro / somaHoras : 0.0;

    setState(() {
      lancamentosFiltrados = filtrados;
      faturamento = somaFaturamento;
      despesasTotais = somaDespesas;
      lucroLiquido = somaLucro;
      mediaPorDia = media;
      kmRodados = somaKm;
      combustivel = somaCombustivel;
      porHora = ganhoPorHora;
      diasTrabalhados = dias;
      horasTotalFormatada = formatarHoras(somaHoras);
    });
  }

  String capitalizar(String texto) {
    if (texto.isEmpty) return texto;
    return '${texto[0].toUpperCase()}${texto.substring(1)}';
  }

  DateTime inicioDaSemana(DateTime data) =>
      data.subtract(Duration(days: data.weekday - 1));

  String rotuloPeriodo() {
    switch (filtroSelecionado) {
      case 'semana':
        final inicio = inicioDaSemana(semanaSelecionada);
        final fim = inicio.add(const Duration(days: 6));
        return '${formatarDataCurta(inicio)} – ${formatarDataCurta(fim)}';
      case 'mes':
        return capitalizar(formatarMesAno(mesSelecionado));
      default:
        return formatarData(dataSelecionada);
    }
  }

  void deslocarPeriodo(int direcao) {
    setState(() {
      switch (filtroSelecionado) {
        case 'semana':
          semanaSelecionada = semanaSelecionada.add(
            Duration(days: 7 * direcao),
          );
        case 'mes':
          mesSelecionado = DateTime(
            mesSelecionado.year,
            mesSelecionado.month + direcao,
          );
        default:
          dataSelecionada = dataSelecionada.add(Duration(days: direcao));
      }
    });
    aplicarFiltro();
  }

  Future<void> escolherPeriodo() async {
    final inicial = switch (filtroSelecionado) {
      'semana' => semanaSelecionada,
      'mes' => mesSelecionado,
      _ => dataSelecionada,
    };

    final data = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2025),
      lastDate: DateTime(2100),
      initialDatePickerMode: filtroSelecionado == 'mes'
          ? DatePickerMode.year
          : DatePickerMode.day,
    );

    if (data == null || !mounted) return;

    setState(() {
      switch (filtroSelecionado) {
        case 'semana':
          semanaSelecionada = data;
        case 'mes':
          mesSelecionado = DateTime(data.year, data.month);
        default:
          dataSelecionada = data;
      }
    });
    aplicarFiltro();
  }

  Widget seletorPeriodo(Translate tr) {
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.chevronLeft,
          semanticLabel: tr('Período anterior'),
          onPressed: () => deslocarPeriodo(-1),
        ),
        Expanded(
          child: AppPressable(
            onTap: escolherPeriodo,
            haptic: AppHaptic.selection,
            semanticLabel: '${tr('Selecionar período')}: ${rotuloPeriodo()}',
            excludeChildSemantics: true,
            child: SizedBox(
              height: AppSpacing.minTouchTarget,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    AppIcons.calendar,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      rotuloPeriodo(),
                      style: AppTypography.bodyStrong,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AppIconButton(
          icon: AppIcons.chevronRight,
          semanticLabel: tr('Próximo período'),
          onPressed: () => deslocarPeriodo(1),
        ),
      ],
    );
  }

  List<ChartBar> serieLucroAcumulado() {
    final listaOrdenada = [...lancamentosFiltrados]
      ..sort((a, b) => a.data.compareTo(b.data));

    double acumulado = 0;
    return listaOrdenada.map((item) {
      acumulado += item.lucro;
      final data = DateTime.parse(item.data);
      return ChartBar(
        label: formatarDataCurta(data),
        detail: formatarData(data),
        value: acumulado,
      );
    }).toList();
  }

  Map<int, double> lucroPorDiaDoMes() {
    final mapa = <int, double>{};
    for (final item in lancamentosFiltrados) {
      if (item.parcial) continue;
      final data = DateTime.parse(item.data);
      mapa[data.day] = (mapa[data.day] ?? 0) + item.lucro;
    }
    return mapa;
  }

  List<String> rotulosDiasDaSemana() {
    final locale = AppLocalizations.dateLocaleOf(context);
    // 2024-01-01 foi uma segunda-feira.
    return List.generate(7, (i) {
      final dia = DateTime(2024, 1, 1 + i);
      return DateFormat('EEEEE', locale).format(dia).toUpperCase();
    });
  }

  String rotuloDiaCompleto(DateTime data) {
    final locale = AppLocalizations.dateLocaleOf(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final pattern = languageCode == 'en' ? 'MMMM d' : "d 'de' MMMM";
    return DateFormat(pattern, locale).format(data);
  }

  void abrirDia(DateTime data) {
    setState(() {
      filtroSelecionado = 'dia';
      dataSelecionada = data;
    });
    aplicarFiltro();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final negativo = lucroLiquido < 0;

    return ScreenContainer(
      title: tr('Relatórios'),
      subtitle: tr('Acompanhe seu desempenho'),
      onRefresh: carregarRelatorio,
      children: [
        AppSegmentedControl<String>(
          value: filtroSelecionado,
          segments: [
            AppSegment(value: 'dia', label: tr('Dia')),
            AppSegment(value: 'semana', label: tr('Semana')),
            AppSegment(value: 'mes', label: tr('Mês')),
          ],
          onChanged: (valor) {
            setState(() => filtroSelecionado = valor);
            aplicarFiltro();
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        seletorPeriodo(tr),
        const SizedBox(height: AppSpacing.md),
        if (carregando)
          const ScreenSkeleton()
        else ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Lucro líquido'), style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AnimatedNumber(
                      value: lucroLiquido,
                      format: formatarMoeda,
                      style: AppTypography.display.copyWith(
                        color: negativo
                            ? AppColors.loss
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${tr('Dias trabalhados')}: $diasTrabalhados',
                    style: AppTypography.callout,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          BentoGrid(
            children: [
              MetricTile(
                icon: AppIcons.revenue,
                label: tr('Faturamento'),
                value: formatarMoeda(faturamento),
                numericValue: faturamento,
                format: formatarMoeda,
              ),
              MetricTile(
                icon: AppIcons.expense,
                label: tr('Despesas totais'),
                value: formatarMoeda(despesasTotais),
                numericValue: despesasTotais,
                format: formatarMoeda,
              ),
              MetricTile(
                icon: AppIcons.calendar,
                label: tr('Média por dia'),
                value: formatarMoeda(mediaPorDia),
                numericValue: mediaPorDia,
                format: formatarMoeda,
              ),
              MetricTile(
                icon: AppIcons.time,
                label: tr('Por hora'),
                value: formatarMoeda(porHora),
                numericValue: porHora,
                format: formatarMoeda,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppListGroup(
            children: [
              AppListItem(
                icon: AppIcons.distance,
                title: tr('KM rodados'),
                value: '${kmRodados.toStringAsFixed(1)} km',
              ),
              AppListItem(
                icon: AppIcons.time,
                title: tr('Horas'),
                value: horasTotalFormatada,
              ),
              AppListItem(
                icon: AppIcons.fuel,
                title: tr('Combustível'),
                value: formatarMoeda(combustivel),
              ),
            ],
          ),
          if (filtroSelecionado == 'mes') ...[
            SectionHeader(
              title: tr('Calendário de lucro'),
              subtitle: tr('Toque em um dia para ver os detalhes.'),
            ),
            AppCard(
              child: ProfitCalendar(
                month: mesSelecionado,
                values: lucroPorDiaDoMes(),
                weekdayLabels: rotulosDiasDaSemana(),
                formatValue: formatarMoeda,
                dayLabel: rotuloDiaCompleto,
                onDayTap: abrirDia,
                lessLabel: tr('Menos'),
                moreLabel: tr('Mais'),
              ),
            ),
          ],
          if (filtroSelecionado != 'dia') ...[
            SectionHeader(title: tr('Lucro acumulado')),
            AppCard(
              child: lancamentosFiltrados.isEmpty
                  ? EmptyState(
                      compact: true,
                      icon: AppIcons.reports,
                      title: tr(
                        'Ainda não há dados suficientes para o gráfico.',
                      ),
                    )
                  : AppBarChart(
                      bars: serieLucroAcumulado(),
                      formatValue: formatarMoeda,
                    ),
            ),
          ],
        ],
      ],
    );
  }
}
