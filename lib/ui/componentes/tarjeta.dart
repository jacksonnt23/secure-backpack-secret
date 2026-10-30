import 'package:flutter/material.dart';

import '../tema.dart';

/// Caja con fondo, borde redondeado y sombra opcional. Es la base de casi
/// todas las secciones de la pantalla.
class Tarjeta extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? bordeColor;

  /// 0 = sin resplandor. Cuanto más alto, más brilla el borde.
  final double resplandor;
  final double radio;

  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.bordeColor,
    this.resplandor = 0,
    this.radio = 22,
  });

  @override
  Widget build(BuildContext context) {
    final borde = bordeColor ?? Paleta.borde;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: padding,
      decoration: BoxDecoration(
        color: Paleta.superficie,
        borderRadius: BorderRadius.circular(radio),
        border: Border.all(color: borde, width: 1),
        boxShadow: resplandor > 0
            ? [
                BoxShadow(
                  color: borde.withValues(alpha: 0.22 * resplandor),
                  blurRadius: 34 * resplandor,
                  spreadRadius: -6,
                ),
              ]
            : const [],
      ),
      child: child,
    );
  }
}

/// Título chico para separar secciones dentro de una tarjeta.
class TituloSeccion extends StatelessWidget {
  final String texto;
  final Widget? accion;

  const TituloSeccion(this.texto, {super.key, this.accion});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          texto,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Paleta.textoTenue,
          ),
        ),
        const Spacer(),
        if (accion != null) accion!,
      ],
    );
  }
}
