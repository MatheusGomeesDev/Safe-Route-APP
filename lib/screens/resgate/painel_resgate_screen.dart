import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resgate_provider.dart';
import '../auth/login_screen.dart';
import 'detalhes_ocorrencia_screen.dart';

class PainelResgateScreen extends StatefulWidget {
  const PainelResgateScreen({super.key});

  @override
  State<PainelResgateScreen> createState() => _PainelResgateScreenState();
}

class _PainelResgateScreenState extends State<PainelResgateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResgateProvider>().carregarOcorrenciasAtivas();
      context.read<ResgateProvider>().carregarEquipes();
    });
  }

  Color _getCorStatus(String status) {
    switch (status) {
      case 'ABER':
        return AppTheme.sosRed;
      case 'BUSC':
        return AppTheme.warningOrange;
      case 'LOCA':
        return Colors.blue;
      case 'ENCE':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getTextoStatus(String status) {
    switch (status) {
      case 'ABER':
        return 'Aberta (SOS)';
      case 'BUSC':
        return 'Em Busca';
      case 'LOCA':
        return 'Pessoa Localizada';
      case 'ENCE':
        return 'Encerrada';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final resgate = context.watch<ResgateProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel Tático de Resgate'),
        backgroundColor: AppTheme.darkBlue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => resgate.carregarOcorrenciasAtivas(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: resgate.carregando
          ? const Center(child: CircularProgressIndicator(color: AppTheme.darkBlue))
          : RefreshIndicator(
              onRefresh: () => resgate.carregarOcorrenciasAtivas(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shield, color: AppTheme.darkBlue, size: 30),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Equipe: ${resgate.minhaEquipe?.identificacaoEquipe ?? "Socorrista Autorizado"}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBlue),
                                ),
                                const Text(
                                  'Acesso restrito ao centro de operações SAR (RF10, RN03)',
                                  style: TextStyle(fontSize: 12, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Ocorrências de Emergência Ativas',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    if (resgate.ocorrencias.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_outline, size: 60, color: Colors.green),
                              SizedBox(height: 12),
                              Text(
                                'Nenhuma ocorrência ativa no momento.',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              Text('Todas as áreas e trilhas estão seguras.', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          itemCount: resgate.ocorrencias.length,
                          itemBuilder: (ctx, i) {
                            final oc = resgate.ocorrencias[i];
                            final corStatus = _getCorStatus(oc.statusOcorrencia);

                            return Card(
                              elevation: 3,
                              margin: const EdgeInsets.only(bottom: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => DetalhesOcorrenciaScreen(idOcorrencia: oc.idOcorrencia),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  color: corStatus,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Ocorrência #${oc.idOcorrencia}',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: corStatus.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              _getTextoStatus(oc.statusOcorrencia),
                                              style: TextStyle(
                                                color: corStatus,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          const Icon(Icons.person, size: 16, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Vítima: ${oc.nomeVitima ?? "Trilheiro"}',
                                            style: const TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.terrain, size: 16, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text('Local: ${oc.trilhaRegiao ?? "Região remota"}'),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.gps_fixed, size: 16, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Coordenadas: ${oc.latitudeEmergencia.toStringAsFixed(4)}, ${oc.longitudeEmergencia.toStringAsFixed(4)}',
                                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 20),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            icon: const Icon(Icons.map, size: 18),
                                            label: const Text('ABRIR MAPA TÁTICO'),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) => DetalhesOcorrenciaScreen(idOcorrencia: oc.idOcorrencia),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
