import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'tabs/gravar_tab.dart';
import 'tabs/grupos_tab.dart';
import 'tabs/inicio_tab.dart';
import 'tabs/mapas_tab.dart';
import 'tabs/voce_tab.dart';
import 'widgets/app_bottom_nav.dart';

/// Casca de navegação única pós-login — todo usuário (trilheiro, equipe de resgate ou
/// admin) entra pelas mesmas 5 abas; o que cada um pode fazer dentro delas é decidido
/// pela tela/provider de cada aba (ex: "Criar Grupo" só aparece para RESG/ADMN).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _indiceAtual = 0;

  static const _abas = [
    InicioTab(),
    MapasTab(),
    GravarTab(),
    GruposTab(),
    VoceTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titulos = [l10n.appTitle, l10n.navMapas, l10n.navGravar, l10n.navGrupos, l10n.navVoce];

    // Mapas/Gravar desenham seu próprio topo (busca flutuante / mapa em tela cheia).
    final mostrarTopoProprio = _indiceAtual == 1 || _indiceAtual == 2;

    return Scaffold(
      appBar: mostrarTopoProprio
          ? null
          : AppBar(
              title: Text(titulos[_indiceAtual]),
              backgroundColor: AppTheme.backgroundLight,
              foregroundColor: AppTheme.textDark,
              elevation: 0,
              centerTitle: false,
            ),
      extendBodyBehindAppBar: mostrarTopoProprio,
      body: IndexedStack(
        index: _indiceAtual,
        children: _abas,
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _indiceAtual,
        onTap: (i) => setState(() => _indiceAtual = i),
      ),
    );
  }
}
