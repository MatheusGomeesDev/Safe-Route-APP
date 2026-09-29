import 'dart:async';
import 'package:geolocator/geolocator.dart';

class GpsService {
  static Future<bool> verificarEPedirPermissao() async {
    bool servicoHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicoHabilitado) {
      return false;
    }

    LocationPermission permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
      if (permissao == LocationPermission.denied) {
        return false;
      }
    }

    if (permissao == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  static Future<Position?> obterPosicaoAtual() async {
    final temPermissao = await verificarEPedirPermissao();
    if (!temPermissao) return null;

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      return await Geolocator.getLastKnownPosition();
    }
  }

  static Stream<Position> ouvirMudancasPosicao({int distanciaMinimaMetros = 10}) {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}
