import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../l10n/app_localizations.dart';
import '../models/equipe_resgate_model.dart';
import '../models/membro_equipe_model.dart';
import '../models/ocorrencia_model.dart';

/// Estado da aba "Grupos": ocorrências ativas (buscas), equipes/grupos de resgate e o
/// fluxo de solicitação de entrada de usuários comuns em uma equipe.
class GruposProvider extends ChangeNotifier {
  List<OcorrenciaModel> _ocorrencias = [];
  List<EquipeResgateModel> _equipes = [];
  EquipeResgateModel? _minhaEquipe;
  final Set<int> _idsEquipesSolicitadas = {};
  Map<int, List<MembroEquipeModel>> _solicitacoesPorEquipe = {};
  bool _carregando = false;
  String? _erro;

  List<OcorrenciaModel> get ocorrencias => _ocorrencias;
  List<EquipeResgateModel> get equipes => _equipes;
  EquipeResgateModel? get minhaEquipe => _minhaEquipe;
  bool get carregando => _carregando;
  String? get erro => _erro;

  bool jaSolicitouEntrada(int idEquipe) => _idsEquipesSolicitadas.contains(idEquipe);
  bool souMembroAprovado() => _minhaEquipe != null;
  List<MembroEquipeModel> solicitacoesDaEquipe(int idEquipe) => _solicitacoesPorEquipe[idEquipe] ?? [];

  void limpar() {
    _ocorrencias = [];
    _equipes = [];
    _minhaEquipe = null;
    _idsEquipesSolicitadas.clear();
    _solicitacoesPorEquipe = {};
    _carregando = false;
    _erro = null;
    notifyListeners();
  }

  Future<void> carregarTudo() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    await Future.wait([
      _carregarOcorrencias(),
      _carregarEquipes(),
      _carregarMinhaEquipe(),
    ]);

    _carregando = false;
    notifyListeners();
  }

  Future<void> _carregarOcorrencias() async {
    final res = await ApiClient.get('/grupos/ocorrencias');
    if (res.sucesso && res.dados is List) {
      _ocorrencias = (res.dados as List).map((o) => OcorrenciaModel.fromJson(o)).toList();
    } else if (res.statusCode == 403) {
      // Perfil Trilheiro: a API não libera a lista de ocorrências (RN03), então a seção fica vazia.
      _ocorrencias = [];
    } else {
      _erro = res.mensagemErro;
    }
  }

  Future<void> _carregarEquipes() async {
    final res = await ApiClient.get('/grupos/equipes');
    if (res.sucesso && res.dados is List) {
      _equipes = (res.dados as List).map((e) => EquipeResgateModel.fromJson(e)).toList();
    } else {
      _erro = res.mensagemErro;
    }
  }

  Future<void> _carregarMinhaEquipe() async {
    final res = await ApiClient.get('/grupos/equipes/minha');
    _minhaEquipe = (res.sucesso && res.dados != null) ? EquipeResgateModel.fromJson(res.dados) : null;
  }

  Future<bool> criarEquipe(String identificacaoEquipe, AppLocalizations l10n) async {
    _erro = null;
    final res = await ApiClient.post('/grupos/equipes', body: {'identificacaoEquipe': identificacaoEquipe.trim()});
    if (res.sucesso && res.dados != null) {
      final nova = EquipeResgateModel.fromJson(res.dados);
      _equipes.insert(0, nova);
      notifyListeners();
      return true;
    }
    _erro = res.mensagemErro ?? l10n.errorCreatingGroup;
    notifyListeners();
    return false;
  }

  Future<bool> solicitarEntrada(int idEquipe, AppLocalizations l10n) async {
    _erro = null;
    final res = await ApiClient.post('/grupos/equipes/$idEquipe/solicitar');
    if (res.sucesso) {
      _idsEquipesSolicitadas.add(idEquipe);
      notifyListeners();
      return true;
    }
    _erro = res.mensagemErro ?? l10n.errorRequestingGroupEntry;
    notifyListeners();
    return false;
  }

  Future<void> carregarSolicitacoes(int idEquipe) async {
    final res = await ApiClient.get('/grupos/equipes/$idEquipe/solicitacoes');
    if (res.sucesso && res.dados is List) {
      _solicitacoesPorEquipe = {
        ..._solicitacoesPorEquipe,
        idEquipe: (res.dados as List).map((m) => MembroEquipeModel.fromJson(m)).toList(),
      };
      notifyListeners();
    }
  }

  Future<bool> aprovarSolicitacao(int idMembro, int idEquipe) async {
    final res = await ApiClient.put('/grupos/solicitacoes/$idMembro/aprovar');
    if (res.sucesso) {
      await carregarSolicitacoes(idEquipe);
      await _carregarEquipes();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> recusarSolicitacao(int idMembro, int idEquipe) async {
    final res = await ApiClient.put('/grupos/solicitacoes/$idMembro/recusar');
    if (res.sucesso) {
      await carregarSolicitacoes(idEquipe);
      notifyListeners();
      return true;
    }
    return false;
  }
}
