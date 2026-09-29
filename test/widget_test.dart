import 'package:flutter_test/flutter_test.dart';
import 'package:safe_route_app/main.dart';

void main() {
  testWidgets('Verifica inicialização do SafeRouteApp', (WidgetTester tester) async {
    await tester.pumpWidget(const SafeRouteApp());
    expect(find.byType(SafeRouteApp), findsOneWidget);
  });
}
