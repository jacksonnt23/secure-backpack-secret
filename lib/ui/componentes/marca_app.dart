import 'package:flutter/material.dart';

import '../tema.dart';

/// Logo de la app con el nombre y el subtítulo. [tamano] escala todo junto.
class MarcaApp extends StatelessWidget {
  final double tamano;
  const MarcaApp({super.key, this.tamano = 1});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38 * tamano,
          height: 38 * tamano,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12 * tamano),
            gradient: const LinearGradient(
              colors: [Paleta.cian, Paleta.cianProfundo],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Paleta.cian.withValues(alpha: 0.35),
                blurRadius: 18,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Icon(
            Icons.shield_outlined,
            size: 21 * tamano,
            color: const Color(0xFF00131C),
          ),
        ),
        SizedBox(width: 12 * tamano),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Secure Backpack',
              style: TextStyle(
                fontSize: 17 * tamano,
                height: 1.15,
                fontWeight: FontWeight.w700,
                color: Paleta.texto,
              ),
            ),
            Text(
              'Control del dispositivo Faniot',
              style: TextStyle(fontSize: 12 * tamano, color: Paleta.textoTenue),
            ),
          ],
        ),
      ],
    );
  }
}
