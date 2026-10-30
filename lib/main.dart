import 'package:flutter/material.dart';

import 'servicios/notificador.dart';
import 'ui/pantalla_backpack.dart';
import 'ui/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Notificaciones de ALARMA en el teléfono (Android 13+ pide permiso).
  // Dentro de [Notificador.instancia] ya hay guards de plataforma, así que
  // en web / debug / tests / escritorio estas dos llamadas quedan inertes.
  await Notificador.instancia.inicializar();
  await Notificador.instancia.pedirPermisoAndroid();

  runApp(const SecureBackpackApp());
}

class SecureBackpackApp extends StatelessWidget {
  const SecureBackpackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Secure Backpack',
      theme: construirTema(),
      home: const PantallaBackpack(),
    );
  }
}
