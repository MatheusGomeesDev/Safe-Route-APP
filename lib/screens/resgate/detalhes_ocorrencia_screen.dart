import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/resgate_provider.dart';

class DetalhesOcorrenciaScreen extends StatefulWidget {
  final int idOcorrencia;

  const DetalhesOcorrenciaScreen({super.key, required this.idOcorrencia});

  @override
  State<DetalhesOcorrenciaScreen> createState() => _DetalhesOcorrenciaScreenState();
}

class _DetalhesOcorrenciaScreenState extends State<DetalhesOcorrenciaScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResgateProvider>().carregarDetalhesOcorrencia(widget.idOcorrencia);
    });
  }

  void _modalDividirSetores(BuildContext context) {
    final blocosCtrl = TextEditingController(text: 'A1, A2, B1, B2');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dividir Área em Setores (RF12)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informe os códigos dos blocos/setores separados por vírgula:',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: blocosCtrl,
              decoration: const InputDecoration(
                labelText: 'Códigos dos Blocos',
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
            onPressed: () async {
              final lista = blocosCtrl.text
                  .split(',')
                  .map((s) => s.trim().toUpperCase())
                  .where((s) => s.isNotEmpty)
                  .toList();

              if (lista.isEmpty) return;
              Navigator.of(ctx).pop();

              final resgate = context.read<ResgateProvider>();
              await resgate.dividirAreaEmSetores(widget.idOcorrencia, lista);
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
        titulo = 'Iniciar Busca Tática (BUSC)?';
        break;
      case 'BUSC':
        proximoStatus = 'LOCA';
        titulo = 'Marcar Vítima como Localizada (LOCA)?';
        break;
      case 'LOCA':
        proximoStatus = 'ENCE';
        titulo = 'Encerrar Ocorrência (ENCE)?';
        break;
      default:
        return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text('Deseja avançar a ocorrência de $statusAtual para $proximoStatus (RN06)?'),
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

    if (resgate.carregando || oc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhes da Ocorrência')),
        body: const Center(child: CircularProgressIndicator(color: AppTheme.darkBlue)),
      );
    }

    final pontoVitima = LatLng(oc.latitudeEmergencia, oc.longitudeEmergencia);

    return Scaffold(
      appBar: AppBar(
        title: Text('Ocorrência #${oc.idOcorrencia} - ${oc.statusOcorrencia}'),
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
                          'STATUS: ${oc.statusOcorrencia}',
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
                    if (oc.observacoes != null && oc.observacoes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Obs: ${oc.observacoes}', style: const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Mapa Tático da Ocorrência (RF11)
            const Text('Mapa Tático & Localização da Vítima (RF11)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Container(
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              clipBehavior: Clip.antiAlias,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: pontoVitima,
                  initialZoom: 15.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.saferoute.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: pontoVitima,
                        width: 50,
                        height: 50,
                        child: const Column(
                          children: [
                            Icon(Icons.warning, color: AppTheme.sosRed, size: 36),
                            Text('SOS', style: TextStyle(color: AppTheme.sosRed, fontWeight: FontWeight.bold, fontSize: 10)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Dados da Vítima (RN03: endereço liberado durante resgate ativo)
            const Text('Dados da Vítima (Protegidos - RN03)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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
                    Text('Endereço: ${oc.enderecoVitima ?? "Não informado (Liberado via RN03)"}'),
                    const Divider(height: 20),
                    const Text('Contatos de Emergência Cadastrados (RF02):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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

            // Gestão Tática de Setores de Busca (RF12, RF13, RF14)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Setores de Busca (RF12, RF13)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                TextButton.icon(
                  icon: const Icon(Icons.grid_view, size: 16),
                  label: const Text('Dividir Setores'),
                  onPressed: () => _modalDividirSetores(context),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (oc.setores == null || oc.setores!.isEmpty)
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
              ...oc.setores!.map((s) {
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
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cor.withOpacity(0.2),
                      child: Text(s.codigoBloco, style: TextStyle(fontWeight: FontWeight.bold, color: cor)),
                    ),
                    title: Text('Bloco ${s.codigoBloco} - ${s.statusSetorDescricao ?? s.statusSetor}'),
                    subtitle: Text(s.identificacaoEquipe != null ? 'Equipe: ${s.identificacaoEquipe}' : 'Aguardando atribuição de equipe'),
                    trailing: s.isNaoVerificado
                        ? OutlinedButton(
                            child: const Text('ASSUMIR'),
                            onPressed: () async {
                              final minhaEq = resgate.minhaEquipe;
                              if (minhaEq != null) {
                                await resgate.assumirSetor(s.idSetor, minhaEq.idEquipe, oc.idOcorrencia);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Você não está vinculado a uma equipe')),
                                );
                              }
                            },
                          )
                        : s.isEmBusca
                            ? ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                child: const Text('CONCLUIR'),
                                onPressed: () async {
                                  await resgate.atualizarStatusSetor(s.idSetor, 'VERI', oc.idOcorrencia);
                                },
                              )
                            : const Icon(Icons.check_circle, color: Colors.green),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
