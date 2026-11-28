import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/app_preferences.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/custos_fixos_helper.dart';
import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/widgets.dart';

class CustosFixosPage extends StatefulWidget {
  const CustosFixosPage({super.key});

  @override
  State<CustosFixosPage> createState() => _CustosFixosPageState();
}

class _CustosFixosPageState extends State<CustosFixosPage> {
  final TextEditingController parcelaController = TextEditingController();
  final TextEditingController seguroController = TextEditingController();
  final TextEditingController ipvaController = TextEditingController();
  final TextEditingController manutencaoController = TextEditingController();
  final TextEditingController outrosController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double totalMensal = 0;
  double custoDiario = 0;
  int diasDoMes = 30;
  bool tentouSalvar = false;
  bool possuiCustosSalvos = false;
  FormFeedbackType? feedbackType;
  String? feedbackTitle;
  String? feedbackMessage;

  @override
  void initState() {
    super.initState();
    calcularDiasDoMes();
    carregarDados();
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

  void calcularDiasDoMes() {
    final agora = DateTime.now();
    final ultimoDia = DateTime(agora.year, agora.month + 1, 0);

    setState(() {
      diasDoMes = ultimoDia.day;
    });
  }

  double toDouble(String valor) {
    return FormValidators.parseDecimal(valor) ?? 0;
  }

  String formatarMoeda(double valor) {
    return CurrencyScope.of(context).format(valor);
  }

  Future<void> salvarDados() async {
    final prefs = await AppPreferences.load();

    await prefs.setString('parcela', parcelaController.text);
    await prefs.setString('seguro', seguroController.text);
    await prefs.setString('ipva', ipvaController.text);
    await prefs.setString('manutencao', manutencaoController.text);
    await prefs.setString('outros', outrosController.text);
  }

  Future<void> carregarDados() async {
    final prefs = await AppPreferences.load();

    if (!mounted) return;

    final currency = CurrencyScope.of(context);
    // Normaliza valores antigos (ex.: "1500") para o formato da máscara.
    String campo(String chave) => currency.maskedInput(
      FormValidators.parseDecimal(prefs.getString(chave) ?? ''),
    );
    parcelaController.text = campo('parcela');
    seguroController.text = campo('seguro');
    ipvaController.text = campo('ipva');
    manutencaoController.text = campo('manutencao');
    outrosController.text = campo('outros');

    setState(() {
      possuiCustosSalvos = [
        parcelaController.text,
        seguroController.text,
        ipvaController.text,
        manutencaoController.text,
        outrosController.text,
      ].any((value) => value.trim().isNotEmpty);
    });

    calcularCustos();
  }

  void calcularCustos() {
    final parcela = toDouble(parcelaController.text);
    final seguro = toDouble(seguroController.text);
    final ipva = toDouble(ipvaController.text);
    final manutencao = toDouble(manutencaoController.text);
    final outros = toDouble(outrosController.text);

    final total = CustosFixosHelper.obterTotalMensal(
      parcela: parcela,
      seguro: seguro,
      ipva: ipva,
      manutencao: manutencao,
      outros: outros,
    );
    final diario = CustosFixosHelper.obterCustoDiario(DateTime.now(), total);

    setState(() {
      totalMensal = total;
      custoDiario = diario;
    });
  }

  Future<void> salvarCustos() async {
    final tr = AppLocalizations.of(context).text;

    setState(() {
      tentouSalvar = true;
    });

    final camposPreenchidos = [
      parcelaController.text,
      seguroController.text,
      ipvaController.text,
      manutencaoController.text,
      outrosController.text,
    ].any((value) => value.trim().isNotEmpty);

    if (!camposPreenchidos) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Nenhum custo informado'),
        message: tr('Preencha pelo menos um valor antes de salvar.'),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Existem campos para revisar'),
        message: tr(
          'Preencha ao menos um custo com valor válido para salvar sua configuração.',
        ),
      );
      return;
    }

    final jaPossuiaCustos = possuiCustosSalvos;
    calcularCustos();
    await salvarDados();

    if (!mounted) return;

    setState(() {
      possuiCustosSalvos = true;
    });

    setState(() {
      feedbackType = null;
      feedbackTitle = null;
      feedbackMessage = null;
    });

    AppToast.show(
      context,
      message: jaPossuiaCustos
          ? tr('Custos fixos atualizados com sucesso.')
          : tr('Custos fixos salvos com sucesso.'),
    );
  }

  String? validarValorMonetario(String? value, {bool obrigatorio = false}) {
    return FormValidators.validateNonNegativeNumber(
      value,
      required: obrigatorio,
      requiredMessage: 'Informe um valor para este campo.',
      translate: AppLocalizations.of(context).text,
    );
  }

  @override
  void dispose() {
    parcelaController.dispose();
    seguroController.dispose();
    ipvaController.dispose();
    manutencaoController.dispose();
    outrosController.dispose();
    super.dispose();
  }

  Widget campo({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String helper,
    TextInputAction action = TextInputAction.next,
  }) {
    final currency = CurrencyScope.of(context);

    return AppTextField(
      label: label,
      hint: hint,
      controller: controller,
      helperText: helper,
      keyboardType: TextInputType.number,
      textInputAction: action,
      prefixText: currency.inputPrefix,
      inputFormatters: currency.moneyFormatters,
      autovalidateMode: tentouSalvar
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      onChanged: (_) => calcularCustos(),
      validator: validarValorMonetario,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final acaoPrincipal = possuiCustosSalvos
        ? tr('Atualizar custos fixos')
        : tr('Salvar custos fixos');
    final currency = CurrencyScope.of(context);

    return ScreenContainer(
      title: tr('Custos fixos'),
      children: [
        if (feedbackType != null &&
            feedbackTitle != null &&
            feedbackMessage != null)
          FormFeedbackBanner(
            title: feedbackTitle!,
            message: feedbackMessage!,
            type: feedbackType!,
          ),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Total mensal'), style: AppTypography.label),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatarMoeda(totalMensal),
                    style: AppTypography.display,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _Resumo(
                        label: tr('Custo fixo diário'),
                        value: formatarMoeda(custoDiario),
                      ),
                    ),
                    Expanded(
                      child: _Resumo(
                        label: tr('Dias do mês'),
                        value: diasDoMes.toString(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SectionHeader(
          title: tr('Despesas recorrentes'),
          subtitle: tr(
            'Preencha apenas o que realmente faz parte da sua rotina mensal. Os totais são atualizados em tempo real.',
          ),
        ),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              campo(
                label: tr('Parcela do carro'),
                hint: currency.inputExample(1450),
                controller: parcelaController,
                helper: tr('Inclua aqui financiamentos ou leasing do veículo.'),
              ),
              campo(
                label: tr('Seguro do veículo'),
                hint: currency.inputExample(320),
                controller: seguroController,
                helper: tr('Valor médio mensal do seguro.'),
              ),
              campo(
                label: tr('IPVA provisionado'),
                hint: currency.inputExample(180),
                controller: ipvaController,
                helper: tr('Use o valor mensal reservado para o imposto.'),
              ),
              campo(
                label: tr('Reserva para manutenção'),
                hint: currency.inputExample(250),
                controller: manutencaoController,
                helper: tr('Considere revisões, pneus e pequenos reparos.'),
              ),
              campo(
                label: tr('Outros'),
                hint: currency.inputExample(90),
                controller: outrosController,
                action: TextInputAction.done,
                helper: tr(
                  'Inclua qualquer outro gasto mensal recorrente que não se encaixe nas categorias acima.',
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(label: acaoPrincipal, onPressed: salvarCustos),
            ],
          ),
        ),
      ],
    );
  }
}

class _Resumo extends StatelessWidget {
  const _Resumo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: AppSpacing.xxs),
        Text(value, style: AppTypography.bodyStrong),
      ],
    );
  }
}
