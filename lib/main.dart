import 'package:flutter/material.dart';

import 'servicios/notificador.dart';
import 'ui/pantalla_principal.dart';
import 'ui/tema.dart';

/// Arranca la app: deja listas las notificaciones y abre la pantalla.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Las notificaciones solo se usan en Android. En web, escritorio y tests
  // estas dos llamadas no hacen nada.
  await Notificador.instancia.inicializar();
  await Notificador.instancia.pedirPermisoAndroid();

  runApp(const SecureBackpackApp());
}

/// La app en sí: tema oscuro y pantalla principal.
class SecureBackpackApp extends StatelessWidget {
  const SecureBackpackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Secure Backpack',
      theme: construirTema(),
      home: const PantallaPrincipal(),
    );
  }
}
