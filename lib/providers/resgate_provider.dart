import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../l10n/app_localizations.dart';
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

  void limpar() {
    _ocorrencias = [];
    _ocorrenciaSelecionada = null;
    _equipes = [];
    _minhaEquipe = null;
    _carregando = false;
    _erro = null;
    notifyListeners();
  }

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

    await _carregarMinhaEquipe();
  }

  Future<void> _carregarMinhaEquipe() async {
    final resMinha = await ApiClient.get('/resgate/equipes/minha');
    if (resMinha.sucesso && resMinha.dados != null) {
      _minhaEquipe = EquipeResgateModel.fromJson(resMinha.dados);
      notifyListeners();
    }
  }

  Future<bool> ativarSetor(int idOcorrencia, int linha, int coluna, AppLocalizations l10n) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.post(
      '/resgate/ocorrencias/$idOcorrencia/setores/ativar',
      body: {
        'linha': linha,
        'coluna': coluna,
      },
    );

    _carregando = false;
    if (response.sucesso) {
      await carregarDetalhesOcorrencia(idOcorrencia);
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorActivatingSector;
      notifyListeners();
      return false;
    }
  }

  Future<bool> assumirSetor(int idSetor, int? idEquipe, int idOcorrencia, AppLocalizations l10n) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final url = (idEquipe != null && idEquipe > 0)
        ? '/resgate/setores/$idSetor/assumir?idEquipe=$idEquipe'
        : '/resgate/setores/$idSetor/assumir';

    final response = await ApiClient.put(url);

    _carregando = false;
    if (response.sucesso) {
      // O backend pode ter resolvido/criado a equipe do usuário agora (se ele
      // ainda não tinha uma quando a tela abriu) — sem isso, minhaEquipe
      // continuaria null e a checagem de posse do setor sempre daria falso.
      await _carregarMinhaEquipe();
      await carregarDetalhesOcorrencia(idOcorrencia);
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorTakingOverSector;
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizarStatusSetor(int idSetor, String novoStatus, int idOcorrencia, AppLocalizations l10n) async {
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
      _erro = response.mensagemErro ?? l10n.errorUpdatingSector;
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizarStatusOcorrencia(int idOcorrencia, String novoStatus, {String? observacoes, required AppLocalizations l10n}) async {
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
      _erro = response.mensagemErro ?? l10n.errorUpdatingOccurrence;
      notifyListeners();
      return false;
    }
  }
}
