import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/app_preferences.dart';
import '../../../core/utils/currency_scope.dart';
import '../../../core/utils/custos_fixos_helper.dart';
import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/services/auth_service.dart';
import '../../custos_fixos/pages/custos_fixos_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _authService = const AuthService();
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final celularController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool carregando = true;
  bool tentandoSalvar = false;
  String moedaSelecionada = 'BRL';
  String dataInicioUso = '';
  double totalCustosFixos = 0;
  double custoFixoDiario = 0;
  FormFeedbackType? feedbackType;
  String? feedbackTitle;
  String? feedbackMessage;

  @override
  void initState() {
    super.initState();
    carregarPerfil();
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

  Future<void> carregarPerfil() async {
    final prefs = await AppPreferences.load();
    final total = CustosFixosHelper.obterTotalMensalDosPrefs(prefs);
    final hoje = DateTime.now();
    final custoDiarioCalculado = CustosFixosHelper.obterCustoDiario(
      hoje,
      total,
    );
    final currentUser = _authService.currentUserOrNull;
    final dataInicioSalva = prefs.getString('userStartDate');

    if (dataInicioSalva == null || dataInicioSalva.trim().isEmpty) {
      await prefs.setString(
        'userStartDate',
        DateFormat('yyyy-MM-dd').format(DateTime.now()),
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      nomeController.text =
          prefs.getString('userName') ?? currentUser?.displayName ?? '';
      emailController.text =
          currentUser?.email ?? prefs.getString('userEmail') ?? '';
      celularController.text = prefs.getString('userPhone') ?? '';
      moedaSelecionada = prefs.getString('userCurrency') ?? 'BRL';
      dataInicioUso = prefs.getString('userStartDate') ?? '';
      totalCustosFixos = total;
      custoFixoDiario = custoDiarioCalculado;
      carregando = false;
    });
  }

  Future<void> salvarPerfil() async {
    final tr = AppLocalizations.of(context).text;
    final currencyController = CurrencyScope.controllerOf(context);

    setState(() {
      tentandoSalvar = true;
    });

    if (!_formKey.currentState!.validate()) {
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Revise seus dados'),
        message: tr('Confira nome e celular antes de salvar as configurações.'),
      );
      return;
    }

    try {
      final prefs = await AppPreferences.load();

      await prefs.setString('userName', nomeController.text.trim());
      await prefs.setString('userEmail', emailController.text.trim());
      await prefs.setString('userPhone', celularController.text.trim());
      await _authService.updateDisplayName(nomeController.text.trim());
      await currencyController.setCurrency(moedaSelecionada);

      if (!mounted) {
        return;
      }

      setState(() {
        feedbackType = null;
        feedbackTitle = null;
        feedbackMessage = null;
      });
      AppToast.show(context, message: tr('Perfil atualizado com sucesso.'));
    } catch (_) {
      if (!mounted) return;
      mostrarFeedback(
        type: FormFeedbackType.error,
        title: tr('Não foi possível salvar'),
        message: tr('Tente novamente em alguns instantes.'),
      );
    }
  }

  Future<void> sair() async {
    await _authService.signOut();
  }

  String formatarMoeda(double valor) {
    return CurrencyController.fromCode(moedaSelecionada).format(valor);
  }

  String formatarDataInicio(String value) {
    final tr = AppLocalizations.of(context).text;

    if (value.trim().isEmpty) {
      return tr('Ainda não registrada');
    }

    final data = DateTime.tryParse(value);
    if (data == null) {
      return value;
    }

    final locale = AppLocalizations.dateLocaleOf(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final pattern = languageCode == 'en'
        ? 'MMMM d, yyyy'
        : "d 'de' MMMM 'de' yyyy";

    return DateFormat(pattern, locale).format(data);
  }

  Future<void> abrirCustosFixos() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CustosFixosPage()),
    );
    await carregarPerfil();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final displayName = nomeController.text.trim().isEmpty
        ? tr('Motorista DriveProfit')
        : nomeController.text.trim();
    final autovalidate = tentandoSalvar
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;

    return ScreenContainer(
      title: tr('Perfil'),
      children: carregando
          ? [ScreenSkeleton()]
          : [
              MergeSemantics(
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        displayName[0].toUpperCase(),
                        style: AppTypography.title.copyWith(
                          color: AppColors.accentForeground,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: AppTypography.headline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            emailController.text,
                            style: AppTypography.callout,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SectionHeader(title: tr('Preferências')),
              AppListGroup(
                children: [
                  const LanguageSelectorField(),
                  const ThemeSelectorField(),
                  AppListItem(
                    icon: AppIcons.fixedCost,
                    title: tr('Custos fixos'),
                    subtitle: tr(
                      'Custo diário estimado: {value}',
                      params: {'value': formatarMoeda(custoFixoDiario)},
                    ),
                    value: formatarMoeda(totalCustosFixos),
                    valueColor: AppColors.textSecondary,
                    onTap: abrirCustosFixos,
                  ),
                ],
              ),
              SectionHeader(
                title: tr('Dados da conta'),
                subtitle: tr(
                  'Essas informações ajudam a identificar o usuário e deixam o app mais pronto para uso comercial.',
                ),
              ),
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
                    AppTextField(
                      label: tr('Nome'),
                      controller: nomeController,
                      hint: tr('Como você quer aparecer no app'),
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      autovalidateMode: autovalidate,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return tr('Informe o nome do usuário.');
                        }
                        return null;
                      },
                    ),
                    AppTextField(
                      label: tr('E-mail'),
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      hint: tr('nome@exemplo.com'),
                      helperText: tr(
                        'O e-mail de login é gerenciado pela autenticação e não pode ser alterado aqui.',
                      ),
                      prefixIcon: AppIcons.lock,
                      readOnly: true,
                      validator: (value) =>
                          FormValidators.validateEmail(value, translate: tr),
                    ),
                    AppTextField(
                      label: tr('Celular'),
                      controller: celularController,
                      keyboardType: TextInputType.phone,
                      hint: tr('(11) 99999-9999'),
                      autofillHints: const [AutofillHints.telephoneNumber],
                      autovalidateMode: autovalidate,
                      validator: (value) {
                        final numeros =
                            value?.replaceAll(RegExp(r'\D'), '') ?? '';
                        if (numeros.isEmpty) {
                          return tr('Informe um celular para contato.');
                        }
                        if (numeros.length < 10) {
                          return tr('Digite um número válido com DDD.');
                        }
                        return null;
                      },
                    ),
                    AppSelectField<String>(
                      label: tr('Moeda'),
                      value: moedaSelecionada,
                      helperText: tr(
                        'Define a preferência monetária salva para o perfil.',
                      ),
                      autovalidateMode: autovalidate,
                      options: CurrencyController.supportedCurrencies
                          .map(
                            (option) => AppSelectOption(
                              value: option.code,
                              label: '${tr(option.label)} (${option.symbol})',
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          moedaSelecionada = value;
                        });
                      },
                    ),
                    AppListGroup(
                      children: [
                        AppListItem(
                          icon: AppIcons.startDate,
                          title: tr('Data de início de uso'),
                          subtitle: formatarDataInicio(dataInicioUso),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: tr('Salvar configurações'),
                      onPressed: salvarPerfil,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppListGroup(
                children: [
                  AppListItem(
                    icon: AppIcons.logout,
                    title: tr('Sair da conta'),
                    subtitle: tr('Encerrar a sessão neste aparelho.'),
                    destructive: true,
                    onTap: sair,
                  ),
                ],
              ),
            ],
    );
  }

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    celularController.dispose();
    super.dispose();
  }
}
