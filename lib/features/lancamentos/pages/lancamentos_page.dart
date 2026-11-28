import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/app_preferences.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/tab_reloadable.dart';
import '../../../core/utils/custos_fixos_helper.dart';
import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/lancamento_model.dart';

class LancamentosPage extends StatefulWidget {
  const LancamentosPage({super.key});

  @override
  State<LancamentosPage> createState() => _LancamentosPageState();
}

class _LancamentosPageState extends State<LancamentosPage>
    implements TabReloadable {
  final faturamentoController = TextEditingController();
  final kmInicialController = TextEditingController();
  final kmFinalController = TextEditingController();
  final corridasController = TextEditingController();
  final horasController = TextEditingController();
  final combustivelController = TextEditingController();
  final extrasController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double lucro = 0;
  double kmRodado = 0;
  double custoDiario = 0;
  double custoFixoAplicadoHoje = 0;
  bool tentouSalvar = false;
  bool existeLancamentoHoje = false;
  FormFeedbackType? feedbackType;
  String? feedbackTitle;
  String? feedbackMessage;
  LancamentoModel? lancamentoEmEdicao;

  List<LancamentoModel> historico = [];
  bool carregando = true;
  bool salvando = false;
  String buscaHistorico = '';
  int limiteHistorico = 10;
  final buscaController = TextEditingController();
  final scrollController = ScrollController();

  DateTime dataInicioUso = DateTime.now();

  @override
  void initState() {
    super.initState();
    carregarCustoDiario();
    carregarHistorico();
  }

  /// Custos fixos podem mudar no Perfil: recalcula a base ao voltar à aba.
  @override
  Future<void> reloadOnTabFocus() => carregarCustoDiario();

  void limparFeedback() {
    if (feedbackType == null) return;
    setState(() {
      feedbackType = null;
      feedbackTitle = null;
      feedbackMessage = null;
    });
  }

  Future<void> salvar() async {
    if (salvando) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => salvando = true);
    try {
      await calcular();
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  void mostrarFeedback({
    required FormFeedbackType type,
    required String title,
    required String message,
  }) {
    setState(() {
      feedbackType = type;
      feedbackTitle = title;
      feedbackMessage = message;
    });
  }

  double toDouble(String valor) {
    return FormValidators.parseDecimal(valor) ?? 0;
  }

  int toInt(String valor) {
    return FormValidators.parseInteger(valor) ?? 0;
  }

  double? toNullableDouble(String valor) {
    return FormValidators.parseDecimal(valor);
  }

  String formatarMoeda(double valor) {
    return CurrencyScope.of(context).format(valor);
  }

  String formatarData(String data) {
    final dataConvertida = DateTime.parse(data);
    final locale = AppLocalizations.dateLocaleOf(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final pattern = languageCode == 'en' ? 'MM/dd/yyyy' : 'dd/MM/yyyy';
    return DateFormat(pattern, locale).format(dataConvertida);
  }

  String get hojeFormatado => DateFormat('yyyy-MM-dd').format(DateTime.now());

  bool get editandoLancamento => lancamentoEmEdicao != null;

  bool get editandoOutroDia =>
      lancamentoEmEdicao != null && lancamentoEmEdicao!.data != hojeFormatado;

  Future<void> carregarCustoDiario() async {
    final prefs = await AppPreferences.load();
    final totalMensal = CustosFixosHelper.obterTotalMensalDosPrefs(prefs);

    final agora = DateTime.now();

    if (!mounted) return;

    setState(() {
      custoDiario = CustosFixosHelper.obterCustoDiario(agora, totalMensal);
    });
  }

  Future<void> carregarHistorico() async {
    final prefs = await AppPreferences.load();
    final dataInicioSalva = prefs.getString('userStartDate');

    dataInicioUso = DateTime.tryParse(dataInicioSalva ?? '') ?? DateTime.now();

    final listaString = prefs.getStringList('lancamentos') ?? [];

    final lista = listaString
        .map((item) => LancamentoModel.fromJson(jsonDecode(item)))
        .toList();

    lista.sort((a, b) => b.data.compareTo(a.data));

    if (!mounted) return;

    setState(() {
      carregando = false;
      historico = lista;
      existeLancamentoHoje = lista.any((item) => item.data == hojeFormatado);
    });
  }

  void preencherFormulario(LancamentoModel item) {
    final currency = CurrencyScope.of(context);
    faturamentoController.text = currency.maskedInput(item.faturamento);
    kmInicialController.text = item.kmInicial?.toStringAsFixed(1) ?? '';
    kmFinalController.text = item.kmFinal?.toStringAsFixed(1) ?? '';
    corridasController.text = item.corridas == 0
        ? ''
        : item.corridas.toString();
    horasController.text = item.horas;
    combustivelController.text = currency.maskedInput(item.combustivel);
    extrasController.text = currency.maskedInput(item.extras);

    setState(() {
      lancamentoEmEdicao = item;
      kmRodado = item.km;
      custoFixoAplicadoHoje = item.custoFixoAplicado;
      lucro = item.lucro;
      tentouSalvar = false;
    });
  }

  void limparFormulario({bool limparResumo = false}) {
    faturamentoController.clear();
    kmInicialController.clear();
    kmFinalController.clear();
    corridasController.clear();
    horasController.clear();
    combustivelController.clear();
    extrasController.clear();

    setState(() {
      lancamentoEmEdicao = null;
      tentouSalvar = false;
      if (limparResumo) {
        kmRodado = 0;
        custoFixoAplicadoHoje = 0;
        lucro = 0;
      }
    });
  }

  DateTime limparHora(DateTime data) {
    return DateTime(data.year, data.month, data.day);
  }

  DateTime? calcularDataInicialPendencia(List<LancamentoModel> lista) {
    final hoje = limparHora(DateTime.now());

    if (hoje.isBefore(limparHora(dataInicioUso))) {
      return null;
    }

    if (lista.isEmpty) {
      return limparHora(dataInicioUso);
    }

    final listaOrdenada = [...lista]..sort((a, b) => b.data.compareTo(a.data));

    final ultimoLancamento = limparHora(
      DateTime.parse(listaOrdenada.first.data),
    );
    final existeLancamentoHojeNaLista = ultimoLancamento == hoje;

    if (existeLancamentoHojeNaLista) {
      return hoje;
    }

    return ultimoLancamento.add(const Duration(days: 1));
  }

  Future<void> salvarLancamento({
    required String dataReferencia,
    required double custoFixoAplicado,
    required double lucroCalculado,
    required double kmCalculado,
    required bool parcial,
  }) async {
    final prefs = await AppPreferences.load();

    final faturamento = toDouble(faturamentoController.text);
    final kmInicial = toNullableDouble(kmInicialController.text);
    final kmFinal = toNullableDouble(kmFinalController.text);
    final combustivel = toDouble(combustivelController.text);
    final extras = toDouble(extrasController.text);
    final corridas = toInt(corridasController.text);
    final horas = horasController.text.trim();

    final listaString = prefs.getStringList('lancamentos') ?? [];

    final lista = listaString
        .map((item) => LancamentoModel.fromJson(jsonDecode(item)))
        .toList();

    final lancamento = LancamentoModel(
      data: dataReferencia,
      faturamento: faturamento,
      km: kmCalculado,
      kmInicial: kmInicial,
      kmFinal: kmFinal,
      combustivel: combustivel,
      extras: extras,
      lucro: lucroCalculado,
      corridas: corridas,
      horas: horas,
      custoFixoAplicado: custoFixoAplicado,
      parcial: parcial,
    );

    final indexExistente = lista.indexWhere(
      (item) => item.data == lancamento.data,
    );

    if (indexExistente >= 0) {
      lista[indexExistente] = lancamento;
    } else {
      lista.add(lancamento);
    }

    final novaLista = lista.map((item) => jsonEncode(item.toJson())).toList();

    await prefs.setStringList('lancamentos', novaLista);
  }

  Future<void> calcular() async {
    final tr = AppLocalizations.of(context).text;

    setState(() {
      tentouSalvar = true;
    });

    if (!_formKey.currentState!.validate()) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Existem dados para revisar'),
        message: tr(
          'Confira os campos destacados. Corrija os formatos inválidos antes de salvar.',
        ),
      );
      return;
    }

    final prefs = await AppPreferences.load();
    final listaString = prefs.getStringList('lancamentos') ?? [];

    final lista = listaString
        .map((item) => LancamentoModel.fromJson(jsonDecode(item)))
        .toList();
    final totalMensalCustosFixos = CustosFixosHelper.obterTotalMensalDosPrefs(
      prefs,
    );

    final faturamento = toDouble(faturamentoController.text);
    final kmInicial = toNullableDouble(kmInicialController.text);
    final kmFinal = toNullableDouble(kmFinalController.text);
    final corridas = toInt(corridasController.text);
    final horasInformadas = horasController.text.trim();
    final minutosTrabalhados =
        FormValidators.parseDurationInMinutes(horasInformadas) ?? 0;
    final combustivel = toDouble(combustivelController.text);
    final extras = toDouble(extrasController.text);

    final salvandoParcial = podeSalvarSomenteKmInicial(
      kmInicial: kmInicial,
      kmFinal: kmFinal,
      faturamento: faturamento,
      corridas: corridas,
      horas: horasInformadas,
      combustivel: combustivel,
      extras: extras,
    );

    final km = kmInicial != null && kmFinal != null ? kmFinal - kmInicial : 0.0;

    final erroIncoerencia = salvandoParcial
        ? null
        : validarCoerenciaLancamento(
            faturamento: faturamento,
            kmInicialInformado: kmInicial != null,
            kmFinalInformado: kmFinal != null,
            kmRodado: km,
            corridas: corridas,
            minutosTrabalhados: minutosTrabalhados,
            combustivel: combustivel,
            extras: extras,
          );

    if (erroIncoerencia != null) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Dados incoerentes no lançamento'),
        message: erroIncoerencia,
      );
      return;
    }

    final dataInicialPendencia = calcularDataInicialPendencia(lista);
    final hoje = limparHora(DateTime.now());
    final custoFixoAplicado = salvandoParcial
        ? 0.0
        : editandoOutroDia
        ? (lancamentoEmEdicao?.custoFixoAplicado ?? 0)
        : dataInicialPendencia == null
        ? 0.0
        : CustosFixosHelper.obterCustoAcumuladoNoPeriodo(
            inicio: dataInicialPendencia,
            fim: hoje,
            totalMensal: totalMensalCustosFixos,
          );
    final resultado = salvandoParcial
        ? 0.0
        : faturamento - (custoFixoAplicado + combustivel + extras);
    final dataReferencia = lancamentoEmEdicao?.data ?? hojeFormatado;

    setState(() {
      kmRodado = km;
      custoFixoAplicadoHoje = custoFixoAplicado;
      lucro = resultado;
    });

    await salvarLancamento(
      dataReferencia: dataReferencia,
      custoFixoAplicado: custoFixoAplicado,
      lucroCalculado: resultado,
      kmCalculado: km,
      parcial: salvandoParcial,
    );
    await carregarHistorico();

    if (!mounted) return;

    final mensagemFeedback = salvandoParcial
        ? tr(
            'O KM inicial de {date} foi registrado. Você pode voltar depois para completar o restante do dia.',
            params: {'date': formatarData(dataReferencia)},
          )
        : editandoOutroDia
        ? tr(
            'O lançamento de {date} foi atualizado.',
            params: {'date': formatarData(dataReferencia)},
          )
        : tr(
            'O resultado de hoje foi registrado. Custo fixo aplicado: {value}.',
            params: {'value': formatarMoeda(custoFixoAplicadoHoje)},
          );

    limparFeedback();
    AppToast.show(context, message: mensagemFeedback);

    if (editandoOutroDia) {
      limparFormulario();
    }
  }

  Future<bool> pedirConfirmacaoExclusao(LancamentoModel item) {
    final tr = AppLocalizations.of(context).text;

    return showAppConfirmDialog(
      context: context,
      title: tr('Excluir lançamento'),
      message: tr(
        'Deseja excluir o lançamento de {date}? Você poderá desfazer logo em seguida.',
        params: {'date': formatarData(item.data)},
      ),
      confirmLabel: tr('Excluir'),
      cancelLabel: tr('Cancelar'),
      destructive: true,
    );
  }

  Future<void> confirmarExclusao(LancamentoModel item) async {
    final confirmar = await pedirConfirmacaoExclusao(item);
    if (!confirmar || !mounted) return;
    await excluirLancamento(item);
  }

  /// Remove o lançamento e oferece "Desfazer" no toast.
  Future<void> excluirLancamento(LancamentoModel item) async {
    final tr = AppLocalizations.of(context).text;

    // Some da lista na hora (necessário para o Dismissible).
    setState(() {
      historico = historico.where((r) => r.data != item.data).toList();
      existeLancamentoHoje = historico.any((r) => r.data == hojeFormatado);
    });

    final prefs = await AppPreferences.load();
    final listaString = prefs.getStringList('lancamentos') ?? [];

    final lista = listaString
        .map((registro) => LancamentoModel.fromJson(jsonDecode(registro)))
        .where((registro) => registro.data != item.data)
        .toList();

    await prefs.setStringList(
      'lancamentos',
      lista.map((registro) => jsonEncode(registro.toJson())).toList(),
    );

    if (!mounted) return;

    if (lancamentoEmEdicao?.data == item.data) {
      limparFormulario(limparResumo: true);
    }

    await carregarHistorico();

    if (!mounted) return;

    limparFeedback();
    AppToast.show(
      context,
      message: tr(
        'O lançamento de {date} foi removido do histórico.',
        params: {'date': formatarData(item.data)},
      ),
      actionLabel: tr('Desfazer'),
      onAction: () => restaurarLancamento(item),
    );
  }

  Future<void> restaurarLancamento(LancamentoModel item) async {
    final prefs = await AppPreferences.load();
    final listaString = prefs.getStringList('lancamentos') ?? [];
    final lista = listaString
        .map((registro) => LancamentoModel.fromJson(jsonDecode(registro)))
        .toList();

    if (!lista.any((registro) => registro.data == item.data)) {
      lista.add(item);
      await prefs.setStringList(
        'lancamentos',
        lista.map((registro) => jsonEncode(registro.toJson())).toList(),
      );
    }

    await carregarHistorico();
    if (!mounted) return;

    final tr = AppLocalizations.of(context).text;
    AppToast.show(
      context,
      message: tr(
        'Lançamento de {date} restaurado.',
        params: {'date': formatarData(item.data)},
      ),
    );
  }

  bool possuiTexto(String value) {
    return value.trim().isNotEmpty;
  }

  bool podeSalvarSomenteKmInicial({
    required double? kmInicial,
    required double? kmFinal,
    required double faturamento,
    required int corridas,
    required String horas,
    required double combustivel,
    required double extras,
  }) {
    return kmInicial != null &&
        kmFinal == null &&
        faturamento == 0 &&
        corridas == 0 &&
        horas.isEmpty &&
        combustivel == 0 &&
        extras == 0;
  }

  String? validarMoedaOpcional(String? value) {
    return FormValidators.validateNonNegativeNumber(
      value,
      translate: AppLocalizations.of(context).text,
    );
  }

  String? validarNumeroOpcional(String? value) {
    return FormValidators.validateNonNegativeNumber(
      value,
      translate: AppLocalizations.of(context).text,
    );
  }

  String? validarInteiroOpcional(String? value) {
    return FormValidators.validateNonNegativeInteger(
      value,
      translate: AppLocalizations.of(context).text,
    );
  }

  String? validarKmFinal(String? value) {
    final tr = AppLocalizations.of(context).text;
    final erroBase = validarNumeroOpcional(value);
    if (erroBase != null) return erroBase;

    final texto = value?.trim() ?? '';
    if (texto.isEmpty) return null;

    final kmInicial = toNullableDouble(kmInicialController.text);
    if (kmInicial == null) {
      return tr('Informe o KM inicial antes do KM final.');
    }

    final kmFinal = toDouble(texto);

    if (kmFinal < kmInicial) {
      return tr('O KM final não pode ser menor que o KM inicial.');
    }

    return null;
  }

  String? validarHoras(String? value) {
    final texto = value?.trim() ?? '';
    if (texto.isEmpty) {
      return null;
    }
    return FormValidators.validateDuration(
      value,
      translate: AppLocalizations.of(context).text,
    );
  }

  String? validarCoerenciaLancamento({
    required double faturamento,
    required bool kmInicialInformado,
    required bool kmFinalInformado,
    required double kmRodado,
    required int corridas,
    required int minutosTrabalhados,
    required double combustivel,
    required double extras,
  }) {
    final tr = AppLocalizations.of(context).text;
    final houveAtividade =
        faturamento > 0 ||
        corridas > 0 ||
        kmRodado > 0 ||
        combustivel > 0 ||
        extras > 0 ||
        minutosTrabalhados > 0;

    if (!houveAtividade) {
      if (kmInicialInformado && !kmFinalInformado) {
        return tr(
          'Preencha o restante do dia ou salve apenas o KM inicial sem informar outros campos.',
        );
      }
      return tr(
        'Informe o KM inicial do dia ou registre uma movimentação válida antes de salvar.',
      );
    }
    if (kmFinalInformado && !kmInicialInformado) {
      return tr('Informe o KM inicial antes de salvar o KM final.');
    }
    if (faturamento > 0 && corridas == 0) {
      return tr('Se houve faturamento no dia, informe ao menos uma corrida.');
    }
    if (corridas > 0 && faturamento == 0) {
      return tr(
        'Corridas registradas precisam ter faturamento correspondente.',
      );
    }
    if (corridas > 0 && kmRodado == 0) {
      return tr('Se houve corridas, o KM rodado precisa ser maior que zero.');
    }
    if (houveAtividade && minutosTrabalhados == 0) {
      return tr(
        'Se houve movimentação no dia, informe um tempo trabalhado maior que 00:00.',
      );
    }
    return null;
  }

  Widget campoTexto({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = const TextInputType.numberWithOptions(
      decimal: true,
    ),
    String? prefixText,
    String? helperText,
    List<TextInputFormatter>? inputFormatters,
    double bottomSpacing = AppSpacing.md,
  }) {
    return AppTextField(
      label: label,
      hint: hint,
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      prefixText: prefixText,
      helperText: helperText,
      inputFormatters: inputFormatters,
      bottomSpacing: bottomSpacing,
      autovalidateMode: tentouSalvar
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
    );
  }

  void iniciarEdicao(LancamentoModel item) {
    final tr = AppLocalizations.of(context).text;
    final temDetalheKm = item.kmInicial != null && item.kmFinal != null;

    preencherFormulario(item);
    mostrarFeedback(
      type: FormFeedbackType.info,
      title: tr('Modo de edição'),
      message: temDetalheKm
          ? tr(
              'Você está editando o lançamento de {date}. Salve novamente para aplicar as alterações.',
              params: {'date': formatarData(item.data)},
            )
          : tr(
              'Você está editando o lançamento de {date}. Revise os campos de KM antes de salvar, porque registros antigos não guardavam o odômetro inicial e final.',
              params: {'date': formatarData(item.data)},
            ),
    );

    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.curve,
      );
    }
  }

  Future<void> abrirDetalhes(LancamentoModel item) async {
    final tr = AppLocalizations.of(context).text;
    final positivo = item.lucro >= 0;
    final temDetalheKm = item.kmInicial != null && item.kmFinal != null;

    final acao = await showAppBottomSheet<String>(
      context: context,
      title: formatarData(item.data),
      builder: (sheetContext) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.parcial)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  tr('Registro parcial salvo com o KM inicial.'),
                  style: AppTypography.callout.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ),
            AppListGroup(
              children: [
                AppListItem(
                  title: tr('Faturamento'),
                  value: formatarMoeda(item.faturamento),
                ),
                AppListItem(
                  title: tr('KM rodados'),
                  subtitle: temDetalheKm
                      ? tr(
                          'Odômetro: {start} até {end}',
                          params: {
                            'start': item.kmInicial!.toStringAsFixed(1),
                            'end': item.kmFinal!.toStringAsFixed(1),
                          },
                        )
                      : null,
                  value: '${item.km.toStringAsFixed(1)} km',
                ),
                AppListItem(
                  title: tr('Corridas'),
                  value: item.corridas.toString(),
                ),
                AppListItem(
                  title: tr('Tempo trabalhado'),
                  value: item.horas.isEmpty ? '--:--' : item.horas,
                ),
                AppListItem(
                  title: tr('Combustível gasto no dia'),
                  value: formatarMoeda(item.combustivel),
                ),
                AppListItem(
                  title: tr('Despesas extras do dia'),
                  value: formatarMoeda(item.extras),
                ),
                AppListItem(
                  title: tr('Custo fixo aplicado'),
                  value: formatarMoeda(item.custoFixoAplicado),
                ),
                AppListItem(
                  title: positivo ? tr('Lucro do dia') : tr('Prejuízo do dia'),
                  value: formatarMoeda(item.lucro),
                  valueColor: positivo ? AppColors.profit : AppColors.loss,
                  emphasized: true,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: tr('Excluir'),
                    icon: AppIcons.delete,
                    variant: AppButtonVariant.destructive,
                    onPressed: () => Navigator.of(sheetContext).pop('excluir'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: tr('Editar'),
                    icon: AppIcons.edit,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(sheetContext).pop('editar'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (acao == 'editar') iniciarEdicao(item);
    if (acao == 'excluir') await confirmarExclusao(item);
  }

  Widget itemHistorico(LancamentoModel item) {
    final tr = AppLocalizations.of(context).text;
    final positivo = item.lucro >= 0;
    final resumo = [
      formatarMoeda(item.faturamento),
      '${item.corridas} ${tr('Corridas').toLowerCase()}',
      '${item.km.toStringAsFixed(0)} km',
    ].join('  ·  ');

    final linha = AppListItem(
      title: formatarData(item.data),
      subtitle: item.parcial
          ? tr('Registro parcial salvo com o KM inicial.')
          : resumo,
      trailing: Text(
        formatarMoeda(item.lucro),
        style: AppTypography.bodyStrong.copyWith(
          color: item.parcial
              ? AppColors.textTertiary
              : positivo
              ? AppColors.profit
              : AppColors.loss,
        ),
      ),
      onTap: () => abrirDetalhes(item),
    );

    return Dismissible(
      key: ValueKey('lancamento-${item.data}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => pedirConfirmacaoExclusao(item),
      onDismissed: (_) => excluirLancamento(item),
      background: ColoredBox(
        color: AppColors.error,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr('Excluir'),
                  style: AppTypography.bodyStrong.copyWith(
                    color: AppColors.isDark
                        ? AppColors.background
                        : Colors.white,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  AppIcons.delete,
                  size: 20,
                  color: AppColors.isDark ? AppColors.background : Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
      child: linha,
    );
  }

  List<LancamentoModel> get historicoFiltrado {
    final termo = buscaHistorico.trim().toLowerCase();
    if (termo.isEmpty) return historico;
    return historico
        .where((item) => formatarData(item.data).toLowerCase().contains(termo))
        .toList();
  }

  List<Widget> secaoHistorico(Translate tr) {
    final filtrados = historicoFiltrado;
    final visiveis = filtrados.take(limiteHistorico).toList();

    return [
      SectionHeader(
        title: tr('Histórico de lançamentos'),
        subtitle: historico.isEmpty
            ? null
            : tr(
                'Toque para ver detalhes. Deslize para a esquerda para excluir.',
              ),
      ),
      if (historico.length > 5) ...[
        AppSearchBar(
          controller: buscaController,
          hint: tr('Buscar por data'),
          onChanged: (value) => setState(() {
            buscaHistorico = value;
            limiteHistorico = 10;
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
      if (historico.isEmpty)
        AppCard(
          variant: AppCardVariant.outlined,
          child: EmptyState(
            compact: true,
            icon: AppIcons.history,
            title: tr('Nenhum lançamento salvo ainda.'),
          ),
        )
      else if (filtrados.isEmpty)
        AppCard(
          variant: AppCardVariant.outlined,
          child: EmptyState(
            compact: true,
            icon: AppIcons.search,
            title: tr('Nenhum resultado para essa busca.'),
          ),
        )
      else
        AppListGroup(children: visiveis.map(itemHistorico).toList()),
      if (filtrados.length > visiveis.length) ...[
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: tr('Mostrar mais'),
          variant: AppButtonVariant.ghost,
          onPressed: () => setState(() => limiteHistorico += 10),
        ),
      ],
    ];
  }

  @override
  void dispose() {
    faturamentoController.dispose();
    kmInicialController.dispose();
    kmFinalController.dispose();
    corridasController.dispose();
    horasController.dispose();
    combustivelController.dispose();
    extrasController.dispose();
    buscaController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final bool lucroPositivo = lucro >= 0;
    final currency = CurrencyScope.of(context);
    final acaoPrincipal = editandoLancamento
        ? tr(
            'Salvar alterações de {date}',
            params: {'date': formatarData(lancamentoEmEdicao!.data)},
          )
        : existeLancamentoHoje
        ? tr('Atualizar lançamento de hoje')
        : tr('Salvar lançamento de hoje');
    final subtituloFormulario = editandoOutroDia
        ? tr(
            'Ajuste um lançamento antigo sem perder a data original do registro.',
          )
        : tr(
            'Preencha os dados do turno para salvar o desempenho do dia com mais contexto.',
          );
    final autovalidate = tentouSalvar
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;

    return ScreenContainer(
      title: editandoLancamento ? tr('Editar lançamento') : tr('Lançamentos'),
      subtitle: editandoLancamento
          ? tr(
              'Editando: {date}',
              params: {'date': formatarData(lancamentoEmEdicao!.data)},
            )
          : null,
      trailing: editandoLancamento
          ? AppButton(
              label: tr('Cancelar edição'),
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              expand: false,
              onPressed: () {
                limparFormulario(limparResumo: true);
                limparFeedback();
              },
            )
          : null,
      scrollController: scrollController,
      onRefresh: carregarHistorico,
      children: [
        if (feedbackType != null &&
            feedbackTitle != null &&
            feedbackMessage != null)
          FormFeedbackBanner(
            title: feedbackTitle!,
            message: feedbackMessage!,
            type: feedbackType!,
          ),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(subtituloFormulario, style: AppTypography.callout),
              const SizedBox(height: AppSpacing.lg),
              campoTexto(
                label: tr('Faturamento bruto do dia'),
                hint: currency.inputExample(400),
                controller: faturamentoController,
                prefixText: currency.inputPrefix,
                keyboardType: TextInputType.number,
                inputFormatters: currency.moneyFormatters,
                helperText: tr(
                  'Valor total recebido antes de descontar custos.',
                ),
                validator: validarMoedaOpcional,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: campoTexto(
                      label: tr('Corridas'),
                      hint: tr('Ex.: 15'),
                      controller: corridasController,
                      keyboardType: TextInputType.number,
                      validator: validarInteiroOpcional,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: campoTexto(
                      label: tr('Tempo trabalhado'),
                      hint: tr('Ex.: 08:30'),
                      controller: horasController,
                      keyboardType: TextInputType.datetime,
                      validator: validarHoras,
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: campoTexto(
                      label: tr('KM inicial do veículo'),
                      hint: tr('Ex.: 45.000'),
                      controller: kmInicialController,
                      validator: validarNumeroOpcional,
                      bottomSpacing: AppSpacing.xs,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(
                      label: tr('KM final do veículo'),
                      hint: tr('Ex.: 45.120'),
                      controller: kmFinalController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: validarKmFinal,
                      autovalidateMode: autovalidate,
                      bottomSpacing: AppSpacing.xs,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  tr(
                    'Você pode salvar só este campo no início do dia e completar o restante depois.',
                  ),
                  style: AppTypography.caption,
                ),
              ),
              campoTexto(
                label: tr('Combustível gasto no dia'),
                hint: currency.inputExample(120.5),
                controller: combustivelController,
                prefixText: currency.inputPrefix,
                keyboardType: TextInputType.number,
                inputFormatters: currency.moneyFormatters,
                helperText: tr('Some os abastecimentos do período.'),
                validator: validarMoedaOpcional,
              ),
              campoTexto(
                label: tr('Despesas extras do dia'),
                hint: currency.inputExample(15),
                controller: extrasController,
                prefixText: currency.inputPrefix,
                keyboardType: TextInputType.number,
                inputFormatters: currency.moneyFormatters,
                helperText: tr(
                  'Inclua pedágio, lavagem ou outras despesas variáveis.',
                ),
                validator: validarMoedaOpcional,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: acaoPrincipal,
                loading: salvando,
                onPressed: salvar,
              ),
            ],
          ),
        ),
        SectionHeader(
          title: tr('Resumo calculado'),
          subtitle: tr(
            'Depois de salvar, você vê imediatamente o impacto no lucro do dia.',
          ),
        ),
        AppListGroup(
          children: [
            AppListItem(
              icon: AppIcons.fixedCost,
              title: tr('Custo fixo diário base'),
              value: formatarMoeda(custoDiario),
            ),
            AppListItem(
              icon: AppIcons.wallet,
              title: tr('Custo fixo aplicado'),
              value: formatarMoeda(custoFixoAplicadoHoje),
            ),
            AppListItem(
              icon: AppIcons.distance,
              title: tr('KM rodado no dia'),
              value: '${kmRodado.toStringAsFixed(1)} km',
            ),
            AppListItem(
              icon: lucroPositivo ? AppIcons.profit : AppIcons.loss,
              title: lucroPositivo ? tr('Lucro do dia') : tr('Prejuízo do dia'),
              value: formatarMoeda(lucro),
              valueColor: lucroPositivo ? AppColors.profit : AppColors.loss,
              emphasized: true,
            ),
          ],
        ),
        if (carregando) ...[
          const SizedBox(height: AppSpacing.xl),
          const Skeleton(height: 180, radius: AppRadius.lg),
        ] else
          ...secaoHistorico(tr),
      ],
    );
  }
}
