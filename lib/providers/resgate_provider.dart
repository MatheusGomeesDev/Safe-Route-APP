import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../models/equipe_resgate_model.dart';
import '../models/ocorrencia_model.dart';

class ResgateProvider extends ChangeNotifier {
  List<OcorrenciaModel> _ocorrencias = [];
  OcorrenciaModel? _ocorrenciaSelecionada;
  List<EquipeResgateModel> _equipes = [];
  EquipeResgateModel? _minhaEquipe;
  bool _carregando = false;
  String? _erro;

  List<OcorrenciaModel> get ocorrencias => _ocorrencias;
  OcorrenciaModel? get ocorrenciaSelecionada => _ocorrenciaSelecionada;
  List<EquipeResgateModel> get equipes => _equipes;
  EquipeResgateModel? get minhaEquipe => _minhaEquipe;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregarOcorrenciasAtivas() async {
    _carregando = true;
    notifyListeners();

    final response = await ApiClient.get('/resgate/ocorrencias');
    _carregando = false;

    if (response.sucesso && response.dados is List) {
      _ocorrencias = (response.dados as List)
          .map((o) => OcorrenciaModel.fromJson(o))
          .toList();
    } else {
      _erro = response.mensagemErro;
    }
    notifyListeners();
  }

  Future<void> carregarDetalhesOcorrencia(int idOcorrencia) async {
    _carregando = true;
    notifyListeners();

    final response = await ApiClient.get('/resgate/ocorrencias/$idOcorrencia');
    _carregando = false;

    if (response.sucesso && response.dados != null) {
      _ocorrenciaSelecionada = OcorrenciaModel.fromJson(response.dados);
    } else {
      _erro = response.mensagemErro;
    }
    notifyListeners();
  }

  Future<void> carregarEquipes() async {
    final res = await ApiClient.get('/resgate/equipes');
    if (res.sucesso && res.dados is List) {
      _equipes = (res.dados as List)
          .map((e) => EquipeResgateModel.fromJson(e))
          .toList();
      notifyListeners();
    }

    final resMinha = await ApiClient.get('/resgate/equipes/minha');
    if (resMinha.sucesso && resMinha.dados != null) {
      _minhaEquipe = EquipeResgateModel.fromJson(resMinha.dados);
      notifyListeners();
    }
  }

  Future<bool> dividirAreaEmSetores(int idOcorrencia, List<String> codigos) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.post(
      '/resgate/ocorrencias/$idOcorrencia/setores',
      body: {
        'idOcorrencia': idOcorrencia,
        'codigosBlocos': codigos,
      },
    );

    _carregando = false;
    if (response.sucesso) {
      await carregarDetalhesOcorrencia(idOcorrencia);
      return true;
    } else {
      _erro = response.mensagemErro ?? 'Erro ao dividir setores';
      notifyListeners();
      return false;
    }
  }

  Future<bool> assumirSetor(int idSetor, int? idEquipe, int idOcorrencia) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final url = (idEquipe != null && idEquipe > 0)
        ? '/resgate/setores/$idSetor/assumir?idEquipe=$idEquipe'
        : '/resgate/setores/$idSetor/assumir';

    final response = await ApiClient.put(url);

    _carregando = false;
    if (response.sucesso) {
      await carregarDetalhesOcorrencia(idOcorrencia);
      return true;
    } else {
      _erro = response.mensagemErro ?? 'Erro ao assumir setor';
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizarStatusSetor(int idSetor, String novoStatus, int idOcorrencia) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.put(
      '/resgate/setores/$idSetor/status?status=$novoStatus',
    );

    _carregando = false;
    if (response.sucesso) {
      await carregarDetalhesOcorrencia(idOcorrencia);
      return true;
    } else {
      _erro = response.mensagemErro ?? 'Erro ao atualizar setor';
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizarStatusOcorrencia(int idOcorrencia, String novoStatus, {String? observacoes}) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.put(
      '/resgate/ocorrencias/$idOcorrencia/status',
      body: {
        'novoStatus': novoStatus,
        'observacoes': observacoes,
      },
    );

    _carregando = false;
    if (response.sucesso) {
      await carregarDetalhesOcorrencia(idOcorrencia);
      await carregarOcorrenciasAtivas();
      return true;
    } else {
      _erro = response.mensagemErro ?? 'Erro ao atualizar ocorrência';
      notifyListeners();
      return false;
    }
  }
}
