import 'package:flutter/material.dart';

import '../tema.dart';

/// Dato corto con icono: por ejemplo el tiempo conectado o la cantidad de
/// alarmas. Arriba va el valor grande y abajo la etiqueta.
class ChipMetrica extends StatelessWidget {
  final String valor;
  final String etiqueta;
  final IconData icono;
  final Color color;

  const ChipMetrica({
    super.key,
    required this.valor,
    required this.etiqueta,
    required this.icono,
    this.color = Paleta.cian,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Paleta.superficieAlta,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Paleta.borde),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 18, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: Paleta.texto,
                ),
              ),
              Text(
                etiqueta,
                style: const TextStyle(fontSize: 12, color: Paleta.textoTenue),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
