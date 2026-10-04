import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ícone/cor de cada tipo de ponto colaborativo (AGUA, CACH, ABRG, PERG, DESM, BLOQ, ALTC),
/// compartilhado entre o mapa, a lista de pontos e o diálogo de cadastro.
class PontoVisual {
  final IconData icon;
  final Color cor;

  const PontoVisual(this.icon, this.cor);

  static const Map<String, PontoVisual> _mapa = {
    'AGUA': PontoVisual(Icons.water_drop, Colors.blue),
    'CACH': PontoVisual(Icons.water, Colors.teal),
    'ABRG': PontoVisual(Icons.night_shelter, Colors.brown),
    'PERG': PontoVisual(Icons.warning_amber_rounded, AppTheme.sosRed),
    'DESM': PontoVisual(Icons.terrain, Colors.deepOrange),
    'BLOQ': PontoVisual(Icons.block, Colors.blueGrey),
    'ALTC': PontoVisual(Icons.alt_route, Colors.amber),
  };

  static PontoVisual de(String tipoPonto) =>
      _mapa[tipoPonto] ?? const PontoVisual(Icons.place, Colors.orange);
}
