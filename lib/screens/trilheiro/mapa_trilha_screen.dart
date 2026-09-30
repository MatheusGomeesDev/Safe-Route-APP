import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/atividade_provider.dart';
import '../../providers/ocorrencia_provider.dart';
import '../../providers/pontos_provider.dart';
import 'novo_ponto_dialog.dart';

class MapaTrilhaScreen extends StatefulWidget {
  const MapaTrilhaScreen({super.key});

  @override
  State<MapaTrilhaScreen> createState() => _MapaTrilhaScreenState();
}

class _MapaTrilhaScreenState extends State<MapaTrilhaScreen> {
  final MapController _mapController = MapController();
  bool _mostrarAvisoRetorno = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PontosProvider>().carregarPontos();
    });
  }

  void _centralizarNoUsuario(LatLng? pos) {
    if (pos != null) {
      _mapController.move(pos, 16.0);
    }
  }

  void _confirmarSos(BuildContext context, int idAtividade) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.sosRed, size: 28),
            SizedBox(width: 8),
            Text('Acionar SOS?'),
          ],
        ),
        content: const Text(
          'Suas coordenadas GPS atuais serão confirmadas e enviadas para a central de resgate.\n\nSem internet, o alerta fica como pendente e é sincronizado automaticamente assim que a conexão voltar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.sosRed),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ocorrencia = context.read<OcorrenciaProvider>();
              await ocorrencia.acionarSos(idAtividade: idAtividade);

              if (mounted) {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(
                      ocorrencia.statusEnvioSos == 'PENDENTE'
                          ? 'Alerta Salvo Offline'
                          : 'SOS Enviado com Sucesso!',
                      style: TextStyle(
                        color: ocorrencia.statusEnvioSos == 'PENDENTE'
                            ? AppTheme.warningOrange
                            : AppTheme.primaryGreen,
                      ),
                    ),
                    content: Text(ocorrencia.mensagemRetorno ?? ''),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('ENTENDIDO'),
                      ),
                    ],
                  ),
                );
              }
            },
            child: const Text('CONFIRMAR SOS'),
          ),
        ],
      ),
    );
  }

  void _finalizarTrilha(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Finalizar Atividade?'),
        content: const Text('Deseja concluir a gravação do seu percurso? A atividade será finalizada.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CONTINUAR NA TRILHA'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await context.read<AtividadeProvider>().finalizarAtividade();
              if (ok && mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('FINALIZAR'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ativ = context.watch<AtividadeProvider>();
    final pontosProv = context.watch<PontosProvider>();
    final posAtual = ativ.posicaoAtual ?? const LatLng(-25.4284, -49.2733); // Curitiba padrão se GPS iniciando

    return Scaffold(
      appBar: AppBar(
        title: Text(ativ.atividadeAtiva?.trilhaRegiao ?? 'Navegação na Trilha'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Finalizar Trilha',
            onPressed: () => _finalizarTrilha(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: posAtual,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.saferoute.app',
              ),

              // Rota percorrida via GPS (RF04)
              if (ativ.rotaGpsAtual.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: ativ.rotaGpsAtual,
                      strokeWidth: 4.5,
                      color: AppTheme.primaryGreen,
                    ),
                  ],
                ),

              // Marcadores de Pontos Colaborativos (RF06)
              MarkerLayer(
                markers: pontosProv.pontos.map((p) {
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

                  return Marker(
                    point: LatLng(p.latitude, p.longitude),
                    width: 36,
                    height: 36,
                    child: GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${p.tipoPontoDescricao ?? p.tipoPonto}: ${p.descricao ?? "Sem detalhes"}'),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
                          ],
                        ),
                        child: Icon(icon, color: cor, size: 22),
                      ),
                    ),
                  );
                }).toList(),
              ),

              // Marcador da Posição Atual do Trilheiro
              if (ativ.posicaoAtual != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: ativ.posicaoAtual!,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Banner de Alerta do Recurso de Retorno (RN08 / RF07)
          if (_mostrarAvisoRetorno)
            Positioned(
              top: 10,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade700),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.navigation_outlined, color: Colors.black87),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Recurso de retorno ativo: siga a linha verde traçada pelo seu percurso de ida. (Aviso: auxílio de orientação, não garante a segurança do caminho).',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _mostrarAvisoRetorno = false),
                    ),
                  ],
                ),
              ),
            ),

          // Botões de Ação na Lateral
          Positioned(
            right: 16,
            bottom: 100,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'btnGPS',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryGreen,
                  onPressed: () => _centralizarNoUsuario(ativ.posicaoAtual),
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 12),
                FloatingActionButton.small(
                  heroTag: 'btnRetorno',
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue.shade700,
                  tooltip: 'Auxílio de Retorno',
                  onPressed: () {
                    setState(() => _mostrarAvisoRetorno = !_mostrarAvisoRetorno);
                  },
                  child: const Icon(Icons.alt_route),
                ),
                const SizedBox(height: 12),
                FloatingActionButton.small(
                  heroTag: 'btnNovoPonto',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.warningOrange,
                  tooltip: 'Adicionar Ponto Colaborativo',
                  onPressed: () {
                    if (ativ.posicaoAtual != null) {
                      showDialog(
                        context: context,
                        builder: (_) => NovoPontoDialog(posicao: ativ.posicaoAtual!),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Aguardando sinal GPS para registrar ponto')),
                      );
                    }
                  },
                  child: const Icon(Icons.add_location),
                ),
              ],
            ),
          ),

          // Botão SOS Principal no Rodapé
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.sosRed,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 6,
              ),
              icon: const Icon(Icons.sos, size: 28, color: Colors.white),
              label: const Text(
                'ACIONAR SOS / EMERGÊNCIA',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
              onPressed: () {
                if (ativ.atividadeAtiva != null) {
                  _confirmarSos(context, ativ.atividadeAtiva!.idAtividade);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
