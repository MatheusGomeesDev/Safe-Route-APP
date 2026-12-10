import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../l10n/app_localizations.dart';
import '../models/ponto_colaborativo_model.dart';

class PontosProvider extends ChangeNotifier {
  List<PontoColaborativoModel> _pontos = [];
  bool _carregando = false;
  String? _erro;

  List<PontoColaborativoModel> get pontos => _pontos;
  bool get carregando => _carregando;
  String? get erro => _erro;

  void limpar() {
    _pontos = [];
    _carregando = false;
    _erro = null;
    notifyListeners();
  }

  Future<void> carregarPontos() async {
    _carregando = true;
    notifyListeners();

    final response = await ApiClient.get('/pontos');
    _carregando = false;

    if (response.sucesso && response.dados is List) {
      _pontos = (response.dados as List)
          .map((p) => PontoColaborativoModel.fromJson(p))
          .toList();
    } else {
      _erro = response.mensagemErro;
    }
    notifyListeners();
  }

  Future<bool> cadastrarPonto({
    required String tipoPonto,
    required String descricao,
    required double latitude,
    required double longitude,
    required AppLocalizations l10n,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.post(
      '/pontos',
      body: {
        'tipoPonto': tipoPonto,
        'descricao': descricao,
        'latitude': latitude,
        'longitude': longitude,
      },
    );

    _carregando = false;
    if (response.sucesso && response.dados != null) {
      final novo = PontoColaborativoModel.fromJson(response.dados);
      _pontos.insert(0, novo);
      notifyListeners();
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorRegisteringPoint;
      notifyListeners();
      return false;
    }
  }

  Future<bool> inativarPonto(int idPonto) async {
    final response = await ApiClient.put('/pontos/$idPonto/inativar');
    if (response.sucesso) {
      _pontos.removeWhere((p) => p.idPonto == idPonto);
      notifyListeners();
      return true;
    }
    return false;
  }
}
