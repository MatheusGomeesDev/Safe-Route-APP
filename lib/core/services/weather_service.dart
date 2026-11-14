import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../models/clima_model.dart';
import 'gps_service.dart';

/// Consulta a previsão do tempo usando a Open-Meteo (https://open-meteo.com),
/// uma API pública gratuita que não exige chave de API.
class WeatherService {
  static const _geocodeUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';

  /// Tenta geocodificar [localTexto] (nome da trilha/região). Se não houver
  /// resultado, cai para a posição GPS atual do dispositivo. Retorna a
  /// previsão diária para [data], ou null se nada puder ser resolvido.
  static Future<ClimaDiario?> consultarPrevisao({
    required String localTexto,
    required DateTime data,
  }) async {
    double? lat;
    double? lon;
    String localResolvido = localTexto.trim();

    if (localResolvido.length >= 3) {
      final geo = await _geocodificar(localResolvido);
      if (geo != null) {
        lat = geo['lat'] as double;
        lon = geo['lon'] as double;
        localResolvido = geo['nome'] as String;
      }
    }

    if (lat == null || lon == null) {
      final posicao = await GpsService.obterPosicaoAtual();
      if (posicao == null) return null;
      lat = posicao.latitude;
      lon = posicao.longitude;
      if (localResolvido.isEmpty) localResolvido = 'Sua localização atual';
    }

    try {
      final dataStr = _formatarData(data);
      final uri = Uri.parse(_forecastUrl).replace(queryParameters: {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'daily': 'weathercode,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'auto',
        'start_date': dataStr,
        'end_date': dataStr,
      });

      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;

      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final daily = json['daily'] as Map<String, dynamic>?;
      if (daily == null) return null;

      final tempsMax = daily['temperature_2m_max'] as List?;
      final tempsMin = daily['temperature_2m_min'] as List?;
      if (tempsMax == null || tempsMax.isEmpty || tempsMax[0] == null) return null;
      if (tempsMin == null || tempsMin.isEmpty || tempsMin[0] == null) return null;

      return ClimaDiario.fromOpenMeteo(daily, localResolvido: localResolvido);
    } catch (_) {
      return null;
    }
  }

  /// Geocodifica [nomeOuRegiao] e retorna sua coordenada central, ou null se
  /// o texto for curto demais ou não houver resultado. Reaproveitado pelo
  /// download de mapa offline, que precisa do mesmo centro usado no clima.
  static Future<LatLng?> resolverCoordenadas(String nomeOuRegiao) async {
    final nome = nomeOuRegiao.trim();
    if (nome.length < 3) return null;
    final geo = await _geocodificar(nome);
    if (geo == null) return null;
    return LatLng(geo['lat'] as double, geo['lon'] as double);
  }

  static Future<Map<String, dynamic>?> _geocodificar(String nome) async {
    try {
      final uri = Uri.parse(_geocodeUrl).replace(queryParameters: {
        'name': nome,
        'count': '1',
        'language': 'pt',
        'format': 'json',
      });
      final resp = await http.get(uri).timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return null;

      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final results = json['results'] as List?;
      if (results == null || results.isEmpty) return null;

      final r = results[0] as Map<String, dynamic>;
      return {
        'lat': (r['latitude'] as num).toDouble(),
        'lon': (r['longitude'] as num).toDouble(),
        'nome': (r['name'] as String?) ?? nome,
      };
    } catch (_) {
      return null;
    }
  }

  static String _formatarData(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }
}
