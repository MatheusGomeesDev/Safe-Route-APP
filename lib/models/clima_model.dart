/// Condição climática simplificada a partir do código meteorológico WMO
/// retornado pela Open-Meteo (https://open-meteo.com/en/docs#weathervariables).
enum CondicaoClima { ensolarado, nublado, chuvoso }

class ClimaDiario {
  final double tempMaxima;
  final double tempMinima;
  final int chanceChuva;
  final int codigoTempo;
  final String localResolvido;

  ClimaDiario({
    required this.tempMaxima,
    required this.tempMinima,
    required this.chanceChuva,
    required this.codigoTempo,
    required this.localResolvido,
  });

  // Códigos WMO de precipitação (chuva/chuvisco/neve/tempestade).
  static const _codigosChuva = {
    51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 71, 73, 75, 77, 80, 81, 82, 85, 86, 95, 96, 99,
  };
  // Códigos WMO de nublado/neblina (sem precipitação).
  static const _codigosNublado = {1, 2, 3, 45, 48};

  CondicaoClima get condicao {
    if (chanceChuva >= 50) return CondicaoClima.chuvoso;
    if (_codigosChuva.contains(codigoTempo) || _codigosNublado.contains(codigoTempo)) {
      return CondicaoClima.nublado;
    }
    return CondicaoClima.ensolarado;
  }

  factory ClimaDiario.fromOpenMeteo(Map<String, dynamic> daily, {required String localResolvido}) {
    final tempsMax = daily['temperature_2m_max'] as List;
    final tempsMin = daily['temperature_2m_min'] as List;
    final chuvas = daily['precipitation_probability_max'] as List?;
    final codigos = daily['weathercode'] as List?;

    return ClimaDiario(
      tempMaxima: (tempsMax[0] as num).toDouble(),
      tempMinima: (tempsMin[0] as num).toDouble(),
      chanceChuva: chuvas != null && chuvas.isNotEmpty ? (chuvas[0] as num).toInt() : 0,
      codigoTempo: codigos != null && codigos.isNotEmpty ? (codigos[0] as num).toInt() : 0,
      localResolvido: localResolvido,
    );
  }
}
