import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../servicios/servicio_mochila.dart';
import '../tema.dart';
import 'tarjeta.dart';

/// Resume lo último que pasó: el último evento y cuántas alarmas hubo.
/// La mochila no manda ubicación, solo eventos del sistema.
class TarjetaActividad extends StatelessWidget {
  final ServicioMochila servicio;

  const TarjetaActividad({super.key, required this.servicio});

  @override
  Widget build(BuildContext context) {
    final ultimo =
        servicio.historial.isNotEmpty ? servicio.historial.first : null;

    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TituloSeccion('Última actividad'),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.sensors, size: 20, color: Paleta.cian),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ultimo == null ? 'Todavía no hubo actividad' : ultimo.mensaje,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Paleta.textoTenue,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (ultimo != null) ...[
                const SizedBox(width: 12),
                Text(
                  ultimo.horaFormateada,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Paleta.textoTenue,
                    fontFeatures: [ui.FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.notifications_active_outlined,
                size: 20,
                color: Paleta.rojo,
              ),
              const SizedBox(width: 12),
              Text(
                'Alarmas registradas: ${servicio.alarmas}',
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
