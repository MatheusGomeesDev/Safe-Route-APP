import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.createSearchGroupTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.teamIdLabel, hintText: l10n.teamIdHint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.cancelButton)),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final nav = Navigator.of(ctx);
              final ok = await context.read<GruposProvider>().criarEquipe(controller.text, l10n);
              if (ok) nav.pop();
            },
            child: Text(l10n.createButton),
          ),
        ],
      ),
    );
  }

  void _abrirSolicitacoes(EquipeResgateModel equipe) {
    final l10n = AppLocalizations.of(context)!;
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
                  Text(l10n.requestsTitle(equipe.identificacaoEquipe), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (solicitacoes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(l10n.noPendingRequests, style: const TextStyle(color: AppTheme.textMuted)),
                    )
                  else
                    ...solicitacoes.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(child: Text(s.nomeUsuario ?? l10n.defaultUserLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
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
    final l10n = AppLocalizations.of(context)!;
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
                      Text(l10n.groupsTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                      if (_souAutorizadoBusca)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l10n.createGroupButton),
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
                                  Text(l10n.myTeamLabel(grupos.minhaEquipe!.identificacaoEquipe),
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                                  Text(l10n.approvedMembersCount(grupos.minhaEquipe!.membros?.length ?? 0),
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

                  Text(l10n.activeOccurrencesTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  const SizedBox(height: 10),
                  if (grupos.ocorrencias.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(Icons.check_circle_outline, size: 44, color: AppTheme.primaryGreen),
                            const SizedBox(height: 10),
                            Text(l10n.noActiveOccurrences, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(l10n.allAreasSafe, style: const TextStyle(color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                    )
                  else
                    ...grupos.ocorrencias.map((oc) => _buildOcorrenciaCard(oc)),

                  const SizedBox(height: 24),
                  Text(l10n.searchTeamsTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  const SizedBox(height: 10),
                  if (grupos.equipes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(l10n.noSearchTeamsYet, style: const TextStyle(color: AppTheme.textMuted)),
                    )
                  else
                    ...grupos.equipes.map((eq) => _buildEquipeCard(eq, grupos)),
                ],
              ),
      ),
    );
  }

  Widget _buildOcorrenciaCard(OcorrenciaModel oc) {
    final l10n = AppLocalizations.of(context)!;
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
                    Text(l10n.occurrenceNumber(oc.idOcorrencia), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: corStatus.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text(oc.statusOcorrenciaDescricaoLocalizada(l10n), style: TextStyle(color: corStatus, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(l10n.victimLabel(oc.nomeVitima ?? l10n.profileTrilheiro), style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(l10n.locationLabel(oc.trilhaRegiao ?? l10n.remoteRegionFallback), style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            if (podeVerMapa) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.map, size: 18),
                  label: Text(l10n.viewTacticalMapButton),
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
    final l10n = AppLocalizations.of(context)!;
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
          l10n.membersCount(eq.membros?.length ?? 0) + (eq.nomeUsuarioLider != null ? l10n.leaderSuffix(eq.nomeUsuarioLider!) : ''),
          style: const TextStyle(fontSize: 12),
        ),
        trailing: souMembroDesta
            ? Chip(label: Text(l10n.myTeamChip, style: const TextStyle(fontSize: 11)), backgroundColor: AppTheme.lightGreen)
            : souGerente
                ? const Icon(Icons.chevron_right)
                : (grupos.souMembroAprovado())
                    ? null
                    : SizedBox(
                        height: 32,
                        child: OutlinedButton(
                          onPressed: jaSolicitei ? null : () => grupos.solicitarEntrada(eq.idEquipe, l10n),
                          child: Text(jaSolicitei ? l10n.pendingLabel : l10n.requestButton, style: const TextStyle(fontSize: 12)),
                        ),
                      ),
      ),
    );
  }
}
