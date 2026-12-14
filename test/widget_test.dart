import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:creditcontrol/main.dart';

void main() {
  testWidgets(
    'Verificar pantalla de bienvenida de CreditControl',
    (WidgetTester tester) async {

      await tester.pumpWidget(
        const CreditControlApp(),
      );

      expect(
        find.text('CreditControl'),
        findsOneWidget,
      );

      expect(
        find.text('Bienvenido a CreditControl'),
        findsOneWidget,
      );

      expect(
        find.text('Comenzar'),
        findsOneWidget,
      );

      expect(
        find.byIcon(Icons.credit_card),
        findsOneWidget,
      );
    },
  );
}