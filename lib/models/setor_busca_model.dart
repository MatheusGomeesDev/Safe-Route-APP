class SetorBuscaModel {
  final int idSetor;
  final int idOcorrencia;
  final int? idEquipe;
  final String? identificacaoEquipe;
  final String codigoBloco; // Ex: A1, A2, B1
  final String statusSetor; // NAOV, BUSC, VERI
  final String? statusSetorDescricao;

  SetorBuscaModel({
    required this.idSetor,
    required this.idOcorrencia,
    this.idEquipe,
    this.identificacaoEquipe,
    required this.codigoBloco,
    required this.statusSetor,
    this.statusSetorDescricao,
  });

  factory SetorBuscaModel.fromJson(Map<String, dynamic> json) {
    return SetorBuscaModel(
      idSetor: json['idSetor'] ?? 0,
      idOcorrencia: json['idOcorrencia'] ?? 0,
      idEquipe: json['idEquipe'],
      identificacaoEquipe: json['identificacaoEquipe'],
      codigoBloco: json['codigoBloco'] ?? '',
      statusSetor: json['statusSetor'] ?? 'NAOV',
      statusSetorDescricao: json['statusSetorDescricao'],
    );
  }

  bool get isNaoVerificado => statusSetor == 'NAOV';
  bool get isEmBusca => statusSetor == 'BUSC';
  bool get isVerificado => statusSetor == 'VERI';
}
