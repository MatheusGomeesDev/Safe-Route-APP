class PontoColaborativoModel {
  final int idPonto;
  final int? idUsuario;
  final String? nomeUsuario;
  final String tipoPonto; // AGUA, ABRG, PERG, DESM, BLOQ, ALTC
  final String? tipoPontoDescricao;
  final String? descricao;
  final double latitude;
  final double longitude;
  final DateTime dataRegistro;
  final bool statusAtivo;

  PontoColaborativoModel({
    required this.idPonto,
    this.idUsuario,
    this.nomeUsuario,
    required this.tipoPonto,
    this.tipoPontoDescricao,
    this.descricao,
    required this.latitude,
    required this.longitude,
    required this.dataRegistro,
    required this.statusAtivo,
  });

  factory PontoColaborativoModel.fromJson(Map<String, dynamic> json) {
    return PontoColaborativoModel(
      idPonto: json['idPonto'] ?? 0,
      idUsuario: json['idUsuario'],
      nomeUsuario: json['nomeUsuario'],
      tipoPonto: json['tipoPonto'] ?? 'AGUA',
      tipoPontoDescricao: json['tipoPontoDescricao'],
      descricao: json['descricao'],
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      dataRegistro: DateTime.tryParse(json['dataRegistro'] ?? '') ?? DateTime.now(),
      statusAtivo: json['statusAtivo'] == true || json['statusAtivo'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idPonto': idPonto,
      'tipoPonto': tipoPonto,
      'descricao': descricao,
      'latitude': latitude,
      'longitude': longitude,
      'dataRegistro': dataRegistro.toIso8601String(),
      'statusAtivo': statusAtivo,
    };
  }
}
