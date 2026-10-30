import 'package:flutter/material.dart';

import '../tema.dart';

/// Indicador redondeado del encabezado: un punto de color y el nombre del
/// dispositivo (o "Sin dispositivo").
class PildoraConexion extends StatelessWidget {
  final bool conectado;
  final String texto;

  const PildoraConexion({
    super.key,
    required this.conectado,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    final color = conectado ? Paleta.verde : Paleta.apagado;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Paleta.superficie,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color, blurRadius: 8)],
            ),
          ),
          const SizedBox(width: 9),
          Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: conectado ? Paleta.texto : Paleta.textoTenue,
            ),
          ),
        ],
      ),
    );
  }
}
