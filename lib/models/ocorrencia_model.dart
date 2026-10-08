import '../l10n/app_localizations.dart';
import 'atividade_model.dart';
import 'contato_emergencia_model.dart';
import 'localizacao_gps_model.dart';
import 'setor_busca_model.dart';

class OcorrenciaModel {
  final int idOcorrencia;
  final int? idAtividade;
  final String? trilhaRegiao;
  final int? idUsuarioVitima;
  final String? nomeVitima;
  final String? emailVitima;
  final String? enderecoVitima;
  final DateTime dataHoraAcionamento;
  final double latitudeEmergencia;
  final double longitudeEmergencia;
  final String statusOcorrencia; // ABER, BUSC, LOCA, ENCE
  final String? observacoes;

  final List<ContatoEmergenciaModel>? contatosEmergencia;
  final AtividadeModel? atividade;
  final LocalizacaoGpsModel? ultimaLocalizacao;
  final List<SetorBuscaModel>? setores;

  OcorrenciaModel({
    required this.idOcorrencia,
    this.idAtividade,
    this.trilhaRegiao,
    this.idUsuarioVitima,
    this.nomeVitima,
    this.emailVitima,
    this.enderecoVitima,
    required this.dataHoraAcionamento,
    required this.latitudeEmergencia,
    required this.longitudeEmergencia,
    required this.statusOcorrencia,
    this.observacoes,
    this.contatosEmergencia,
    this.atividade,
    this.ultimaLocalizacao,
    this.setores,
  });

  factory OcorrenciaModel.fromJson(Map<String, dynamic> json) {
    return OcorrenciaModel(
      idOcorrencia: json['idOcorrencia'] ?? 0,
      idAtividade: json['idAtividade'] ?? (json['atividade'] != null ? json['atividade']['idAtividade'] : null),
      trilhaRegiao: json['trilhaRegiao'] ?? (json['atividade'] != null ? json['atividade']['trilhaRegiao'] : null),
      idUsuarioVitima: json['idUsuarioVitima'] ?? json['idVitima'],
      nomeVitima: json['nomeVitima'],
      emailVitima: json['emailVitima'],
      enderecoVitima: json['enderecoVitima'],
      dataHoraAcionamento: DateTime.tryParse(json['dataHoraAcionamento'] ?? '') ?? DateTime.now(),
      latitudeEmergencia: (json['latitudeEmergencia'] as num?)?.toDouble() ?? 0.0,
      longitudeEmergencia: (json['longitudeEmergencia'] as num?)?.toDouble() ?? 0.0,
      statusOcorrencia: json['statusOcorrencia'] ?? 'ABER',
      observacoes: json['observacoes'],
      contatosEmergencia: json['contatosEmergencia'] != null
          ? (json['contatosEmergencia'] as List)
              .map((c) => ContatoEmergenciaModel.fromJson(c))
              .toList()
          : null,
      atividade: json['atividade'] != null ? AtividadeModel.fromJson(json['atividade']) : null,
      ultimaLocalizacao: json['ultimaLocalizacao'] != null
          ? LocalizacaoGpsModel.fromJson(json['ultimaLocalizacao'])
          : null,
      setores: json['setores'] != null
          ? (json['setores'] as List).map((s) => SetorBuscaModel.fromJson(s)).toList()
          : null,
    );
  }

  bool get estaAberta => statusOcorrencia == 'ABER';
  bool get estaEmBusca => statusOcorrencia == 'BUSC';
  bool get estaLocalizada => statusOcorrencia == 'LOCA';
  bool get estaEncerrada => statusOcorrencia == 'ENCE';

  String get statusOcorrenciaDescricao => descricaoStatus(statusOcorrencia);

  static String descricaoStatus(String codigo) {
    switch (codigo) {
      case 'ABER':
        return 'Aberta (SOS)';
      case 'BUSC':
        return 'Em Busca';
      case 'LOCA':
        return 'Pessoa Localizada';
      case 'ENCE':
        return 'Encerrada';
      default:
        return codigo;
    }
  }

  static String descricaoStatusLocalizada(AppLocalizations l10n, String codigo) {
    switch (codigo) {
      case 'ABER':
        return l10n.statusOcorrenciaAber;
      case 'BUSC':
        return l10n.statusOcorrenciaBusc;
      case 'LOCA':
        return l10n.statusOcorrenciaLoca;
      case 'ENCE':
        return l10n.statusOcorrenciaEnce;
      default:
        return codigo;
    }
  }

  String statusOcorrenciaDescricaoLocalizada(AppLocalizations l10n) =>
      descricaoStatusLocalizada(l10n, statusOcorrencia);
}
