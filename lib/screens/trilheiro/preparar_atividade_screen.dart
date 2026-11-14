import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/services/gps_service.dart';
import '../../core/services/offline_tile_service.dart';
import '../../core/services/weather_service.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/clima_model.dart';
import '../../providers/atividade_provider.dart';

class PrepararAtividadeScreen extends StatefulWidget {
  const PrepararAtividadeScreen({super.key});

  @override
  State<PrepararAtividadeScreen> createState() => _PrepararAtividadeScreenState();
}

class _PrepararAtividadeScreenState extends State<PrepararAtividadeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _trilhaController = TextEditingController();
  final _participantesController = TextEditingController(text: '1');
  final _idadesMenoresController = TextEditingController();

  DateTime _horarioInicio = DateTime.now();
  DateTime _previsaoRetorno = DateTime.now().plusHours(4);
  bool _possuiAcampamento = false;
  bool _presencaMenores = false;

  Map<String, dynamic>? _tempoMedioInfo;
  bool _consultandoTempo = false;

  ClimaDiario? _climaInfo;
  bool _consultandoClima = false;
  Timer? _climaDebounce;

  bool _baixandoMapaOffline = false;
  double _progressoMapaOffline = 0;

  @override
  void initState() {
    super.initState();
    _agendarConsultaClima();
  }

  @override
  void dispose() {
    _trilhaController.dispose();
    _participantesController.dispose();
    _idadesMenoresController.dispose();
    _climaDebounce?.cancel();
    super.dispose();
  }

  Future<void> _consultarTempoMedio(String trilha) async {
    if (trilha.trim().length < 3) {
      setState(() => _tempoMedioInfo = null);
      return;
    }

    setState(() => _consultandoTempo = true);
    final res = await context.read<AtividadeProvider>().consultarTempoMedio(trilha.trim());
    setState(() {
      _tempoMedioInfo = res;
      _consultandoTempo = false;
    });
  }

  /// Agenda a consulta de clima com um pequeno debounce para não disparar
  /// uma requisição a cada tecla digitada no campo de trilha/região.
  void _agendarConsultaClima() {
    _climaDebounce?.cancel();
    _climaDebounce = Timer(const Duration(milliseconds: 700), _consultarClima);
  }

  Future<void> _consultarClima() async {
    setState(() => _consultandoClima = true);
    final clima = await WeatherService.consultarPrevisao(
      localTexto: _trilhaController.text,
      data: _horarioInicio,
    );
    if (!mounted) return;
    setState(() {
      _climaInfo = clima;
      _consultandoClima = false;
    });
  }

  /// Pré-baixa os tiles de mapa ao redor da trilha/região informada (ou da
  /// posição GPS atual, se o texto não puder ser geocodificado), para que o
  /// mapa continue utilizável sem internet durante a atividade (RNF04).
  ///
  /// É melhor-esforço: uma falha aqui nunca impede o preparo da atividade,
  /// que já foi salvo no backend/local antes desta chamada.
  Future<void> _baixarMapaOffline() async {
    setState(() {
      _baixandoMapaOffline = true;
      _progressoMapaOffline = 0;
    });

    try {
      var centro = await WeatherService.resolverCoordenadas(_trilhaController.text);
      if (centro == null) {
        final posicao = await GpsService.obterPosicaoAtual();
        if (posicao != null) {
          centro = LatLng(posicao.latitude, posicao.longitude);
        }
      }

      if (centro != null) {
        await OfflineTileService.baixarRegiao(
          centro: centro,
          onProgress: (baixados, total) {
            if (mounted && total > 0) {
              setState(() => _progressoMapaOffline = baixados / total);
            }
          },
        );
      }
    } catch (_) {
      // melhor-esforço: sem mapa offline agora, o trilheiro ainda poderá
      // usar o mapa online normalmente enquanto tiver sinal.
    } finally {
      if (mounted) setState(() => _baixandoMapaOffline = false);
    }
  }

  Future<void> _salvarAtividade() async {
    if (!_formKey.currentState!.validate()) return;

    final ativProvider = context.read<AtividadeProvider>();
    final sucesso = await ativProvider.prepararAtividade(
      trilhaRegiao: _trilhaController.text,
      horarioInicio: _horarioInicio,
      previsaoRetorno: _previsaoRetorno,
      possuiAcampamento: _possuiAcampamento,
      quantidadeParticipantes: int.tryParse(_participantesController.text) ?? 1,
      presencaMenores: _presencaMenores,
      idadesMenores: _presencaMenores ? _idadesMenoresController.text : null,
      l10n: AppLocalizations.of(context)!,
    );

    if (sucesso && mounted) {
      await _baixarMapaOffline();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.activityPreparedSuccess),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted && ativProvider.erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ativProvider.erro!),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final ativ = context.watch<AtividadeProvider>();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.prepareActivityTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.routeInfoTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _trilhaController,
                decoration: InputDecoration(
                  labelText: l10n.trailNameLabel,
                  prefixIcon: Icon(Icons.terrain, color: scheme.primary),
                  hintText: l10n.trailNameHint,
                ),
                onChanged: (val) {
                  _consultarTempoMedio(val);
                  _agendarConsultaClima();
                },
                validator: (val) => val == null || val.trim().isEmpty ? l10n.trailNameRequired : null,
              ),

              // Exibição de Tempo Médio Histórico (RF18, RN09, CT10, CT11)
              if (_consultandoTempo)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(color: scheme.primary),
                )
              else if (_tempoMedioInfo != null && _tempoMedioInfo!['dadosSuficientes'] == true) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: scheme.primary),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: scheme.onPrimaryContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.avgTimeHint(
                            _tempoMedioInfo!["tempoMedioFormatado"].toString(),
                            (_tempoMedioInfo!["quantidadeAtividadesConcluidas"] as num).toInt(),
                          ),
                          style: TextStyle(fontSize: 13, color: scheme.onPrimaryContainer, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
              Text(
                l10n.schedulesTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.access_time, color: scheme.primary),
                title: Text(l10n.startTimeLabel),
                subtitle: Text(dateFormat.format(_horarioInicio)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: () async {
                  final data = await showDatePicker(
                    context: context,
                    initialDate: _horarioInicio,
                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (data != null && mounted) {
                    final hora = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_horarioInicio),
                    );
                    if (hora != null) {
                      setState(() {
                        _horarioInicio = DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
                      });
                      _agendarConsultaClima();
                    }
                  }
                },
              ),
              const Divider(),

              if (_consultandoClima || _climaInfo != null) ...[
                Text(
                  l10n.weatherSectionTitle,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
              ],
              if (_consultandoClima)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(color: scheme.primary),
                )
              else if (_climaInfo != null) ...[
                _WeatherCard(clima: _climaInfo!, l10n: l10n),
                const SizedBox(height: 16),
              ],

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.timer_outlined, color: scheme.primary),
                title: Text(l10n.returnForecastLabel),
                subtitle: Text(dateFormat.format(_previsaoRetorno)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: () async {
                  final data = await showDatePicker(
                    context: context,
                    initialDate: _previsaoRetorno,
                    firstDate: _horarioInicio,
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (data != null && mounted) {
                    final hora = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_previsaoRetorno),
                    );
                    if (hora != null) {
                      setState(() {
                        _previsaoRetorno = DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
                      });
                    }
                  }
                },
              ),

              const SizedBox(height: 20),
              Text(
                l10n.participantsLogisticsTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _participantesController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.participantsCountLabel,
                  prefixIcon: Icon(Icons.group_outlined, color: scheme.primary),
                ),
                validator: (val) => val == null || int.tryParse(val) == null || int.parse(val) < 1
                    ? l10n.minParticipantsError
                    : null,
              ),

              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.campingQuestion),
                value: _possuiAcampamento,
                onChanged: (val) => setState(() => _possuiAcampamento = val),
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.minorsPresentQuestion),
                value: _presencaMenores,
                onChanged: (val) => setState(() => _presencaMenores = val),
              ),

              if (_presencaMenores) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _idadesMenoresController,
                  decoration: InputDecoration(
                    labelText: l10n.minorsAgesLabel,
                    prefixIcon: Icon(Icons.child_care, color: scheme.primary),
                  ),
                ),
              ],

              const SizedBox(height: 28),
              if (_baixandoMapaOffline) ...[
                LinearProgressIndicator(
                  value: _progressoMapaOffline > 0 ? _progressoMapaOffline : null,
                  color: scheme.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.offlineMapDownloading((_progressoMapaOffline * 100).round()),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton.icon(
                icon: const Icon(Icons.cloud_download_outlined),
                label: (ativ.carregando || _baixandoMapaOffline)
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: scheme.onPrimary, strokeWidth: 2),
                      )
                    : Text(l10n.saveAndDownloadMapButton),
                onPressed: (ativ.carregando || _baixandoMapaOffline) ? null : _salvarAtividade,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension DateTimeExtension on DateTime {
  DateTime plusHours(int hours) => add(Duration(hours: hours));
}

class _WeatherCard extends StatelessWidget {
  final ClimaDiario clima;
  final AppLocalizations l10n;

  const _WeatherCard({required this.clima, required this.l10n});

  (IconData, Color, String) _apresentacao(ColorScheme scheme) {
    switch (clima.condicao) {
      case CondicaoClima.chuvoso:
        return (Icons.umbrella, AppTheme.darkBlue, l10n.weatherConditionRainy);
      case CondicaoClima.nublado:
        return (Icons.cloud_outlined, scheme.onSurfaceVariant, l10n.weatherConditionCloudy);
      case CondicaoClima.ensolarado:
        return (Icons.wb_sunny_outlined, AppTheme.warningOrange, l10n.weatherConditionSunny);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icone, cor, condicaoLabel) = _apresentacao(scheme);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  condicaoLabel,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: scheme.onSecondaryContainer),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.weatherTempRange(
                    clima.tempMaxima.round().toString(),
                    clima.tempMinima.round().toString(),
                  ),
                  style: TextStyle(fontSize: 13, color: scheme.onSecondaryContainer),
                ),
                Text(
                  l10n.weatherRainChance(clima.chanceChuva),
                  style: TextStyle(fontSize: 13, color: scheme.onSecondaryContainer),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.weatherLocationLabel(clima.localResolvido),
                  style: TextStyle(fontSize: 11, color: scheme.onSecondaryContainer, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
