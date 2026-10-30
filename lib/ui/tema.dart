import 'package:flutter/material.dart';

/// Colores de la app. El fondo es casi negro y los acentos son cian, verde,
/// ámbar y rojo según el estado.
class Paleta {
  static const fondo = Color(0xFF060910);
  static const fondoAlto = Color(0xFF0A1018); // parte de arriba del degradé
  static const superficie = Color(0xFF111823);
  static const superficieAlta = Color(0xFF18212F);
  static const borde = Color(0xFF243044);

  static const cian = Color(0xFF29D3FF);
  static const cianProfundo = Color(0xFF0A84FF);
  static const verde = Color(0xFF00FFA3);
  static const ambar = Color(0xFFFFC400);
  static const rojo = Color(0xFFFF3B5C);
  static const apagado = Color(0xFF5B6472);

  static const texto = Color(0xFFE9F1FA);
  static const textoTenue = Color(0xFF8A97A8);
}

/// A partir de 900 px de ancho se usa el layout de escritorio.
class Breakpoints {
  static const double escritorio = 900;
  static const double anchoMaximo = 1500;

  static bool esEscritorio(double ancho) => ancho >= escritorio;
}

/// Tema oscuro base de Material 3.
ThemeData construirTema() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Paleta.fondo,
    colorScheme: const ColorScheme.dark(
      primary: Paleta.cian,
      secondary: Paleta.verde,
      surface: Paleta.superficie,
      error: Paleta.rojo,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Paleta.texto,
      displayColor: Paleta.texto,
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: Paleta.superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

/// Fondo de toda la app: un halo cian arriba que se apaga hacia abajo.
class FondoDegradado extends StatelessWidget {
  final Widget child;
  const FondoDegradado({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -1.1),
          radius: 1.4,
          colors: [Color(0xFF0E2430), Paleta.fondoAlto, Paleta.fondo],
          stops: [0, 0.45, 1],
        ),
      ),
      child: child,
    );
  }
}
