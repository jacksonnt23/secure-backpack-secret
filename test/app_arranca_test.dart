import 'package:flutter_test/flutter_test.dart';

import 'package:secure_backpack/main.dart';

void main() {
  // Prueba rápida: la app se dibuja sin romperse y muestra lo básico.
  testWidgets('la app arranca y muestra la pantalla principal',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SecureBackpackApp());

    // En tests el servicio BLE no se toca, así que el render no crashea.
    expect(find.text('Secure Backpack'), findsOneWidget);
    expect(find.text('Conectar'), findsOneWidget);
  });
}
