import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/ponto_visual.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/pontos_provider.dart';

class PontosScreen extends StatefulWidget {
  const PontosScreen({super.key});

  @override
  State<PontosScreen> createState() => _PontosScreenState();
}

class _PontosScreenState extends State<PontosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PontosProvider>().carregarPontos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final pontosProv = context.watch<PontosProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.collabPointsTitle),
      ),
      body: pontosProv.carregando
          ? Center(child: CircularProgressIndicator(color: scheme.primary))
          : RefreshIndicator(
              onRefresh: () => pontosProv.carregarPontos(),
              child: pontosProv.pontos.isEmpty
                  ? Center(
                      child: Text(l10n.noCollabPointsRegistered),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: pontosProv.pontos.length,
                      itemBuilder: (ctx, i) {
                        final p = pontosProv.pontos[i];
                        final visual = PontoVisual.de(p.tipoPonto);
                        final icon = visual.icon;
                        final cor = visual.cor;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: cor.withOpacity(0.15),
                              child: Icon(icon, color: cor),
                            ),
                            title: Text(
                              p.tipoPontoDescricao ?? p.tipoPonto,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (p.descricao != null && p.descricao!.isNotEmpty)
                                  Text(p.descricao!),
                                Text(
                                  l10n.registeredByLabel(p.nomeUsuario ?? l10n.anonymousFallback),
                                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (val) {
                                if (val == 'inativar') {
                                  pontosProv.inativarPonto(p.idPonto);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(l10n.markedInactiveSnackbar)),
                                  );
                                }
                              },
                              itemBuilder: (ctx) => [
                                PopupMenuItem(
                                  value: 'inativar',
                                  child: Text(l10n.markInactiveMenuItem),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
