import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/atividade_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../auth/login_screen.dart';
import '../../trilheiro/contatos_screen.dart';

class VoceTab extends StatefulWidget {
  const VoceTab({super.key});

  @override
  State<VoceTab> createState() => _VoceTabState();
}

class _VoceTabState extends State<VoceTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().carregarPerfilCompleto();
      context.read<AtividadeProvider>().carregarAtividadeAtivaEHistorico();
    });
  }

  String _descricaoPerfil(String? perfil) {
    switch (perfil) {
      case AppConstants.perfilResgate:
        return 'Equipe de Resgate';
      case AppConstants.perfilAdmin:
        return 'Administrador';
      default:
        return 'Trilheiro';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final ativ = context.watch<AtividadeProvider>();
    final usuario = auth.usuarioLogado;
    final concluidas = ativ.historico.where((h) => h.estaFinalizada).length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => auth.carregarPerfilCompleto(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppTheme.lightGreen,
                  child: Text(
                    usuario?.nome.isNotEmpty == true ? usuario!.nome[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        usuario?.nome ?? '',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.beige,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _descricaoPerfil(usuario?.perfil),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(child: _statTile('Trilhas concluídas', '$concluidas')),
                const SizedBox(width: 12),
                Expanded(child: _statTile('No histórico', '${ativ.historico.length}')),
              ],
            ),

            const SizedBox(height: 24),
            const Text('Meus Dados', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  _dadoTile(Icons.email_outlined, 'E-mail de login', usuario?.emailLogin),
                  const Divider(height: 1),
                  _dadoTile(Icons.location_city_outlined, 'Cidade', usuario?.cidade),
                  const Divider(height: 1),
                  _dadoTile(Icons.map_outlined, 'Estado', usuario?.estado),
                  const Divider(height: 1),
                  _dadoTile(Icons.home_outlined, 'Endereço (protegido)', usuario?.endereco),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.contact_phone_outlined, color: AppTheme.primaryGreen),
                title: const Text('Contatos de Emergência'),
                subtitle: const Text('Até 3 contatos para acionamento em caso de SOS'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContatosScreen()));
                },
              ),
            ),

            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.sosRed, side: const BorderSide(color: AppTheme.sosRed)),
              icon: const Icon(Icons.logout),
              label: const Text('SAIR DA CONTA'),
              onPressed: () async {
                await auth.logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String valor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.beige,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(valor, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _dadoTile(IconData icon, String label, String? valor) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryGreen),
      title: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      subtitle: Text(
        (valor == null || valor.isEmpty) ? 'Não informado' : valor,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textDark),
      ),
    );
  }
}
