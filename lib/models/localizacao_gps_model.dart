class LocalizacaoGpsModel {
  final int? idLocalizacao;
  final int idAtividade;
  final double latitude;
  final double longitude;
  final DateTime dataHoraRegistro;
  final bool sincronizado;

  LocalizacaoGpsModel({
    this.idLocalizacao,
    required this.idAtividade,
    required this.latitude,
    required this.longitude,
    required this.dataHoraRegistro,
    this.sincronizado = true,
  });

  factory LocalizacaoGpsModel.fromJson(Map<String, dynamic> json) {
    return LocalizacaoGpsModel(
      idLocalizacao: json['idLocalizacao'],
      idAtividade: json['idAtividade'] ?? 0,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      dataHoraRegistro: DateTime.tryParse(json['dataHoraRegistro'] ?? '') ?? DateTime.now(),
      sincronizado: json['sincronizado'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (idLocalizacao != null) 'idLocalizacao': idLocalizacao,
      'idAtividade': idAtividade,
      'latitude': latitude,
      'longitude': longitude,
      'dataHoraRegistro': dataHoraRegistro.toIso8601String(),
      'sincronizado': sincronizado,
    };
  }
}
