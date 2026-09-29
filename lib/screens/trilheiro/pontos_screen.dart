import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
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
    final pontosProv = context.watch<PontosProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pontos Colaborativos'),
      ),
      body: pontosProv.carregando
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          : RefreshIndicator(
              onRefresh: () => pontosProv.carregarPontos(),
              child: pontosProv.pontos.isEmpty
                  ? const Center(
                      child: Text('Nenhum ponto colaborativo registrado.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: pontosProv.pontos.length,
                      itemBuilder: (ctx, i) {
                        final p = pontosProv.pontos[i];
                        IconData icon;
                        Color cor;
                        switch (p.tipoPonto) {
                          case 'AGUA':
                            icon = Icons.water_drop;
                            cor = Colors.blue;
                            break;
                          case 'ABRG':
                            icon = Icons.night_shelter;
                            cor = Colors.brown;
                            break;
                          case 'PERG':
                          case 'DESM':
                          case 'BLOQ':
                            icon = Icons.warning;
                            cor = AppTheme.sosRed;
                            break;
                          default:
                            icon = Icons.place;
                            cor = Colors.orange;
                        }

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
                                  'Registrado por: ${p.nomeUsuario ?? "Anônimo"}',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (val) {
                                if (val == 'inativar') {
                                  pontosProv.inativarPonto(p.idPonto);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Ponto marcado como inativo/desatualizado (CT31)')),
                                  );
                                }
                              },
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(
                                  value: 'inativar',
                                  child: Text('Marcar como desatualizado/inativo'),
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
