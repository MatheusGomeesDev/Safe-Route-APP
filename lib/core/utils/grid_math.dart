import 'dart:math' as math;
import 'package:latlong2/latlong.dart';

class GridMath {
  static const double cellSizeMeters = 100.0;
  static const double metersPerDegreeLat = 111320.0;

  static double metersPerDegreeLng(double anchorLat) =>
      metersPerDegreeLat * math.cos(anchorLat * math.pi / 180.0);

  /// Ponto -> célula (linha, coluna) contendo esse ponto, ancorado em [anchor].
  static (int linha, int coluna) pontoParaCelula(LatLng anchor, LatLng ponto) {
    final deltaLatM = (ponto.latitude - anchor.latitude) * metersPerDegreeLat;
    final deltaLngM = (ponto.longitude - anchor.longitude) * metersPerDegreeLng(anchor.latitude);
    return (
      (deltaLatM / cellSizeMeters).floor(),
      (deltaLngM / cellSizeMeters).floor(),
    );
  }

  /// Célula (linha, coluna) -> limites geográficos da célula, ancorado em [anchor].
  static SetorBounds celulaParaBounds(LatLng anchor, int linha, int coluna) {
    final mpLng = metersPerDegreeLng(anchor.latitude);
    final southLat = anchor.latitude + (linha * cellSizeMeters) / metersPerDegreeLat;
    final northLat = anchor.latitude + ((linha + 1) * cellSizeMeters) / metersPerDegreeLat;
    final westLng = anchor.longitude + (coluna * cellSizeMeters) / mpLng;
    final eastLng = anchor.longitude + ((coluna + 1) * cellSizeMeters) / mpLng;
    return SetorBounds(minLat: southLat, maxLat: northLat, minLng: westLng, maxLng: eastLng);
  }
}

class SetorBounds {
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  const SetorBounds({
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
  });

  LatLng get centro => LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
}
