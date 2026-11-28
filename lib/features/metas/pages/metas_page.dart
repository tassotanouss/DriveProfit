import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/app_preferences.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/widgets.dart';

class MetasPage extends StatefulWidget {
  const MetasPage({super.key});

  @override
  State<MetasPage> createState() => _MetasPageState();
}

class _MetasPageState extends State<MetasPage> {
  final diariaController = TextEditingController();
  final semanalController = TextEditingController();
  final mensalController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double metaDiaria = 0;
  double metaSemanal = 0;
  double metaMensal = 0;
  bool possuiMetasSalvas = false;
  bool tentouSalvar = false;
  FormFeedbackType? feedbackType;
  String? feedbackTitle;
  String? feedbackMessage;

  @override
  void initState() {
    super.initState();
    carregarMetas();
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

  String formatarMoeda(double valor) {
    return CurrencyScope.of(context).format(valor);
  }

  String campoMoeda(double valor) =>
      CurrencyScope.of(context).maskedInput(valor);

  int diasNoMesAtual() {
    final agora = DateTime.now();
    return DateTime(agora.year, agora.month + 1, 0).day;
  }

  void calcularAPartirDaMetaMensal() {
    final mensal = toDouble(mensalController.text);
    final diasMes = diasNoMesAtual();

    setState(() {
      metaMensal = mensal;
      metaDiaria = mensal / diasMes;
      metaSemanal = mensal / 4;
      diariaController.text = campoMoeda(metaDiaria);
      semanalController.text = campoMoeda(metaSemanal);
    });
  }

  void calcularAPartirDaMetaSemanal() {
    final semanal = toDouble(semanalController.text);

    setState(() {
      metaSemanal = semanal;
      metaDiaria = semanal / 7;
      metaMensal = semanal * 4;
      diariaController.text = campoMoeda(metaDiaria);
      mensalController.text = campoMoeda(metaMensal);
    });
  }

  void calcularAPartirDaMetaDiaria() {
    final diaria = toDouble(diariaController.text);
    final diasMes = diasNoMesAtual();

    setState(() {
      metaDiaria = diaria;
      metaSemanal = diaria * 7;
      metaMensal = diaria * diasMes;
      semanalController.text = campoMoeda(metaSemanal);
      mensalController.text = campoMoeda(metaMensal);
    });
  }

  Future<void> salvarMetas() async {
    final tr = AppLocalizations.of(context).text;

    setState(() {
      tentouSalvar = true;
    });

    if (!_formKey.currentState!.validate()) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Valor inválido'),
        message: tr(
          'Informe ao menos uma meta válida para salvar. Não use números negativos.',
        ),
      );
      return;
    }

    if (metaDiaria == 0 && metaSemanal == 0 && metaMensal == 0) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Nenhuma meta definida'),
        message: tr('Preencha um valor de meta antes de salvar.'),
      );
      return;
    }

    final jaPossuiaMetas = possuiMetasSalvas;
    final prefs = await AppPreferences.load();
    await prefs.setDouble('metaDiaria', metaDiaria);
    await prefs.setDouble('metaSemanal', metaSemanal);
    await prefs.setDouble('metaMensal', metaMensal);

    if (!mounted) return;

    setState(() {
      possuiMetasSalvas = true;
    });

    setState(() {
      feedbackType = null;
      feedbackTitle = null;
      feedbackMessage = null;
    });

    AppToast.show(
      context,
      message: jaPossuiaMetas
          ? tr('Metas atualizadas com sucesso.')
          : tr('Metas salvas com sucesso.'),
    );
  }

  Future<void> carregarMetas() async {
    final prefs = await AppPreferences.load();

    if (!mounted) return;

    setState(() {
      metaDiaria = prefs.getDouble('metaDiaria') ?? 0;
      metaSemanal = prefs.getDouble('metaSemanal') ?? 0;
      metaMensal = prefs.getDouble('metaMensal') ?? 0;
      possuiMetasSalvas = metaDiaria > 0 || metaSemanal > 0 || metaMensal > 0;

      diariaController.text = campoMoeda(metaDiaria);
      semanalController.text = campoMoeda(metaSemanal);
      mensalController.text = campoMoeda(metaMensal);
    });
  }

  String? validarMeta(String? value) {
    return FormValidators.validateNonNegativeNumber(
      value,
      translate: AppLocalizations.of(context).text,
    );
  }

  @override
  void dispose() {
    diariaController.dispose();
    semanalController.dispose();
    mensalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final acaoPrincipal = possuiMetasSalvas
        ? tr('Atualizar metas')
        : tr('Salvar metas');
    final currency = CurrencyScope.of(context);
    final autovalidate = tentouSalvar
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;
    const teclado = TextInputType.number;

    return ScreenContainer(
      title: tr('Metas'),
      children: [
        if (feedbackType != null &&
            feedbackTitle != null &&
            feedbackMessage != null)
          FormFeedbackBanner(
            title: feedbackTitle!,
            message: feedbackMessage!,
            type: feedbackType!,
          ),
        Text(
          tr(
            'Preencha apenas uma meta base. O app recalcula os outros períodos automaticamente.',
          ),
          style: AppTypography.callout,
        ),
        const SizedBox(height: AppSpacing.lg),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: tr('Meta diária'),
                hint: currency.inputExample(250),
                controller: diariaController,
                autovalidateMode: autovalidate,
                keyboardType: teclado,
                prefixText: currency.inputPrefix,
                inputFormatters: currency.moneyFormatters,
                validator: validarMeta,
                onChanged: (_) => calcularAPartirDaMetaDiaria(),
              ),
              AppTextField(
                label: tr('Meta semanal'),
                hint: currency.inputExample(1750),
                controller: semanalController,
                autovalidateMode: autovalidate,
                keyboardType: teclado,
                prefixText: currency.inputPrefix,
                inputFormatters: currency.moneyFormatters,
                validator: validarMeta,
                onChanged: (_) => calcularAPartirDaMetaSemanal(),
              ),
              AppTextField(
                label: tr('Meta mensal'),
                hint: currency.inputExample(8000),
                controller: mensalController,
                autovalidateMode: autovalidate,
                keyboardType: teclado,
                textInputAction: TextInputAction.done,
                prefixText: currency.inputPrefix,
                inputFormatters: currency.moneyFormatters,
                validator: validarMeta,
                onChanged: (_) => calcularAPartirDaMetaMensal(),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(label: acaoPrincipal, onPressed: salvarMetas),
            ],
          ),
        ),
        SectionHeader(
          title: tr('Resumo das metas'),
          subtitle: tr(
            'Os valores abaixo mostram como suas metas ficaram distribuídas.',
          ),
        ),
        AppListGroup(
          children: [
            AppListItem(
              title: tr('Meta diária'),
              value: formatarMoeda(metaDiaria),
            ),
            AppListItem(
              title: tr('Meta semanal'),
              value: formatarMoeda(metaSemanal),
            ),
            AppListItem(
              title: tr('Meta mensal'),
              value: formatarMoeda(metaMensal),
              emphasized: true,
            ),
          ],
        ),
      ],
    );
  }
}
