import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/services/offline_tile_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/ponto_visual.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/atividade_provider.dart';
import '../../../providers/ocorrencia_provider.dart';
import '../../../providers/pontos_provider.dart';
import '../../trilheiro/novo_ponto_dialog.dart';
import '../../trilheiro/preparar_atividade_screen.dart';

class GravarTab extends StatefulWidget {
  const GravarTab({super.key});

  @override
  State<GravarTab> createState() => _GravarTabState();
}

class _GravarTabState extends State<GravarTab> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AtividadeProvider>().carregarAtividadeAtivaEHistorico();
      context.read<PontosProvider>().carregarPontos();
    });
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
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.cancelButton)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ocorrencia = context.read<OcorrenciaProvider>();
              await ocorrencia.acionarSos(idAtividade: idAtividade, l10n: l10n);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ocorrencia.mensagemRetorno ?? l10n.sosTriggeredFallback)),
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
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.continueTrailButton)),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await context.read<AtividadeProvider>().finalizarAtividade(l10n);
            },
            child: Text(l10n.finishButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ativProvider = context.watch<AtividadeProvider>();
    final ativ = ativProvider.atividadeAtiva;

    if (ativ != null && ativ.estaEmAndamento) {
      return _buildGravacaoAtiva(context, ativProvider, ativ.idAtividade);
    }
    if (ativ != null && ativ.estaPreparada) {
      return _buildAtividadePreparada(context, ativProvider, ativ.trilhaRegiao);
    }
    return _buildSemAtividade(context);
  }

  Widget _buildSemAtividade(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.hiking, size: 72, color: scheme.primary),
              const SizedBox(height: 20),
              Text(
                l10n.readyToRecordTitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: scheme.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.readyToRecordBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                icon: const Icon(Icons.play_circle_outline),
                label: Text(l10n.prepareTrailButton),
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrepararAtividadeScreen()));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAtividadePreparada(BuildContext context, AtividadeProvider ativProvider, String trilha) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
                child: Text(l10n.activityPrepared, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: scheme.onSecondaryContainer)),
              ),
              const SizedBox(height: 14),
              Text(trilha, textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: scheme.onSurface)),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () => ativProvider.iniciarAtividade(l10n),
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4))],
                  ),
                  child: ativProvider.carregando
                      ? Padding(
                          padding: const EdgeInsets.all(28),
                          child: CircularProgressIndicator(color: scheme.onPrimary, strokeWidth: 3),
                        )
                      : Icon(Icons.play_arrow, color: scheme.onPrimary, size: 46),
                ),
              ),
              const SizedBox(height: 14),
              Text(l10n.startLabel, style: TextStyle(fontWeight: FontWeight.bold, color: scheme.primary, letterSpacing: 1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGravacaoAtiva(BuildContext context, AtividadeProvider ativProvider, int idAtividade) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final pontosProv = context.watch<PontosProvider>();
    final posAtual = ativProvider.posicaoAtual ?? const LatLng(-25.4284, -49.2733);

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: posAtual, initialZoom: 15.0),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.saferoute.app',
                tileProvider: OfflineTileService.tileProvider(),
              ),
              if (ativProvider.rotaGpsAtual.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(points: ativProvider.rotaGpsAtual, strokeWidth: 4.5, color: AppTheme.primaryGreen),
                  ],
                ),
              MarkerLayer(
                markers: pontosProv.pontos.map((p) {
                  final visual = PontoVisual.de(p.tipoPonto);
                  return Marker(
                    point: LatLng(p.latitude, p.longitude),
                    width: 30,
                    height: 30,
                    child: Container(
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 3)]),
                      child: Icon(visual.icon, color: visual.cor, size: 16),
                    ),
                  );
                }).toList(),
              ),
              if (ativProvider.posicaoAtual != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: ativProvider.posicaoAtual!,
                      width: 36,
                      height: 36,
                      child: Container(
                        decoration: BoxDecoration(color: AppTheme.primaryGreen.withValues(alpha: 0.3), shape: BoxShape.circle),
                        child: Center(
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(color: AppTheme.primaryGreen, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2.5)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)]),
                  child: Row(
                    children: [
                      const Expanded(child: _CronometroTile()),
                      Container(width: 1, height: 36, color: AppTheme.sand),
                      Expanded(child: _statTile('${ativProvider.distanciaPercorridaKm.toStringAsFixed(2)} km', l10n.distanceLabel)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                        icon: const Icon(Icons.flag_outlined),
                        // FittedBox: em pt "FINALIZAR" não cabia em 1/3 da largura e quebrava em duas linhas
                        label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.finishButton, maxLines: 1)),
                        onPressed: () => _finalizarTrilha(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
                        icon: const Icon(Icons.sos),
                        label: const Text('SOS'),
                        onPressed: () => _confirmarSos(context, idAtividade),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Positioned(
            right: 16,
            top: MediaQuery.of(context).viewPadding.top + 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'btnGravarGPS',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryGreen,
                  onPressed: () {
                    if (ativProvider.posicaoAtual != null) {
                      _mapController.move(ativProvider.posicaoAtual!, 16.0);
                    }
                  },
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 10),
                FloatingActionButton.small(
                  heroTag: 'btnGravarNovoPonto',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.warningOrange,
                  tooltip: l10n.addCollabPointTooltip,
                  onPressed: () {
                    if (ativProvider.posicaoAtual != null) {
                      showDialog(context: context, builder: (_) => NovoPontoDialog(posicao: ativProvider.posicaoAtual!));
                    }
                  },
                  child: const Icon(Icons.add_location),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

Widget _statTile(String valor, String label) {
  return Column(
    children: [
      Text(valor, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
    ],
  );
}

String _formatarTempo(Duration d) {
  final h = d.inHours.toString().padLeft(2, '0');
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}

/// Tile do tempo decorrido da trilha. Tica sozinho a cada segundo (timer próprio)
/// em vez de depender do AtividadeProvider notificar — antes o cronômetro só
/// avançava quando chegava um evento de GPS, travando quando o trilheiro ficava
/// parado ou o GPS demorava para atualizar.
class _CronometroTile extends StatefulWidget {
  const _CronometroTile();

  @override
  State<_CronometroTile> createState() => _CronometroTileState();
}

class _CronometroTileState extends State<_CronometroTile> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tempo = context.read<AtividadeProvider>().tempoDecorrido;
    return _statTile(_formatarTempo(tempo), AppLocalizations.of(context)!.timeLabel);
  }
}
