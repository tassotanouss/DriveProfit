import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

class FirebaseSetupRequiredPage extends StatelessWidget {
  const FirebaseSetupRequiredPage({super.key, this.errorMessage});

  final String? errorMessage;

  static const _passos = [
    'Criar um projeto no Firebase Console.',
    'Ativar Email/Password em Authentication > Sign-in method.',
    'Baixar e adicionar `google-services.json` em `android/app/`.',
    'Baixar e adicionar `GoogleService-Info.plist` no projeto iOS, se for publicar no iPhone.',
    'Trocar os identificadores padrão `com.example.app` por IDs reais do seu app.',
  ];

  @override
  Widget build(BuildContext context) {
    return ScreenContainer(
      title: 'Autenticação pronta para Firebase',
      subtitle: 'DriveProfit',
      children: [
        const Text(
          'O app já foi preparado para cadastro, login, reset de senha e sessão persistente. '
          'Falta conectar este projeto ao seu projeto Firebase para a autenticação funcionar em produção.',
          style: AppTypography.callout,
        ),
        const SectionHeader(title: 'Passos pendentes'),
        AppListGroup(
          children: [
            for (var i = 0; i < _passos.length; i++)
              AppListItem(
                title: _passos[i],
                trailing: Text(
                  '${i + 1}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
          ],
        ),
        if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
          const SectionHeader(title: 'Detalhe técnico detectado'),
          AppCard(
            variant: AppCardVariant.outlined,
            child: Text(errorMessage!, style: AppTypography.caption),
          ),
        ],
      ],
    );
  }
}
