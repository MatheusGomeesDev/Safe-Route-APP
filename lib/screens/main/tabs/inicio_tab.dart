import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/atividade_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/ocorrencia_provider.dart';
import '../../trilheiro/contatos_screen.dart';
import '../../trilheiro/mapa_trilha_screen.dart';
import '../../trilheiro/preparar_atividade_screen.dart';
import '../widgets/quick_settings_sheet.dart';

class InicioTab extends StatefulWidget {
  const InicioTab({super.key});

  @override
  State<InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<InicioTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AtividadeProvider>().carregarAtividadeAtivaEHistorico();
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
        content: Text(l10n.sosConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ocorrencia = context.read<OcorrenciaProvider>();
              await ocorrencia.acionarSos(idAtividade: idAtividade, l10n: l10n);

              if (!mounted) return;
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(
                    ocorrencia.statusEnvioSos == 'PENDENTE' ? l10n.alertSavedLocallyTitle : l10n.sosSentTitle,
                    style: TextStyle(
                      color: ocorrencia.statusEnvioSos == 'PENDENTE' ? AppTheme.warningOrange : scheme.primary,
                    ),
                  ),
                  content: Text(ocorrencia.mensagemRetorno ?? ''),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.okButton),
                    ),
                  ],
                ),
              );
            },
            child: Text(l10n.confirmSosButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final ativProvider = context.watch<AtividadeProvider>();
    final ativ = ativProvider.atividadeAtiva;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => ativProvider.carregarAtividadeAtivaEHistorico(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      auth.usuarioLogado?.nome.isNotEmpty == true ? auth.usuarioLogado!.nome[0].toUpperCase() : 'T',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: scheme.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.greeting(auth.usuarioLogado?.nome ?? l10n.profileTrilheiro),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: scheme.onSurface),
                        ),
                        Text(
                          l10n.readyForAdventure,
                          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.accessibility_new, color: scheme.onSurfaceVariant),
                    tooltip: l10n.quickSettingsTooltip,
                    onPressed: () => mostrarAjustesRapidos(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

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
                              ativ.estaEmAndamento ? l10n.trailInProgress : l10n.activityPrepared,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: ativ.estaEmAndamento ? scheme.primary : AppTheme.warningOrange,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: ativ.estaEmAndamento ? scheme.primaryContainer : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                ativ.statusAtividadeDescricaoLocalizada(l10n),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: ativ.estaEmAndamento ? scheme.onPrimaryContainer : Colors.orange.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          ativ.trilhaRegiao,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: scheme.onSurface),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.people_outline, size: 16, color: scheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(l10n.participantsCount(ativ.quantidadeParticipantes)),
                            const SizedBox(width: 16),
                            Icon(Icons.timer_outlined, size: 16, color: scheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(l10n.forecastLabel('${ativ.previsaoRetorno.hour.toString().padLeft(2, "0")}:${ativ.previsaoRetorno.minute.toString().padLeft(2, "0")}')),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (ativ.estaPreparada) ...[
                          ElevatedButton.icon(
                            icon: const Icon(Icons.play_arrow),
                            label: Text(l10n.startTrailButton),
                            onPressed: () async {
                              final ok = await ativProvider.iniciarAtividade(l10n);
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
                                  label: Text(l10n.viewMapButton),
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
                                  style: OutlinedButton.styleFrom(foregroundColor: scheme.error, side: BorderSide(color: scheme.error)),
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
                        Icon(Icons.terrain, size: 50, color: scheme.primary),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noActivityInProgress,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.prepareTrailHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add_location_alt_outlined),
                          label: Text(l10n.prepareNewActivityButton),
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
              Text(l10n.quickAccessTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: scheme.onSurface)),
              const SizedBox(height: 12),

              _buildMenuCard(
                scheme: scheme,
                icon: Icons.contact_phone_outlined,
                titulo: l10n.emergencyContactsTitle,
                subtitulo: l10n.emergencyContactsSubtitle,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContatosScreen()));
                },
              ),

              const SizedBox(height: 24),
              Text(l10n.historyTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: scheme.onSurface)),
              const SizedBox(height: 12),

              if (ativProvider.historico.isEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(l10n.noFinishedActivities, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ),
                ),
              ] else ...[
                for (final h in ativProvider.historico)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(Icons.hiking, color: scheme.onPrimaryContainer),
                      ),
                      title: Text(h.trilhaRegiao, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(l10n.historyDateStatus(
                        '${h.horarioInicio.day}/${h.horarioInicio.month}/${h.horarioInicio.year}',
                        h.statusAtividadeDescricaoLocalizada(l10n),
                      )),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required ColorScheme scheme,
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
          child: Row(
            children: [
              Icon(icon, color: scheme.primary, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(subtitulo, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
