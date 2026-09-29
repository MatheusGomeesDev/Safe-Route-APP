import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/atividade_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ocorrencia_provider.dart';
import '../auth/login_screen.dart';
import 'contatos_screen.dart';
import 'mapa_trilha_screen.dart';
import 'pontos_screen.dart';
import 'preparar_atividade_screen.dart';

class HomeTrilheiroScreen extends StatefulWidget {
  const HomeTrilheiroScreen({super.key});

  @override
  State<HomeTrilheiroScreen> createState() => _HomeTrilheiroScreenState();
}

class _HomeTrilheiroScreenState extends State<HomeTrilheiroScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AtividadeProvider>().carregarAtividadeAtivaEHistorico();
    });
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
          'Suas coordenadas GPS atuais serão capturadas e enviadas imediatamente para a central de busca e salvamento.\n\nSe você estiver sem internet, o alerta será gravado como PENDENTE e enviado na primeira reconexão (RN05).',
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

              if (!mounted) return;
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(
                    ocorrencia.statusEnvioSos == 'PENDENTE'
                        ? 'Alerta Gravado Localmente'
                        : 'SOS Enviado!',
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
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('CONFIRMAR SOS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final ativProvider = context.watch<AtividadeProvider>();
    final ativ = ativProvider.atividadeAtiva;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SafeRoute'),
        actions: [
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
      body: RefreshIndicator(
        onRefresh: () => ativProvider.carregarAtividadeAtivaEHistorico(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Saudação ao Usuário
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppTheme.lightGreen,
                    child: Text(
                      auth.usuarioLogado?.nome.isNotEmpty == true
                          ? auth.usuarioLogado!.nome[0].toUpperCase()
                          : 'T',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Olá, ${auth.usuarioLogado?.nome ?? "Trilheiro"}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Pronto para a próxima aventura?',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Card de Status da Atividade
              if (ativ != null) ...[
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ativ.estaEmAndamento ? 'TRILHA EM ANDAMENTO' : 'ATIVIDADE PREPARADA',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: ativ.estaEmAndamento ? AppTheme.primaryGreen : AppTheme.warningOrange,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: ativ.estaEmAndamento ? AppTheme.lightGreen : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                ativ.statusAtividade,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: ativ.estaEmAndamento ? AppTheme.primaryGreen : Colors.orange.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          ativ.trilhaRegiao,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.people_outline, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text('${ativ.quantidadeParticipantes} participantes'),
                            const SizedBox(width: 16),
                            const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text('Previsão: ${ativ.previsaoRetorno.hour.toString().padLeft(2, "0")}:${ativ.previsaoRetorno.minute.toString().padLeft(2, "0")}'),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (ativ.estaPreparada) ...[
                          ElevatedButton.icon(
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('INICIAR TRILHA'),
                            onPressed: () async {
                              final ok = await ativProvider.iniciarAtividade();
                              if (ok && mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const MapaTrilhaScreen()),
                                );
                              }
                            },
                          ),
                        ] else if (ativ.estaEmAndamento) ...[
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.map_outlined),
                                  label: const Text('VER MAPA'),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const MapaTrilhaScreen()),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 1,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(foregroundColor: AppTheme.sosRed, side: const BorderSide(color: AppTheme.sosRed)),
                                  onPressed: () => _confirmarSos(context, ativ.idAtividade),
                                  child: const Text('SOS'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(Icons.terrain, size: 50, color: AppTheme.primaryGreen),
                        const SizedBox(height: 12),
                        const Text(
                          'Nenhuma atividade em andamento',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Prepare sua trilha antes de sair para garantir que os dados essenciais e contatos fiquem salvos.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add_location_alt_outlined),
                          label: const Text('PREPARAR NOVA ATIVIDADE'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const PrepararAtividadeScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),
              const Text(
                'Acesso Rápido',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildMenuCard(
                      icon: Icons.contact_phone_outlined,
                      titulo: 'Contatos de Emergência',
                      subtitulo: 'Até 3 contatos (RN01)',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ContatosScreen()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMenuCard(
                      icon: Icons.pin_drop_outlined,
                      titulo: 'Pontos Colaborativos',
                      subtitulo: 'Água, abrigo e perigos',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const PontosScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const Text(
                'Histórico de Atividades',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (ativProvider.historico.isEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('Nenhuma atividade finalizada ainda.', style: TextStyle(color: Colors.grey)),
                  ),
                ),
              ] else ...[
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ativProvider.historico.length,
                  itemBuilder: (ctx, i) {
                    final h = ativProvider.historico[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.lightGreen,
                          child: Icon(Icons.hiking, color: AppTheme.primaryGreen),
                        ),
                        title: Text(h.trilhaRegiao, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Data: ${h.horarioInicio.day}/${h.horarioInicio.month}/${h.horarioInicio.year} - ${h.statusAtividade}'),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppTheme.primaryGreen, size: 28),
              const SizedBox(height: 10),
              Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(subtitulo, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
