import 'package:flutter_test/flutter_test.dart';

import 'package:ecodelivery/main.dart';

void main() {
  testWidgets('Muestra el titulo EcoDelivery al arrancar', (WidgetTester tester) async {
    await tester.pumpWidget(const EcoDeliveryApp());
    await tester.pump();

    expect(find.text('EcoDelivery'), findsOneWidget);
  });
}
