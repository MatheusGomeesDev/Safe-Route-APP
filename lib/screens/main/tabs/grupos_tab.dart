import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/equipe_resgate_model.dart';
import '../../../models/ocorrencia_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/grupos_provider.dart';
import '../../resgate/detalhes_ocorrencia_screen.dart';

class GruposTab extends StatefulWidget {
  const GruposTab({super.key});

  @override
  State<GruposTab> createState() => _GruposTabState();
}

class _GruposTabState extends State<GruposTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
  }

  Future<void> _carregar() async {
    final grupos = context.read<GruposProvider>();
    await grupos.carregarTudo();
    if (mounted && grupos.erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(grupos.erro!),
          backgroundColor: AppTheme.sosRed,
        ),
      );
    }
  }

  bool get _souAutorizadoBusca {
    final perfil = context.read<AuthProvider>().usuarioLogado?.perfil;
    return perfil == AppConstants.perfilResgate || perfil == AppConstants.perfilAdmin;
  }

  bool _souLiderOuStaff(EquipeResgateModel equipe) {
    if (_souAutorizadoBusca) return true;
    final idUsuario = context.read<AuthProvider>().usuarioLogado?.idUsuario;
    return equipe.idUsuarioLider != null && equipe.idUsuarioLider == idUsuario;
  }

  Color _corStatusOcorrencia(String status) {
    switch (status) {
      case 'ABER':
        return AppTheme.sosRed;
      case 'BUSC':
        return AppTheme.warningOrange;
      case 'LOCA':
        return Colors.blue;
      default:
        return AppTheme.textMuted;
    }
  }

  void _abrirCriarGrupo() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Criar Grupo de Busca'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Identificação da equipe', hintText: 'Ex: Equipe SAR Alpha'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('CANCELAR')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final nav = Navigator.of(ctx);
              final ok = await context.read<GruposProvider>().criarEquipe(controller.text);
              if (ok) nav.pop();
            },
            child: const Text('CRIAR'),
          ),
        ],
      ),
    );
  }

  void _abrirSolicitacoes(EquipeResgateModel equipe) {
    context.read<GruposProvider>().carregarSolicitacoes(equipe.idEquipe);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (ctx) {
        return Consumer<GruposProvider>(
          builder: (ctx, grupos, _) {
            final solicitacoes = grupos.solicitacoesDaEquipe(equipe.idEquipe).where((s) => s.estaPendente).toList();
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Solicitações — ${equipe.identificacaoEquipe}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (solicitacoes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('Nenhuma solicitação pendente.', style: TextStyle(color: AppTheme.textMuted)),
                    )
                  else
                    ...solicitacoes.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(child: Text(s.nomeUsuario ?? 'Usuário', style: const TextStyle(fontWeight: FontWeight.w600))),
                              IconButton(
                                icon: const Icon(Icons.close, color: AppTheme.sosRed),
                                onPressed: () => grupos.recusarSolicitacao(s.idMembro, equipe.idEquipe),
                              ),
                              IconButton(
                                icon: const Icon(Icons.check_circle, color: AppTheme.primaryGreen),
                                onPressed: () => grupos.aprovarSolicitacao(s.idMembro, equipe.idEquipe),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final grupos = context.watch<GruposProvider>();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _carregar,
        child: grupos.carregando && grupos.ocorrencias.isEmpty
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Grupos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                      if (_souAutorizadoBusca)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Criar Grupo'),
                          onPressed: _abrirCriarGrupo,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (grupos.minhaEquipe != null) ...[
                    Card(
                      color: AppTheme.lightGreen,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.shield, color: AppTheme.primaryDark, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Minha equipe: ${grupos.minhaEquipe!.identificacaoEquipe}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                                  Text('${grupos.minhaEquipe!.membros?.length ?? 0} membro(s) aprovado(s)',
                                      style: const TextStyle(fontSize: 12, color: AppTheme.primaryDark)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  const Text('Ocorrências Ativas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  const SizedBox(height: 10),
                  if (grupos.ocorrencias.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(Icons.check_circle_outline, size: 44, color: AppTheme.primaryGreen),
                            SizedBox(height: 10),
                            Text('Nenhuma ocorrência ativa no momento.', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('Todas as áreas e trilhas estão seguras.', style: TextStyle(color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                    )
                  else
                    ...grupos.ocorrencias.map((oc) => _buildOcorrenciaCard(oc)),

                  const SizedBox(height: 24),
                  const Text('Equipes de Busca', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  const SizedBox(height: 10),
                  if (grupos.equipes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text('Nenhum grupo de busca criado ainda.', style: TextStyle(color: AppTheme.textMuted)),
                    )
                  else
                    ...grupos.equipes.map((eq) => _buildEquipeCard(eq, grupos)),
                ],
              ),
      ),
    );
  }

  Widget _buildOcorrenciaCard(OcorrenciaModel oc) {
    final corStatus = _corStatusOcorrencia(oc.statusOcorrencia);
    final grupos = context.read<GruposProvider>();
    final podeVerMapa = _souAutorizadoBusca || grupos.souMembroAprovado();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: corStatus, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text('Ocorrência #${oc.idOcorrencia}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: corStatus.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text(oc.statusOcorrenciaDescricao, style: TextStyle(color: corStatus, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Vítima: ${oc.nomeVitima ?? "Trilheiro"}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('Local: ${oc.trilhaRegiao ?? "Região remota"}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            if (podeVerMapa) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.map, size: 18),
                  label: const Text('VER MAPA TÁTICO'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DetalhesOcorrenciaScreen(idOcorrencia: oc.idOcorrencia)),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEquipeCard(EquipeResgateModel eq, GruposProvider grupos) {
    final souMembroDesta = grupos.minhaEquipe?.idEquipe == eq.idEquipe;
    final jaSolicitei = grupos.jaSolicitouEntrada(eq.idEquipe);
    final souGerente = _souLiderOuStaff(eq);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: souGerente ? () => _abrirSolicitacoes(eq) : null,
        leading: const CircleAvatar(backgroundColor: AppTheme.beige, child: Icon(Icons.groups, color: AppTheme.primaryDark)),
        title: Text(eq.identificacaoEquipe, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${eq.membros?.length ?? 0} membro(s)${eq.nomeUsuarioLider != null ? " · Líder: ${eq.nomeUsuarioLider}" : ""}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: souMembroDesta
            ? const Chip(label: Text('Minha equipe', style: TextStyle(fontSize: 11)), backgroundColor: AppTheme.lightGreen)
            : souGerente
                ? const Icon(Icons.chevron_right)
                : (grupos.souMembroAprovado())
                    ? null
                    : SizedBox(
                        height: 32,
                        child: OutlinedButton(
                          onPressed: jaSolicitei ? null : () => grupos.solicitarEntrada(eq.idEquipe),
                          child: Text(jaSolicitei ? 'Pendente' : 'Solicitar', style: const TextStyle(fontSize: 12)),
                        ),
                      ),
      ),
    );
  }
}
