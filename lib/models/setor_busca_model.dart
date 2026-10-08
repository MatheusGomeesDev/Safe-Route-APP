import '../l10n/app_localizations.dart';

class SetorBuscaModel {
  final int idSetor;
  final int idOcorrencia;
  final int? idEquipe;
  final String? identificacaoEquipe;
  final int linha;
  final int coluna;
  final String statusSetor; // NAOV, BUSC, VERI
  final String? statusSetorDescricao;

  SetorBuscaModel({
    required this.idSetor,
    required this.idOcorrencia,
    this.idEquipe,
    this.identificacaoEquipe,
    required this.linha,
    required this.coluna,
    required this.statusSetor,
    this.statusSetorDescricao,
  });

  factory SetorBuscaModel.fromJson(Map<String, dynamic> json) {
    return SetorBuscaModel(
      idSetor: json['idSetor'] ?? 0,
      idOcorrencia: json['idOcorrencia'] ?? 0,
      idEquipe: json['idEquipe'],
      identificacaoEquipe: json['identificacaoEquipe'],
      linha: json['linha'] ?? 0,
      coluna: json['coluna'] ?? 0,
      statusSetor: json['statusSetor'] ?? 'NAOV',
      statusSetorDescricao: json['statusSetorDescricao'],
    );
  }

  bool get isNaoVerificado => statusSetor == 'NAOV';
  bool get isEmBusca => statusSetor == 'BUSC';
  bool get isVerificado => statusSetor == 'VERI';

  /// Rótulo textual do setor pra exibição (lista, badges), já que não existe
  /// mais um código de bloco livre — a identidade real do setor é (linha, coluna).
  String get codigoDisplay => '$linha,$coluna';

  String get statusSetorDescricaoOuCodigo {
    if (statusSetorDescricao != null && statusSetorDescricao!.isNotEmpty) {
      return statusSetorDescricao!;
    }
    switch (statusSetor) {
      case 'NAOV':
        return 'Não Verificado';
      case 'BUSC':
        return 'Em Busca';
      case 'VERI':
        return 'Verificado';
      default:
        return statusSetor;
    }
  }

  /// Versão localizada; cai no texto vindo da API (sempre em PT) só quando o
  /// backend manda algo que não corresponde a nenhum dos 3 códigos conhecidos.
  String statusSetorDescricaoLocalizada(AppLocalizations l10n) {
    switch (statusSetor) {
      case 'NAOV':
        return l10n.statusSetorNaov;
      case 'BUSC':
        return l10n.statusOcorrenciaBusc;
      case 'VERI':
        return l10n.statusSetorVeri;
      default:
        return statusSetorDescricaoOuCodigo;
    }
  }
}
