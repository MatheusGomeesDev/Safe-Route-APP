import 'package:flutter/material.dart';
import '../core/database/app_database.dart';
import '../core/network/api_client.dart';
import '../core/services/gps_service.dart';
import '../l10n/app_localizations.dart';
import '../models/ocorrencia_model.dart';

class OcorrenciaProvider extends ChangeNotifier {
  bool _enviandoSos = false;
  String? _statusEnvioSos; // 'ENVIADO', 'PENDENTE', null
  String? _mensagemRetorno;
  OcorrenciaModel? _ocorrenciaAtiva;

  bool get enviandoSos => _enviandoSos;
  String? get statusEnvioSos => _statusEnvioSos;
  String? get mensagemRetorno => _mensagemRetorno;
  OcorrenciaModel? get ocorrenciaAtiva => _ocorrenciaAtiva;

  Future<bool> acionarSos({
    required int idAtividade,
    String? observacoes,
    required AppLocalizations l10n,
  }) async {
    _enviandoSos = true;
    _statusEnvioSos = null;
    _mensagemRetorno = null;
    notifyListeners();

    // 1. Obter coordenadas GPS atuais (RN04)
    final pos = await GpsService.obterPosicaoAtual();
    if (pos == null) {
      _enviandoSos = false;
      _mensagemRetorno = l10n.gpsUnavailableError;
      notifyListeners();
      return false;
    }

    final lat = pos.latitude;
    final lng = pos.longitude;
    final now = DateTime.now();

    // 2. Tentar enviar online para a API
    final response = await ApiClient.post(
      '/ocorrencias/sos',
      body: {
        'idAtividade': idAtividade,
        'latitudeEmergencia': lat,
        'longitudeEmergencia': lng,
        'observacoes': observacoes,
      },
    );

    _enviandoSos = false;

    if (response.sucesso && response.dados != null) {
      _ocorrenciaAtiva = OcorrenciaModel.fromJson(response.dados);
      _statusEnvioSos = 'ENVIADO';
      _mensagemRetorno = l10n.sosSentToTeamsSuccess;
      notifyListeners();
      return true;
    } else {
      // 3. Sem conexão ou falha de rede: Salva localmente com status PENDENTE (RN05, RNF04, RNF06, CT17)
      await AppDatabase.instance.inserirOcorrenciaPendente(
        idAtividade,
        lat,
        lng,
        observacoes,
        now,
      );

      _statusEnvioSos = 'PENDENTE';
      _mensagemRetorno = l10n.noInternetSosQueued;
      notifyListeners();
      return true;
    }
  }

  void limparStatusSos() {
    _statusEnvioSos = null;
    _mensagemRetorno = null;
    notifyListeners();
  }

  void limpar() {
    _enviandoSos = false;
    _statusEnvioSos = null;
    _mensagemRetorno = null;
    _ocorrenciaAtiva = null;
    notifyListeners();
  }
}
