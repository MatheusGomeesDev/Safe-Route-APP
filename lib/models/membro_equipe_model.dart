class MembroEquipeModel {
  final int idMembro;
  final int idEquipe;
  final String? identificacaoEquipe;
  final int idUsuario;
  final String? nomeUsuario;
  final String statusMembro; // PEND, APRO, RECU
  final DateTime? dataCadastro;

  MembroEquipeModel({
    required this.idMembro,
    required this.idEquipe,
    this.identificacaoEquipe,
    required this.idUsuario,
    this.nomeUsuario,
    required this.statusMembro,
    this.dataCadastro,
  });

  factory MembroEquipeModel.fromJson(Map<String, dynamic> json) {
    return MembroEquipeModel(
      idMembro: json['idMembro'] ?? 0,
      idEquipe: json['idEquipe'] ?? 0,
      identificacaoEquipe: json['identificacaoEquipe'],
      idUsuario: json['idUsuario'] ?? 0,
      nomeUsuario: json['nomeUsuario'],
      statusMembro: json['statusMembro'] ?? 'PEND',
      dataCadastro: json['dataCadastro'] != null ? DateTime.tryParse(json['dataCadastro']) : null,
    );
  }

  bool get estaPendente => statusMembro == 'PEND';
  bool get estaAprovado => statusMembro == 'APRO';
  bool get estaRecusado => statusMembro == 'RECU';
}
