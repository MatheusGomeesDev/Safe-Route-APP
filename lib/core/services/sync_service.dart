import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../database/app_database.dart';
import '../network/api_client.dart';

class SyncService {
  static final SyncService instance = SyncService._init();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _estaSincronizando = false;

  SyncService._init();

  void iniciarMonitoramento() {
    _subscription?.cancel();
    sincronizarDadosPendentes();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        sincronizarDadosPendentes();
      }
    });
  }

  void pararMonitoramento() {
    _subscription?.cancel();
  }

  Future<void> sincronizarDadosPendentes() async {
    if (_estaSincronizando) return;
    _estaSincronizando = true;

    try {
      // 1. Sincronizar Ocorrências de Emergência (SOS) pendentes
      await _sincronizarOcorrenciasPendentes();

      // 2. Sincronizar Coordenadas GPS pendentes
      await _sincronizarGpsPendente();
    } catch (_) {
      // Falha tratada silenciosamente; nova tentativa será feita na próxima reconexão
    } finally {
      _estaSincronizando = false;
    }
  }

  Future<void> _sincronizarOcorrenciasPendentes() async {
    final pendentes = await AppDatabase.instance.listarOcorrenciasPendentes();
    for (final o in pendentes) {
      final response = await ApiClient.post(
        '/ocorrencias/sos',
        body: {
          'idAtividade': o['idAtividade'],
          'latitudeEmergencia': o['latitudeEmergencia'],
          'longitudeEmergencia': o['longitudeEmergencia'],
          'observacoes': o['observacoes'],
          // Horário em que o SOS foi acionado (offline), não o horário do reenvio.
          'dataHoraAcionamento': o['dataHoraAcionamento'],
        },
      );

      if (response.sucesso) {
        await AppDatabase.instance.removerOcorrenciaPendente(o['idLocal']);
      }
    }
  }

  Future<void> _sincronizarGpsPendente() async {
    final registros = await AppDatabase.instance.listarLocalizacoesPendentes();
    if (registros.isEmpty) return;

    // Agrupa por idAtividade
    final mapPorAtividade = <int, List<Map<String, dynamic>>>{};
    for (final reg in registros) {
      final idAtiv = reg['idAtividade'] as int;
      mapPorAtividade.putIfAbsent(idAtiv, () => []).add(reg);
    }

    for (final entry in mapPorAtividade.entries) {
      final idAtividade = entry.key;
      final listaPontos = entry.value;

      final pontosPayload = listaPontos.map((p) => {
        'idAtividade': idAtividade,
        'latitude': p['latitude'],
        'longitude': p['longitude'],
        'dataHoraRegistro': p['dataHoraRegistro'],
        'sincronizado': true,
      }).toList();

      final response = await ApiClient.post(
        '/localizacoes/lote',
        body: {
          'idAtividade': idAtividade,
          'pontos': pontosPayload,
        },
      );

      if (response.sucesso) {
        final ids = listaPontos.map((p) => p['idLocal'] as int).toList();
        await AppDatabase.instance.marcarLocalizacoesComoEnviadas(ids);
      }
    }
  }
}
