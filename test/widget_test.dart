import 'package:flutter_test/flutter_test.dart';

import 'package:secure_backpack/main.dart';

void main() {
  testWidgets('Secure Backpack renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SecureBackpackApp());

    // En modo test el servicio BLE no se toca (guard FLUTTER_TEST en el
    // constructor), así que el render no crashea. Verificamos el texto de la
    // marca que aparece en la app (macro, no detalle).
    expect(find.text('Secure Backpack'), findsOneWidget);
    expect(find.text('Conectar'), findsOneWidget);
  });
}