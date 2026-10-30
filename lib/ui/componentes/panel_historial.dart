import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../modelos/evento_historial.dart';
import '../tema.dart';
import 'tarjeta.dart';

/// Historial de eventos. [expandido] = ocupa todo el alto disponible
/// (escritorio); si no, se limita a [altoMaximo] (móvil).
class PanelHistorial extends StatelessWidget {
  final List<EventoHistorial> eventos;
  final bool expandido;
  final double altoMaximo;

  const PanelHistorial({
    super.key,
    required this.eventos,
    this.expandido = false,
    this.altoMaximo = 260,
  });

  @override
  Widget build(BuildContext context) {
    final lista = eventos.isEmpty
        ? const _HistorialVacio()
        : ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: !expandido,
            physics: const BouncingScrollPhysics(),
            itemCount: eventos.length,
            separatorBuilder: (_, __) => const Divider(
              height: 18,
              thickness: 1,
              color: Paleta.borde,
            ),
            itemBuilder: (context, index) => _FilaEvento(evento: eventos[index]),
          );

    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: expandido ? MainAxisSize.max : MainAxisSize.min,
        children: [
          TituloSeccion(
            'Historial de acciones',
            accion: Text(
              eventos.isEmpty ? '' : '${eventos.length}',
              style: const TextStyle(color: Paleta.textoTenue, fontSize: 13),
            ),
          ),
          const SizedBox(height: 14),
          if (expandido)
            Expanded(child: lista)
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: altoMaximo),
              child: lista,
            ),
        ],
      ),
    );
  }
}

/// Lo que se ve cuando todavía no hay eventos.
class _HistorialVacio extends StatelessWidget {
  const _HistorialVacio();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Row(
          children: [
            Icon(Icons.timeline, size: 20, color: Paleta.textoTenue.withValues(alpha: 0.7)),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'Todavía no pasó nada. Conectá el dispositivo para empezar a registrar.',
                style: TextStyle(fontSize: 14, color: Paleta.textoTenue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una línea del historial: punto de color, hora y mensaje.
class _FilaEvento extends StatelessWidget {
  final EventoHistorial evento;
  const _FilaEvento({required this.evento});

  @override
  Widget build(BuildContext context) {
    // Rojo para alarmas, ámbar para errores y blanco para el resto.
    final color = evento.esAlarma
        ? Paleta.rojo
        : evento.esError
            ? Paleta.ambar
            : Paleta.texto;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: evento.esAlarma ? Paleta.rojo : Paleta.cian,
            boxShadow: evento.esAlarma
                ? [const BoxShadow(color: Paleta.rojo, blurRadius: 8)]
                : const [],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          evento.horaFormateada,
          style: const TextStyle(
            fontSize: 13,
            color: Paleta.textoTenue,
            fontFeatures: [ui.FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            evento.mensaje,
            style: TextStyle(
              fontSize: 15,
              height: 1.3,
              color: color,
              fontWeight: evento.esAlarma ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
