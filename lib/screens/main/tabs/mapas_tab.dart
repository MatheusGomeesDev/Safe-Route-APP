import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/services/gps_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/ponto_visual.dart';
import '../../../models/ponto_colaborativo_model.dart';
import '../../../providers/pontos_provider.dart';
import '../../trilheiro/novo_ponto_dialog.dart';
import '../../trilheiro/pontos_screen.dart';

class _FiltroPonto {
  final String codigo;
  final String label;
  const _FiltroPonto(this.codigo, this.label);
}

const _filtros = [
  _FiltroPonto('AGUA', 'Água'),
  _FiltroPonto('CACH', 'Cachoeira'),
  _FiltroPonto('ABRG', 'Abrigo'),
  _FiltroPonto('PERG', 'Perigo'),
  _FiltroPonto('DESM', 'Deslizamento'),
  _FiltroPonto('BLOQ', 'Bloqueio'),
  _FiltroPonto('ALTC', 'Alt. de Caminho'),
];

class MapasTab extends StatefulWidget {
  const MapasTab({super.key});

  @override
  State<MapasTab> createState() => _MapasTabState();
}

class _MapasTabState extends State<MapasTab> {
  final MapController _mapController = MapController();
  final Set<String> _tiposAtivos = _filtros.map((f) => f.codigo).toSet();
  LatLng _centroAtual = const LatLng(-25.4284, -49.2733); // Curitiba padrão

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<PontosProvider>().carregarPontos();
      final pos = await GpsService.obterPosicaoAtual();
      if (pos != null && mounted) {
        setState(() => _centroAtual = LatLng(pos.latitude, pos.longitude));
        _mapController.move(_centroAtual, 14.0);
      }
    });
  }

  void _mostrarDetalhesPonto(PontoColaborativoModel p) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        final visual = PontoVisual.de(p.tipoPonto);
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(backgroundColor: visual.cor.withValues(alpha: 0.15), child: Icon(visual.icon, color: visual.cor)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      p.tipoPontoDescricao ?? p.tipoPonto,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                  ),
                ],
              ),
              if (p.descricao != null && p.descricao!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(p.descricao!, style: const TextStyle(fontSize: 14, color: AppTheme.textDark)),
              ],
              const SizedBox(height: 10),
              Text('Registrado por: ${p.nomeUsuario ?? "Anônimo"}', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            ],
          ),
        );
      },
    );
  }

  void _abrirNovoPonto() {
    showDialog(context: context, builder: (_) => NovoPontoDialog(posicao: _centroAtual));
  }

  @override
  Widget build(BuildContext context) {
    final pontosProv = context.watch<PontosProvider>();
    final pontosVisiveis = pontosProv.pontos.where((p) => _tiposAtivos.contains(p.tipoPonto)).toList();

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _centroAtual,
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.saferoute.app',
              ),
              MarkerLayer(
                markers: pontosVisiveis.map((p) {
                  final visual = PontoVisual.de(p.tipoPonto);
                  return Marker(
                    point: LatLng(p.latitude, p.longitude),
                    width: 38,
                    height: 38,
                    child: GestureDetector(
                      onTap: () => _mostrarDetalhesPonto(p),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: visual.cor, width: 1.5),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                        ),
                        child: Icon(visual.icon, color: visual.cor, size: 20),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // Barra superior: busca "fake" + ação de lista
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.explore_outlined, color: AppTheme.primaryGreen, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text('Pontos de interesse na trilha', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: IconButton(
                      icon: const Icon(Icons.list, color: AppTheme.primaryGreen),
                      tooltip: 'Ver em lista',
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PontosScreen()));
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Chips de filtro por tipo de ponto
          Positioned(
            top: 76,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _filtros.map((f) {
                  final ativo = _tiposAtivos.contains(f.codigo);
                  final visual = PontoVisual.de(f.codigo);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(f.label),
                      avatar: Icon(visual.icon, size: 16, color: ativo ? Colors.white : visual.cor),
                      selected: ativo,
                      showCheckmark: false,
                      selectedColor: AppTheme.primaryGreen,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(color: ativo ? Colors.white : AppTheme.textDark, fontSize: 12),
                      onSelected: (sel) {
                        setState(() {
                          if (sel) {
                            _tiposAtivos.add(f.codigo);
                          } else {
                            _tiposAtivos.remove(f.codigo);
                          }
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Positioned(
            right: 16,
            bottom: 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'btnMapasGPS',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryGreen,
                  onPressed: () => _mapController.move(_centroAtual, 15.0),
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: 'btnMapasNovoPonto',
                  backgroundColor: AppTheme.primaryGreen,
                  onPressed: _abrirNovoPonto,
                  child: const Icon(Icons.add_location_alt),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
