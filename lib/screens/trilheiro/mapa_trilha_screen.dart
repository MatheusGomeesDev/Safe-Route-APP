import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/services/offline_tile_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/ponto_visual.dart';
import '../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: scheme.error, size: 28),
            const SizedBox(width: 8),
            Text(l10n.sosConfirmTitle),
          ],
        ),
        content: Text(l10n.sosConfirmBody2),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ocorrencia = context.read<OcorrenciaProvider>();
              await ocorrencia.acionarSos(idAtividade: idAtividade, l10n: l10n);

              if (mounted) {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(
                      ocorrencia.statusEnvioSos == 'PENDENTE'
                          ? l10n.alertSavedOfflineTitle
                          : l10n.sosSentSuccessTitle,
                      style: TextStyle(
                        color: ocorrencia.statusEnvioSos == 'PENDENTE'
                            ? AppTheme.warningOrange
                            : scheme.primary,
                      ),
                    ),
                    content: Text(ocorrencia.mensagemRetorno ?? ''),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.understoodButton),
                      ),
                    ],
                  ),
                );
              }
            },
            child: Text(l10n.confirmSosButton),
          ),
        ],
      ),
    );
  }

  void _finalizarTrilha(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.finishActivityTitle),
        content: Text(l10n.finishActivityBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.continueTrailButton),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await context.read<AtividadeProvider>().finalizarAtividade(l10n);
              if (ok && mounted) {
                Navigator.of(context).pop();
              }
            },
            child: Text(l10n.finishButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final ativ = context.watch<AtividadeProvider>();
    final posAtual = ativ.posicaoAtual ?? const LatLng(-25.4284, -49.2733); // Curitiba padrão se GPS iniciando

    return Scaffold(
      appBar: AppBar(
        title: Text(ativ.atividadeAtiva?.trilhaRegiao ?? l10n.navigationOnTrailTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: l10n.finishTrailTooltip,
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
                tileProvider: OfflineTileService.tileProvider(),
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

              // Marcadores de Pontos Colaborativos (RF06) — widget próprio: escuta só o
              // PontosProvider, então não recria os markers a cada tick de GPS (que só
              // notifica o AtividadeProvider).
              const _PontosColaborativosLayer(),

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
                    Expanded(
                      child: Text(
                        l10n.returnBannerText,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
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
                  tooltip: l10n.returnAssistTooltip,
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
                  tooltip: l10n.addCollabPointTooltip,
                  onPressed: () {
                    if (ativ.posicaoAtual != null) {
                      showDialog(
                        context: context,
                        builder: (_) => NovoPontoDialog(posicao: ativ.posicaoAtual!),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.waitingGpsSignal)),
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
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 6,
              ),
              icon: Icon(Icons.sos, size: 28, color: scheme.onError),
              label: Text(
                l10n.triggerSosButton,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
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

/// Camada dos marcadores de Pontos Colaborativos (RF06), isolada em widget próprio
/// para só reconstruir quando o [PontosProvider] notifica — não a cada tick de GPS.
class _PontosColaborativosLayer extends StatelessWidget {
  const _PontosColaborativosLayer();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pontosProv = context.watch<PontosProvider>();

    return MarkerLayer(
      markers: pontosProv.pontos.map((p) {
        final visual = PontoVisual.de(p.tipoPonto);
        final icon = visual.icon;
        final cor = visual.cor;

        return Marker(
          point: LatLng(p.latitude, p.longitude),
          width: 36,
          height: 36,
          child: GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.pointDetailsSnackbar(p.tipoPontoDescricao ?? p.tipoPonto, p.descricao ?? l10n.noDetailsFallback)),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4),
                ],
              ),
              child: Icon(icon, color: cor, size: 22),
            ),
          ),
        );
      }).toList(),
    );
  }
}
