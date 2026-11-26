import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/grid_math.dart';
import '../../l10n/app_localizations.dart';
import '../../models/ocorrencia_model.dart';
import '../../models/setor_busca_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resgate_provider.dart';

class DetalhesOcorrenciaScreen extends StatefulWidget {
  final int idOcorrencia;

  const DetalhesOcorrenciaScreen({super.key, required this.idOcorrencia});

  @override
  State<DetalhesOcorrenciaScreen> createState() => _DetalhesOcorrenciaScreenState();
}

class _DetalhesOcorrenciaScreenState extends State<DetalhesOcorrenciaScreen> {
  final MapController _mapController = MapController();
  List<LatLng> _rotaVitima = [];
  bool _carregandoRota = false;
  bool _mapaPronto = false;
  LatLngBounds? _visibleBounds;
  double _currentZoom = 16.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final resgate = context.read<ResgateProvider>();
      resgate.carregarDetalhesOcorrencia(widget.idOcorrencia).then((_) {
        final oc = resgate.ocorrenciaSelecionada;
        if (oc != null && oc.idAtividade != null) {
          _carregarRotaVitima(oc.idAtividade!);
        }
      });
      resgate.carregarEquipes();
    });
  }

  Future<void> _carregarRotaVitima(int idAtividade) async {
    if (!mounted) return;
    setState(() => _carregandoRota = true);
    final response = await ApiClient.get('/localizacoes/atividade/$idAtividade');
    if (!mounted) return;
    setState(() => _carregandoRota = false);

    if (response.sucesso && response.dados is List) {
      final lista = response.dados as List;
      final List<LatLng> pontos = [];
      for (final p in lista) {
        if (p != null && p['latitude'] != null && p['longitude'] != null) {
          pontos.add(LatLng((p['latitude'] as num).toDouble(), (p['longitude'] as num).toDouble()));
        }
      }
      if (mounted) {
        setState(() {
          _rotaVitima = pontos;
        });
      }
    }
  }

  List<Polygon> _gerarPoligonosSetores(LatLng anchor, List<SetorBuscaModel> setores) {
    return setores.map((s) {
      final b = GridMath.celulaParaBounds(anchor, s.linha, s.coluna);

      Color fillCor;
      Color borderCor;
      if (s.isNaoVerificado) {
        fillCor = Colors.amber.withValues(alpha: 0.35);
        borderCor = Colors.amber.shade900;
      } else if (s.isEmBusca) {
        fillCor = Colors.deepOrange.withValues(alpha: 0.4);
        borderCor = Colors.deepOrange.shade900;
      } else {
        fillCor = Colors.green.withValues(alpha: 0.4);
        borderCor = Colors.green.shade900;
      }

      return Polygon(
        points: [
          LatLng(b.maxLat, b.minLng),
          LatLng(b.maxLat, b.maxLng),
          LatLng(b.minLat, b.maxLng),
          LatLng(b.minLat, b.minLng),
        ],
        color: fillCor,
        borderColor: borderCor,
        borderStrokeWidth: 2.0,
      );
    }).toList();
  }

  List<Marker> _gerarMarcadoresSetores(LatLng anchor, List<SetorBuscaModel> setores) {
    return setores.map((s) {
      final centro = GridMath.celulaParaBounds(anchor, s.linha, s.coluna).centro;
      final badgeCor = s.isNaoVerificado
          ? Colors.amber.shade900
          : s.isEmBusca
              ? Colors.deepOrange.shade900
              : Colors.green.shade900;

      return Marker(
        point: centro,
        width: 18,
        height: 18,
        child: GestureDetector(
          onTap: () {
            if (_mapaPronto) {
              _mapController.move(centro, 17.0);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: badgeCor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 3, offset: Offset(0, 1))],
            ),
          ),
        ),
      );
    }).toList();
  }

  /// Linhas (não preenchidas) do grid de busca cobrindo só a área visível do
  /// mapa — leve mesmo com o mapa inteiro gradeado, já que desenha O(linhas +
  /// colunas) segmentos em vez de um polígono por célula. Some abaixo do
  /// zoom mínimo configurado (grid só é útil em zoom de busca a pé).
  List<Polyline> _gerarLinhasGrid(LatLng anchor) {
    if (_visibleBounds == null || _currentZoom < AppConstants.gridZoomMinimo) {
      return [];
    }

    final b = _visibleBounds!;
    final (linhaMin, colunaMin) = GridMath.pontoParaCelula(anchor, b.southWest);
    final (linhaMax, colunaMax) = GridMath.pontoParaCelula(anchor, b.northEast);

    const maxLinhasPorEixo = 40; // trava de segurança contra viewports muito largos
    final corLinha = Colors.white.withValues(alpha: 0.5);
    final linhas = <Polyline>[];

    for (int l = linhaMin; l <= linhaMax + 1 && (l - linhaMin) < maxLinhasPorEixo; l++) {
      final lat = GridMath.celulaParaBounds(anchor, l, colunaMin).minLat;
      linhas.add(Polyline(points: [LatLng(lat, b.west), LatLng(lat, b.east)], strokeWidth: 1.0, color: corLinha));
    }
    for (int c = colunaMin; c <= colunaMax + 1 && (c - colunaMin) < maxLinhasPorEixo; c++) {
      final lng = GridMath.celulaParaBounds(anchor, linhaMin, c).minLng;
      linhas.add(Polyline(points: [LatLng(b.south, lng), LatLng(b.north, lng)], strokeWidth: 1.0, color: corLinha));
    }
    return linhas;
  }

  void _focarNoSetor(SetorBuscaModel setor, LatLng anchor) {
    if (!_mapaPronto) return;
    final centro = GridMath.celulaParaBounds(anchor, setor.linha, setor.coluna).centro;
    _mapController.move(centro, 17.0);
  }

  /// Estado do toque no mapa: célula vazia -> ativa (NAOV); NAOV -> assume
  /// (BUSC, minha equipe); BUSC da minha equipe (ou qualquer uma, se admin)
  /// -> conclui (VERI); BUSC de outra equipe -> avisa sem chamar a API; VERI
  /// -> avisa que já terminou.
  Future<void> _onMapTap(LatLng anchor, LatLng tocado, List<SetorBuscaModel> setores) async {
    final l10n = AppLocalizations.of(context)!;
    final (linha, coluna) = GridMath.pontoParaCelula(anchor, tocado);
    final resgate = context.read<ResgateProvider>();
    final auth = context.read<AuthProvider>();
    final souAdmin = auth.usuarioLogado?.perfil == AppConstants.perfilAdmin;

    SetorBuscaModel? existente;
    for (final s in setores) {
      if (s.linha == linha && s.coluna == coluna) {
        existente = s;
        break;
      }
    }

    if (existente == null) {
      await resgate.ativarSetor(widget.idOcorrencia, linha, coluna, l10n);
      return;
    }

    if (existente.isNaoVerificado) {
      final minhaEq = resgate.minhaEquipe;
      await resgate.assumirSetor(existente.idSetor, minhaEq?.idEquipe, widget.idOcorrencia, l10n);
      return;
    }

    if (existente.isEmBusca) {
      final minhaEq = resgate.minhaEquipe;
      // Admin pode concluir qualquer setor (o backend já permite isso); para
      // as demais equipes, só quem assumiu pode concluir.
      final souDaEquipe = souAdmin || (minhaEq != null && existente.idEquipe == minhaEq.idEquipe);
      if (souDaEquipe) {
        await resgate.atualizarStatusSetor(existente.idSetor, 'VERI', widget.idOcorrencia, l10n);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.sectorAlreadySearchedByTeam(existente.identificacaoEquipe ?? l10n.otherTeamFallback))),
        );
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.sectorAlreadyVerified)),
      );
    }
  }

  void _avancarStatusOcorrencia(BuildContext context, String statusAtual) {
    final l10n = AppLocalizations.of(context)!;
    String proximoStatus;
    String titulo;
    switch (statusAtual) {
      case 'ABER':
        proximoStatus = 'BUSC';
        titulo = l10n.startTacticalSearchTitle;
        break;
      case 'BUSC':
        proximoStatus = 'LOCA';
        titulo = l10n.markVictimLocatedTitle;
        break;
      case 'LOCA':
        proximoStatus = 'ENCE';
        titulo = l10n.closeOccurrenceTitle;
        break;
      default:
        return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(
          l10n.advanceOccurrenceBody(
            OcorrenciaModel.descricaoStatusLocalizada(l10n, statusAtual),
            OcorrenciaModel.descricaoStatusLocalizada(l10n, proximoStatus),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: proximoStatus == 'ENCE' ? Colors.black87 : AppTheme.darkBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final resgate = context.read<ResgateProvider>();
              await resgate.atualizarStatusOcorrencia(widget.idOcorrencia, proximoStatus, l10n: l10n);
            },
            child: Text(l10n.confirmButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final resgate = context.watch<ResgateProvider>();
    final auth = context.watch<AuthProvider>();
    final souAdmin = auth.usuarioLogado?.perfil == AppConstants.perfilAdmin;
    final oc = resgate.ocorrenciaSelecionada;

    if (resgate.carregando && oc == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.occurrenceDetailsTitle),
          backgroundColor: AppTheme.darkBlue,
          foregroundColor: Colors.white,
          titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
        body: const Center(child: CircularProgressIndicator(color: AppTheme.darkBlue)),
      );
    }

    if (oc == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.occurrenceDetailsTitle),
          backgroundColor: AppTheme.darkBlue,
          foregroundColor: Colors.white,
          titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 60, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  resgate.erro ?? l10n.loadErrorFallback(widget.idOcorrencia),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retryButton),
                  onPressed: () {
                    resgate.carregarDetalhesOcorrencia(widget.idOcorrencia);
                  },
                )
              ],
            ),
          ),
        ),
      );
    }

    final pontoVitima = LatLng(
      oc.latitudeEmergencia != 0.0 ? oc.latitudeEmergencia : -25.4351,
      oc.longitudeEmergencia != 0.0 ? oc.longitudeEmergencia : -49.1587,
    );

    final String? obs = oc.observacoes;
    final List<SetorBuscaModel> listaSetores = oc.setores ?? [];
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.occurrenceNumber(oc.idOcorrencia)} - ${oc.statusOcorrenciaDescricaoLocalizada(l10n)}'),
        backgroundColor: AppTheme.darkBlue,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status & Ações da Ocorrência
            Card(
              color: scheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.statusLabel(oc.statusOcorrenciaDescricaoLocalizada(l10n)),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: scheme.onSecondaryContainer),
                          ),
                        ),
                        if (!oc.estaEncerrada) ...[
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.darkBlue,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(120, 36),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: Text(l10n.advanceStatusButton, style: const TextStyle(fontSize: 12)),
                            onPressed: () => _avancarStatusOcorrencia(context, oc.statusOcorrencia),
                          ),
                        ],
                      ],
                    ),
                    if (obs != null && obs.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(l10n.obsLabel(obs), style: const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Mapa Tático da Ocorrência
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.tacticalMapTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                if (_carregandoRota)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.darkBlue),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.tapGridHint,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Container(
              height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: pontoVitima,
                      initialZoom: 16.0,
                      minZoom: 4,
                      maxZoom: 19,
                      onMapReady: () {
                        if (mounted) {
                          setState(() {
                            _mapaPronto = true;
                            _visibleBounds = _mapController.camera.visibleBounds;
                            _currentZoom = _mapController.camera.zoom;
                          });
                        }
                      },
                      onPositionChanged: (camera, hasGesture) {
                        if (mounted) {
                          setState(() {
                            _visibleBounds = camera.visibleBounds;
                            _currentZoom = camera.zoom;
                          });
                        }
                      },
                      onTap: (tapPosition, latlng) => _onMapTap(pontoVitima, latlng, listaSetores),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.saferoute.app',
                      ),
                      PolylineLayer(polylines: _gerarLinhasGrid(pontoVitima)),
                      if (_rotaVitima.isNotEmpty)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: _rotaVitima,
                              strokeWidth: 4.0,
                              color: AppTheme.primaryGreen,
                            ),
                          ],
                        ),
                      if (listaSetores.isNotEmpty) ...[
                        PolygonLayer(
                          polygons: _gerarPoligonosSetores(pontoVitima, listaSetores),
                        ),
                        MarkerLayer(
                          markers: _gerarMarcadoresSetores(pontoVitima, listaSetores),
                        ),
                      ],
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: pontoVitima,
                            width: 60,
                            height: 60,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 4)],
                                    border: Border.all(color: AppTheme.sosRed, width: 2),
                                  ),
                                  child: const Icon(Icons.warning, color: AppTheme.sosRed, size: 24),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: AppTheme.sosRed,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text('SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 9)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Controles de Navegação no Mapa
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Column(
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'btnZoomIn',
                          backgroundColor: Colors.white,
                          onPressed: () {
                            if (_mapaPronto) {
                              final curr = _mapController.camera.zoom;
                              _mapController.move(_mapController.camera.center, curr + 1);
                            }
                          },
                          child: const Icon(Icons.add, color: AppTheme.darkBlue),
                        ),
                        const SizedBox(height: 6),
                        FloatingActionButton.small(
                          heroTag: 'btnZoomOut',
                          backgroundColor: Colors.white,
                          onPressed: () {
                            if (_mapaPronto) {
                              final curr = _mapController.camera.zoom;
                              _mapController.move(_mapController.camera.center, curr - 1);
                            }
                          },
                          child: const Icon(Icons.remove, color: AppTheme.darkBlue),
                        ),
                        const SizedBox(height: 6),
                        FloatingActionButton.small(
                          heroTag: 'btnCenterVitima',
                          backgroundColor: AppTheme.sosRed,
                          onPressed: () {
                            if (_mapaPronto) {
                              _mapController.move(pontoVitima, 16.0);
                            }
                          },
                          child: const Icon(Icons.my_location, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Dados da Vítima (endereço liberado durante resgate ativo)
            Text(l10n.protectedVictimDataTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.nameLabel(oc.nomeVitima ?? l10n.notInformed), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(l10n.emailLabel2(oc.emailVitima ?? l10n.notInformed)),
                    const SizedBox(height: 4),
                    Text(l10n.addressLabel2(oc.enderecoVitima ?? l10n.notInformed)),
                    const Divider(height: 20),
                    Text(l10n.registeredEmergencyContactsTitle, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    if (oc.contatosEmergencia == null || oc.contatosEmergencia!.isEmpty)
                      Text(l10n.noContactRegisteredByVictim, style: const TextStyle(color: Colors.grey))
                    else
                      ...oc.contatosEmergencia!.map((c) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                const Icon(Icons.phone, size: 16, color: AppTheme.primaryGreen),
                                const SizedBox(width: 8),
                                Text('${c.nomeContato}: ${c.telefoneContato}', style: const TextStyle(fontWeight: FontWeight.w500)),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Gestão Tática de Setores de Busca
            Text(l10n.searchSectorsTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 6),

            if (listaSetores.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.touch_app, color: Colors.grey, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        l10n.noSectorActivatedHint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...listaSetores.map((s) {
                Color cor;
                if (s.isNaoVerificado) {
                  cor = Colors.grey;
                } else if (s.isEmBusca) {
                  cor = AppTheme.warningOrange;
                } else {
                  cor = Colors.green;
                }

                final minhaEq = resgate.minhaEquipe;
                // Admin pode concluir qualquer setor (o backend já permite isso).
                final souDaEquipe = souAdmin || (s.idEquipe != null && minhaEq != null && s.idEquipe == minhaEq.idEquipe);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: cor.withValues(alpha: 0.2),
                          child: Text(s.codigoDisplay, style: TextStyle(fontWeight: FontWeight.bold, color: cor, fontSize: 10)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.sectorLabel(s.linha, s.coluna, s.statusSetorDescricaoLocalizada(l10n)),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.identificacaoEquipe != null ? l10n.teamLabel(s.identificacaoEquipe!) : l10n.waitingTeamLabel,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.center_focus_strong, color: AppTheme.darkBlue),
                          tooltip: l10n.focusSectorTooltip,
                          onPressed: () => _focarNoSetor(s, pontoVitima),
                        ),
                        const SizedBox(width: 6),
                        if (s.isNaoVerificado)
                          SizedBox(
                            width: 100,
                            height: 36,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () async {
                                final minhaEquipe = resgate.minhaEquipe;
                                await resgate.assumirSetor(s.idSetor, minhaEquipe?.idEquipe, oc.idOcorrencia, l10n);
                              },
                              child: Text(l10n.assumeButton, style: const TextStyle(fontSize: 12)),
                            ),
                          )
                        else if (s.isEmBusca && souDaEquipe)
                          SizedBox(
                            width: 100,
                            height: 36,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () async {
                                await resgate.atualizarStatusSetor(s.idSetor, 'VERI', oc.idOcorrencia, l10n);
                              },
                              child: Text(l10n.completeButton, style: const TextStyle(fontSize: 12)),
                            ),
                          )
                        else if (s.isEmBusca)
                          SizedBox(
                            width: 90,
                            child: Text(
                              l10n.searchedByOtherTeam,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          )
                        else
                          const Icon(Icons.check_circle, color: Colors.green, size: 28),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
