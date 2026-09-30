import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ocorrencia_model.dart';
import '../../models/setor_busca_model.dart';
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

  /// Calcula os limites (bounding box) do quadrante [i] dentro de um grid
  /// de busca com [total] setores, centrado em [center].
  ///
  /// O grid é calculado apenas pela posição do setor na lista (nunca pelo
  /// texto de `codigoBloco`), o que evita que códigos fora do padrão
  /// A1/A2/B1/B2 (ou substrings coincidentes, ex: "A10" contém "A1")
  /// façam quadrantes se sobreporem ou saírem do lugar.
  _SetorBounds _boundsDoSetor(LatLng center, int i, int total) {
    const delta = 0.007; // ~750m por quadrante para cobrir a área de busca
    final colunas = math.sqrt(total).ceil().clamp(1, total);
    final linhas = (total / colunas).ceil();
    final linha = i ~/ colunas;
    final coluna = i % colunas;

    // Centraliza o grid inteiro sobre o ponto da vítima.
    final topo = center.latitude + (linhas * delta) / 2;
    final esquerda = center.longitude - (colunas * delta) / 2;

    final maxLat = topo - linha * delta;
    final minLat = maxLat - delta;
    final minLng = esquerda + coluna * delta;
    final maxLng = minLng + delta;

    return _SetorBounds(minLat: minLat, maxLat: maxLat, minLng: minLng, maxLng: maxLng);
  }

  List<Polygon> _gerarPoligonosSetores(LatLng center, List<SetorBuscaModel> setores) {
    final polygons = <Polygon>[];

    for (int i = 0; i < setores.length; i++) {
      final s = setores[i];
      final b = _boundsDoSetor(center, i, setores.length);
      final minLat = b.minLat, maxLat = b.maxLat, minLng = b.minLng, maxLng = b.maxLng;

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

      polygons.add(
        Polygon(
          points: [
            LatLng(maxLat, minLng),
            LatLng(maxLat, maxLng),
            LatLng(minLat, maxLng),
            LatLng(minLat, minLng),
          ],
          color: fillCor,
          borderColor: borderCor,
          borderStrokeWidth: 3.0,
        ),
      );
    }
    return polygons;
  }

  List<Marker> _gerarMarcadoresSetores(LatLng center, List<SetorBuscaModel> setores) {
    final markers = <Marker>[];

    for (int i = 0; i < setores.length; i++) {
      final s = setores[i];
      final b = _boundsDoSetor(center, i, setores.length);
      final cLat = (b.minLat + b.maxLat) / 2;
      final cLng = (b.minLng + b.maxLng) / 2;

      Color badgeCor = s.isNaoVerificado
          ? Colors.amber.shade900
          : s.isEmBusca
              ? Colors.deepOrange.shade900
              : Colors.green.shade900;

      markers.add(
        Marker(
          point: LatLng(cLat, cLng),
          width: 90,
          height: 32,
          child: GestureDetector(
            onTap: () {
              if (_mapaPronto) {
                _mapController.move(LatLng(cLat, cLng), 16.0);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: badgeCor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2))],
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Center(
                child: Text(
                  s.codigoBloco,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return markers;
  }

  void _focarNoSetor(LatLng center, String codigo, int i, int total) {
    if (!_mapaPronto) return;
    final b = _boundsDoSetor(center, i, total);
    final cLat = (b.minLat + b.maxLat) / 2;
    final cLng = (b.minLng + b.maxLng) / 2;
    _mapController.move(LatLng(cLat, cLng), 16.0);
  }

  void _modalDividirSetores(BuildContext context) {
    final blocosCtrl = TextEditingController(text: 'A1, A2, B1, B2');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dividir Área em Setores'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informe os códigos dos quadrantes/setores separados por vírgula:',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: blocosCtrl,
              decoration: const InputDecoration(
                labelText: 'Códigos dos Quadrantes',
                hintText: 'Ex: A1, A2, B1, B2',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.darkBlue),
            onPressed: () async {
              final lista = blocosCtrl.text
                  .split(',')
                  .map((s) => s.trim().toUpperCase())
                  .where((s) => s.isNotEmpty)
                  .toList();

              if (lista.isEmpty) return;
              Navigator.of(ctx).pop();

              final resgate = context.read<ResgateProvider>();
              final ok = await resgate.dividirAreaEmSetores(widget.idOcorrencia, lista);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(resgate.erro ?? 'Erro ao criar setores')),
                );
              }
            },
            child: const Text('CRIAR SETORES'),
          ),
        ],
      ),
    );
  }

  void _avancarStatusOcorrencia(BuildContext context, String statusAtual) {
    String proximoStatus;
    String titulo;
    switch (statusAtual) {
      case 'ABER':
        proximoStatus = 'BUSC';
        titulo = 'Iniciar Busca Tática?';
        break;
      case 'BUSC':
        proximoStatus = 'LOCA';
        titulo = 'Marcar Vítima como Localizada?';
        break;
      case 'LOCA':
        proximoStatus = 'ENCE';
        titulo = 'Encerrar Ocorrência?';
        break;
      default:
        return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(
          'Deseja avançar a ocorrência de ${OcorrenciaModel.descricaoStatus(statusAtual)} '
          'para ${OcorrenciaModel.descricaoStatus(proximoStatus)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: proximoStatus == 'ENCE' ? Colors.black87 : AppTheme.darkBlue,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final resgate = context.read<ResgateProvider>();
              await resgate.atualizarStatusOcorrencia(widget.idOcorrencia, proximoStatus);
            },
            child: const Text('CONFIRMAR'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resgate = context.watch<ResgateProvider>();
    final oc = resgate.ocorrenciaSelecionada;

    if (resgate.carregando && oc == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detalhes da Ocorrência'),
          backgroundColor: AppTheme.darkBlue,
        ),
        body: const Center(child: CircularProgressIndicator(color: AppTheme.darkBlue)),
      );
    }

    if (oc == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detalhes da Ocorrência'),
          backgroundColor: AppTheme.darkBlue,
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
                  resgate.erro ?? 'Não foi possível carregar os dados da ocorrência #${widget.idOcorrencia}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar Novamente'),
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

    return Scaffold(
      appBar: AppBar(
        title: Text('Ocorrência #${oc.idOcorrencia} - ${oc.statusOcorrenciaDescricao}'),
        backgroundColor: AppTheme.darkBlue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status & Ações da Ocorrência
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'STATUS: ${oc.statusOcorrenciaDescricao}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkBlue),
                        ),
                        if (!oc.estaEncerrada)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.darkBlue,
                              minimumSize: const Size(120, 36),
                            ),
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: const Text('AVANÇAR STATUS', style: TextStyle(fontSize: 12)),
                            onPressed: () => _avancarStatusOcorrencia(context, oc.statusOcorrencia),
                          ),
                      ],
                    ),
                    if (obs != null && obs.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Obs: $obs', style: const TextStyle(fontStyle: FontStyle.italic)),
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
                const Text('Mapa Tático & Localização da Vítima', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                if (_carregandoRota)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.darkBlue),
                  ),
              ],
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
                      initialZoom: 14.5,
                      minZoom: 4,
                      maxZoom: 18,
                      onMapReady: () {
                        if (mounted) {
                          setState(() {
                            _mapaPronto = true;
                          });
                        }
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.saferoute.app',
                      ),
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
                              _mapController.move(pontoVitima, 15.0);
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
            const Text('Dados da Vítima (Protegidos)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nome: ${oc.nomeVitima ?? "Não informado"}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('E-mail: ${oc.emailVitima ?? "Não informado"}'),
                    const SizedBox(height: 4),
                    Text('Endereço: ${oc.enderecoVitima ?? "Não informado"}'),
                    const Divider(height: 20),
                    const Text('Contatos de Emergência Cadastrados:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    if (oc.contatosEmergencia == null || oc.contatosEmergencia!.isEmpty)
                      const Text('Nenhum contato cadastrado pela vítima.', style: TextStyle(color: Colors.grey))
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Setores de Busca', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                TextButton.icon(
                  icon: const Icon(Icons.grid_view, size: 16),
                  label: const Text('Dividir Setores'),
                  onPressed: () => _modalDividirSetores(context),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (listaSetores.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Column(
                      children: [
                        const Text('Nenhum setor de busca criado ainda.'),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('CRIAR SETORES (A1, A2...)'),
                          onPressed: () => _modalDividirSetores(context),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...listaSetores.asMap().entries.map((entry) {
                final i = entry.key;
                final s = entry.value;
                Color cor;
                if (s.isNaoVerificado) {
                  cor = Colors.grey;
                } else if (s.isEmBusca) {
                  cor = AppTheme.warningOrange;
                } else {
                  cor = Colors.green;
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: cor.withValues(alpha: 0.2),
                          child: Text(s.codigoBloco, style: TextStyle(fontWeight: FontWeight.bold, color: cor)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bloco ${s.codigoBloco} - ${s.statusSetorDescricaoOuCodigo}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.identificacaoEquipe != null ? 'Equipe: ${s.identificacaoEquipe}' : 'Aguardando equipe',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.center_focus_strong, color: AppTheme.darkBlue),
                          tooltip: 'Focar quadrante no mapa',
                          onPressed: () => _focarNoSetor(pontoVitima, s.codigoBloco, i, listaSetores.length),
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
                                final minhaEq = resgate.minhaEquipe;
                                await resgate.assumirSetor(s.idSetor, minhaEq?.idEquipe, oc.idOcorrencia);
                              },
                              child: const Text('ASSUMIR', style: TextStyle(fontSize: 12)),
                            ),
                          )
                        else if (s.isEmBusca)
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
                                await resgate.atualizarStatusSetor(s.idSetor, 'VERI', oc.idOcorrencia);
                              },
                              child: const Text('CONCLUIR', style: TextStyle(fontSize: 12)),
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

class _SetorBounds {
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  const _SetorBounds({
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
  });
}

