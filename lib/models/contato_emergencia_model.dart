class ContatoEmergenciaModel {
  final int? idContato;
  final int? idUsuario;
  final String nomeContato;
  final String telefoneContato;

  ContatoEmergenciaModel({
    this.idContato,
    this.idUsuario,
    required this.nomeContato,
    required this.telefoneContato,
  });

  factory ContatoEmergenciaModel.fromJson(Map<String, dynamic> json) {
    return ContatoEmergenciaModel(
      idContato: json['idContato'],
      idUsuario: json['idUsuario'],
      nomeContato: json['nomeContato'] ?? '',
      telefoneContato: json['telefoneContato'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (idContato != null) 'idContato': idContato,
      if (idUsuario != null) 'idUsuario': idUsuario,
      'nomeContato': nomeContato,
      'telefoneContato': telefoneContato,
    };
  }
}
