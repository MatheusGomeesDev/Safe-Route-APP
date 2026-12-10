import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../core/database/app_database.dart';
import '../core/network/api_client.dart';
import '../core/services/gps_service.dart';
import '../l10n/app_localizations.dart';
import '../models/atividade_model.dart';

class AtividadeProvider extends ChangeNotifier {
  AtividadeModel? _atividadeAtiva;
  List<AtividadeModel> _historico = [];
  List<LatLng> _rotaGpsAtual = [];
  LatLng? _posicaoAtual;
  bool _carregando = false;
  String? _erro;

  StreamSubscription<Position>? _gpsSubscription;
  bool _enviandoLocalizacao = false;

  AtividadeModel? get atividadeAtiva => _atividadeAtiva;
  List<AtividadeModel> get historico => _historico;
  List<LatLng> get rotaGpsAtual => _rotaGpsAtual;
  LatLng? get posicaoAtual => _posicaoAtual;
  bool get carregando => _carregando;
  String? get erro => _erro;
  bool get estaEmTrilha => _atividadeAtiva != null && _atividadeAtiva!.estaEmAndamento;

  /// Distância percorrida na trilha atual, somando a polyline do GPS (RF04).
  double get distanciaPercorridaKm {
    if (_rotaGpsAtual.length < 2) return 0;
    const calculadora = Distance();
    double metros = 0;
    for (var i = 1; i < _rotaGpsAtual.length; i++) {
      metros += calculadora(_rotaGpsAtual[i - 1], _rotaGpsAtual[i]);
    }
    return metros / 1000;
  }

  /// Tempo decorrido desde o início efetivo da trilha em andamento.
  Duration get tempoDecorrido {
    if (_atividadeAtiva == null || !_atividadeAtiva!.estaEmAndamento) return Duration.zero;
    final decorrido = DateTime.now().difference(_atividadeAtiva!.horarioInicio);
    return decorrido.isNegative ? Duration.zero : decorrido;
  }

  Future<void> carregarAtividadeAtivaEHistorico() async {
    _carregando = true;
    notifyListeners();

    try {
      // 1. Buscar atividade ativa no backend
      final resAtiva = await ApiClient.get('/atividades/ativa');
      if (resAtiva.sucesso && resAtiva.dados != null) {
        _atividadeAtiva = AtividadeModel.fromJson(resAtiva.dados);
        if (_atividadeAtiva!.estaEmAndamento) {
          _iniciarRastreamentoGps();
          await _carregarRotaExistente(_atividadeAtiva!.idAtividade);
        }
      } else {
        _atividadeAtiva = null;
      }

      // 2. Buscar histórico
      final resHist = await ApiClient.get('/atividades/historico');
      if (resHist.sucesso && resHist.dados is List) {
        _historico = (resHist.dados as List).map((a) => AtividadeModel.fromJson(a)).toList();
      }
    } catch (e) {
      debugPrint('Erro ao carregar atividade ativa ou historico: $e');
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> prepararAtividade({
    required String trilhaRegiao,
    required DateTime horarioInicio,
    required DateTime previsaoRetorno,
    bool possuiAcampamento = false,
    int quantidadeParticipantes = 1,
    bool presencaMenores = false,
    String? idadesMenores,
    required AppLocalizations l10n,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.post(
      '/atividades/preparar',
      body: {
        'trilhaRegiao': trilhaRegiao.trim(),
        'horarioInicio': horarioInicio.toIso8601String(),
        'previsaoRetorno': previsaoRetorno.toIso8601String(),
        'possuiAcampamento': possuiAcampamento,
        'quantidadeParticipantes': quantidadeParticipantes,
        'presencaMenores': presencaMenores,
        'idadesMenores': idadesMenores,
      },
    );

    _carregando = false;
    if (response.sucesso && response.dados != null) {
      _atividadeAtiva = AtividadeModel.fromJson(response.dados);
      await AppDatabase.instance.salvarAtividadeCache(_atividadeAtiva!.toJson());
      notifyListeners();
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorPreparingActivity;
      notifyListeners();
      return false;
    }
  }

  Future<bool> iniciarAtividade(AppLocalizations l10n) async {
    if (_atividadeAtiva == null) return false;

    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.put('/atividades/${_atividadeAtiva!.idAtividade}/iniciar');
    _carregando = false;

    if (response.sucesso && response.dados != null) {
      _atividadeAtiva = AtividadeModel.fromJson(response.dados);
      _rotaGpsAtual = [];
      _iniciarRastreamentoGps();
      notifyListeners();
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorStartingActivity;
      notifyListeners();
      return false;
    }
  }

  Future<bool> finalizarAtividade(AppLocalizations l10n) async {
    if (_atividadeAtiva == null) return false;

    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.put('/atividades/${_atividadeAtiva!.idAtividade}/finalizar');
    _carregando = false;

    if (response.sucesso) {
      _pararRastreamentoGps();
      _atividadeAtiva = null;
      _rotaGpsAtual = [];
      await carregarAtividadeAtivaEHistorico();
      notifyListeners();
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorFinishingActivity;
      notifyListeners();
      return false;
    }
  }

  void _iniciarRastreamentoGps() {
    _gpsSubscription?.cancel();
    try {
      _gpsSubscription = GpsService.ouvirMudancasPosicao().listen((position) async {
        final ponto = LatLng(position.latitude, position.longitude);
        _posicaoAtual = ponto;
        _rotaGpsAtual.add(ponto);
        notifyListeners();

        if (_atividadeAtiva != null) {
          final idAtiv = _atividadeAtiva!.idAtividade;
          final now = DateTime.now();

          if (_enviandoLocalizacao) {
            // Já existe um envio em andamento: evita empilhar requisições
            // concorrentes e grava direto na fila local offline.
            await AppDatabase.instance.inserirLocalizacaoPendente(
              idAtiv,
              position.latitude,
              position.longitude,
              now,
            );
          } else {
            _enviandoLocalizacao = true;
            try {
              // Envio online com fallback para gravação local SQLite offline
              final response = await ApiClient.post(
                '/localizacoes',
                body: {
                  'idAtividade': idAtiv,
                  'latitude': position.latitude,
                  'longitude': position.longitude,
                  'dataHoraRegistro': now.toIso8601String(),
                },
              );

              if (!response.sucesso) {
                // Salva na fila local do SQLite como PENDENTE (RNF04, RNF05)
                await AppDatabase.instance.inserirLocalizacaoPendente(
                  idAtiv,
                  position.latitude,
                  position.longitude,
                  now,
                );
              }
            } finally {
              _enviandoLocalizacao = false;
            }
          }
        }
      }, onError: (err) {
        debugPrint('Erro no GPS stream: $err');
      });
    } catch (e) {
      debugPrint('Erro ao iniciar rastreamento GPS: $e');
    }
  }

  void _pararRastreamentoGps() {
    _gpsSubscription?.cancel();
    _gpsSubscription = null;
  }

  Future<void> _carregarRotaExistente(int idAtividade) async {
    final response = await ApiClient.get('/localizacoes/atividade/$idAtividade');
    if (response.sucesso && response.dados is List) {
      _rotaGpsAtual = (response.dados as List)
          .map((p) => LatLng((p['latitude'] as num).toDouble(), (p['longitude'] as num).toDouble()))
          .toList();
      if (_rotaGpsAtual.isNotEmpty) {
        _posicaoAtual = _rotaGpsAtual.last;
      }
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> consultarTempoMedio(String trilha) async {
    final response = await ApiClient.get('/atividades/tempo-medio?trilha=${Uri.encodeComponent(trilha)}');
    if (response.sucesso && response.dados is Map<String, dynamic>) {
      return response.dados as Map<String, dynamic>;
    }
    return null;
  }

  void limpar() {
    _pararRastreamentoGps();
    _atividadeAtiva = null;
    _historico = [];
    _rotaGpsAtual = [];
    _posicaoAtual = null;
    _carregando = false;
    _erro = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _pararRastreamentoGps();
    super.dispose();
  }
}
