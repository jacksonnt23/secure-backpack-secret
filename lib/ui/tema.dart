import 'package:flutter/material.dart';

/// Paleta. Arranca de la que ya tenías y la profundiza un poco para que el
/// fondo, las superficies y los bordes se diferencien mejor en pantalla grande.
class Paleta {
  static const fondo = Color(0xFF060910);
  static const fondoAlto = Color(0xFF0A1018); // degradé superior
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

/// Breakpoints. Debajo de [Breakpoints.escritorio] se usa el layout móvil.
class Breakpoints {
  static const double escritorio = 900;
  static const double anchoMaximo = 1500;

  static bool esEscritorio(double ancho) => ancho >= escritorio;
}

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

/// Degradé de fondo con un halo cian arriba, como en la referencia.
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
