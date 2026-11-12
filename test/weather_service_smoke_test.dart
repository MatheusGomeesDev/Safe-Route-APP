import 'package:flutter_test/flutter_test.dart';
import 'package:safe_route_app/core/services/weather_service.dart';
import 'package:safe_route_app/models/clima_model.dart';

void main() {
  group('ClimaDiario.condicao', () {
    test('chance de chuva baixa com código de chuva NÃO deve virar "chuvoso"', () {
      // Caso relatado: máx 28°/mín 14°, 20% de chance, código indicando chuva leve (61).
      final clima = ClimaDiario(
        tempMaxima: 28,
        tempMinima: 14,
        chanceChuva: 20,
        codigoTempo: 61,
        localResolvido: 'Teste',
      );
      expect(clima.condicao, CondicaoClima.nublado);
    });

    test('chance de chuva >= 50% deve ser "chuvoso"', () {
      final clima = ClimaDiario(
        tempMaxima: 22,
        tempMinima: 15,
        chanceChuva: 70,
        codigoTempo: 61,
        localResolvido: 'Teste',
      );
      expect(clima.condicao, CondicaoClima.chuvoso);
    });

    test('código limpo (0) e chance baixa deve ser "ensolarado"', () {
      final clima = ClimaDiario(
        tempMaxima: 30,
        tempMinima: 20,
        chanceChuva: 5,
        codigoTempo: 0,
        localResolvido: 'Teste',
      );
      expect(clima.condicao, CondicaoClima.ensolarado);
    });
  });

  test('consultarPrevisao resolve clima real para uma cidade conhecida (Curitiba)', () async {
    final amanha = DateTime.now().add(const Duration(days: 1));

    final clima = await WeatherService.consultarPrevisao(
      localTexto: 'Curitiba',
      data: amanha,
    );

    expect(clima, isNotNull, reason: 'Open-Meteo deveria geocodificar "Curitiba" e retornar previsão');
    expect(clima!.localResolvido, 'Curitiba');
    expect(clima.tempMaxima, greaterThan(clima.tempMinima));
    expect(clima.chanceChuva, inInclusiveRange(0, 100));
    expect(clima.condicao, isA<CondicaoClima>());

    // ignore: avoid_print
    print('Clima resolvido: ${clima.localResolvido} | max=${clima.tempMaxima} min=${clima.tempMinima} '
        'chuva=${clima.chanceChuva}% codigo=${clima.codigoTempo} condicao=${clima.condicao}');
  });
}
