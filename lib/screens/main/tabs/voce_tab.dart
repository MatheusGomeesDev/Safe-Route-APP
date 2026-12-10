import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/atividade_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/grupos_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/ocorrencia_provider.dart';
import '../../../providers/pontos_provider.dart';
import '../../../providers/resgate_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../auth/login_screen.dart';
import '../../trilheiro/contatos_screen.dart';

class VoceTab extends StatefulWidget {
  const VoceTab({super.key});

  @override
  State<VoceTab> createState() => _VoceTabState();
}

class _VoceTabState extends State<VoceTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().carregarPerfilCompleto();
      context.read<AtividadeProvider>().carregarAtividadeAtivaEHistorico();
    });
  }

  String _descricaoPerfil(AppLocalizations l10n, String? perfil) {
    switch (perfil) {
      case AppConstants.perfilResgate:
        return l10n.profileRescueTeam;
      case AppConstants.perfilAdmin:
        return l10n.profileAdmin;
      default:
        return l10n.profileTrilheiro;
    }
  }

  void _abrirSeletorIdioma(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = context.read<LocaleProvider>();

    showDialog(
      context: context,
      builder: (ctx) {
        Widget opcao(Locale locale, String label) {
          return RadioListTile<Locale>(
            value: locale,
            // ignore: deprecated_member_use
            groupValue: localeProvider.locale,
            title: Text(label),
            activeColor: Theme.of(ctx).colorScheme.primary,
            // ignore: deprecated_member_use
            onChanged: (novoLocale) {
              localeProvider.definirIdioma(novoLocale);
              Navigator.of(ctx).pop();
            },
          );
        }

        return AlertDialog(
          title: Text(l10n.selectLanguageTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              opcao(const Locale('pt'), l10n.languagePortuguese),
              opcao(const Locale('en'), l10n.languageEnglish),
              opcao(const Locale('es'), l10n.languageSpanish),
            ],
          ),
        );
      },
    );
  }

  String _nomeIdioma(AppLocalizations l10n, Locale? locale) {
    switch (locale?.languageCode) {
      case 'en':
        return l10n.languageEnglish;
      case 'es':
        return l10n.languageSpanish;
      default:
        return l10n.languagePortuguese;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final ativ = context.watch<AtividadeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final usuario = auth.usuarioLogado;
    final concluidas = ativ.historico.where((h) => h.estaFinalizada).length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => auth.carregarPerfilCompleto(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    usuario?.nome.isNotEmpty == true ? usuario!.nome[0].toUpperCase() : '?',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: scheme.onPrimaryContainer),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        usuario?.nome ?? '',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: scheme.onSurface),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _descricaoPerfil(l10n, usuario?.perfil),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: scheme.onSecondaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(child: _statTile(scheme, l10n.completedTrailsLabel, '$concluidas')),
                const SizedBox(width: 12),
                Expanded(child: _statTile(scheme, l10n.inHistoryLabel, '${ativ.historico.length}')),
              ],
            ),

            const SizedBox(height: 24),
            Text(l10n.myDataTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: scheme.onSurface)),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  _dadoTile(scheme, l10n, Icons.email_outlined, l10n.loginEmailTileLabel, usuario?.emailLogin),
                  const Divider(height: 1),
                  _dadoTile(scheme, l10n, Icons.location_city_outlined, l10n.cityTileLabel, usuario?.cidade),
                  const Divider(height: 1),
                  _dadoTile(scheme, l10n, Icons.map_outlined, l10n.stateTileLabel, usuario?.estado),
                  const Divider(height: 1),
                  _dadoTile(scheme, l10n, Icons.home_outlined, l10n.addressProtectedTileLabel, usuario?.endereco),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: Icon(Icons.contact_phone_outlined, color: scheme.primary),
                title: Text(l10n.emergencyContactsTitle),
                subtitle: Text(l10n.emergencyContactsSubtitle2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContatosScreen()));
                },
              ),
            ),

            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.language, color: scheme.primary),
                    title: Text(l10n.languageTileLabel),
                    subtitle: Text(_nomeIdioma(l10n, localeProvider.locale)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _abrirSeletorIdioma(context),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: Icon(Icons.dark_mode_outlined, color: scheme.primary),
                    title: Text(l10n.darkModeTileLabel),
                    subtitle: Text(themeProvider.modoEscuro ? l10n.darkModeEnabledLabel : l10n.darkModeDisabledLabel),
                    value: themeProvider.modoEscuro,
                    activeThumbColor: scheme.primary,
                    onChanged: (ativo) => themeProvider.alternarModoEscuro(ativo),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: scheme.error, side: BorderSide(color: scheme.error)),
              icon: const Icon(Icons.logout),
              label: Text(l10n.logoutButton),
              onPressed: () async {
                context.read<AtividadeProvider>().limpar();
                context.read<OcorrenciaProvider>().limpar();
                context.read<PontosProvider>().limpar();
                context.read<ResgateProvider>().limpar();
                context.read<GruposProvider>().limpar();
                await auth.logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(ColorScheme scheme, String label, String valor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(valor, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: scheme.onSecondaryContainer)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: scheme.onSecondaryContainer), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _dadoTile(ColorScheme scheme, AppLocalizations l10n, IconData icon, String label, String? valor) {
    return ListTile(
      leading: Icon(icon, color: scheme.primary),
      title: Text(label, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
      subtitle: Text(
        (valor == null || valor.isEmpty) ? l10n.notInformed : valor,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: scheme.onSurface),
      ),
    );
  }
}
