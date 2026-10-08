import '../l10n/app_localizations.dart';

class AtividadeModel {
  final int idAtividade;
  final int? idUsuario;
  final String? nomeUsuario;
  final String trilhaRegiao;
  final DateTime horarioInicio;
  final DateTime previsaoRetorno;
  final bool possuiAcampamento;
  final int quantidadeParticipantes;
  final bool presencaMenores;
  final String? idadesMenores;
  final String statusAtividade; // PREP, INCD, FINA

  AtividadeModel({
    required this.idAtividade,
    this.idUsuario,
    this.nomeUsuario,
    required this.trilhaRegiao,
    required this.horarioInicio,
    required this.previsaoRetorno,
    required this.possuiAcampamento,
    required this.quantidadeParticipantes,
    required this.presencaMenores,
    this.idadesMenores,
    required this.statusAtividade,
  });

  factory AtividadeModel.fromJson(Map<String, dynamic> json) {
    return AtividadeModel(
      idAtividade: json['idAtividade'] ?? 0,
      idUsuario: json['idUsuario'],
      nomeUsuario: json['nomeUsuario'],
      trilhaRegiao: json['trilhaRegiao'] ?? '',
      horarioInicio: DateTime.tryParse(json['horarioInicio'] ?? '') ?? DateTime.now(),
      previsaoRetorno: DateTime.tryParse(json['previsaoRetorno'] ?? '') ?? DateTime.now(),
      possuiAcampamento: json['possuiAcampamento'] == true || json['possuiAcampamento'] == 1,
      quantidadeParticipantes: json['quantidadeParticipantes'] ?? 1,
      presencaMenores: json['presencaMenores'] == true || json['presencaMenores'] == 1,
      idadesMenores: json['idadesMenores'],
      statusAtividade: json['statusAtividade'] ?? 'PREP',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idAtividade': idAtividade,
      'trilhaRegiao': trilhaRegiao,
      'horarioInicio': horarioInicio.toIso8601String(),
      'previsaoRetorno': previsaoRetorno.toIso8601String(),
      'possuiAcampamento': possuiAcampamento,
      'quantidadeParticipantes': quantidadeParticipantes,
      'presencaMenores': presencaMenores,
      'idadesMenores': idadesMenores,
      'statusAtividade': statusAtividade,
    };
  }

  bool get estaEmAndamento => statusAtividade == 'INCD';
  bool get estaPreparada => statusAtividade == 'PREP';
  bool get estaFinalizada => statusAtividade == 'FINA';

  String get statusAtividadeDescricao {
    switch (statusAtividade) {
      case 'PREP':
        return 'Previamente Preparada';
      case 'INCD':
        return 'Iniciada';
      case 'FINA':
        return 'Finalizada';
      default:
        return statusAtividade;
    }
  }

  String statusAtividadeDescricaoLocalizada(AppLocalizations l10n) {
    switch (statusAtividade) {
      case 'PREP':
        return l10n.statusAtividadePrep;
      case 'INCD':
        return l10n.statusAtividadeIncd;
      case 'FINA':
        return l10n.statusAtividadeFina;
      default:
        return statusAtividade;
    }
  }
}
