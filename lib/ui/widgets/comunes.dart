import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../servicios/servicio_backpack.dart';
import '../tema.dart';

/// Superficie base de todo el dashboard.
class Tarjeta extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? bordeColor;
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

/// Título chico de sección. Sin mayúsculas forzadas: se lee mejor.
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

/// Chip de métrica, inspirado en la fila de datos de la referencia.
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

/// Botón de acción. [primario] lo pinta relleno con degradé; si no, va outline.
class BotonAccion extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color color;
  final VoidCallback? onPressed;
  final bool primario;
  final bool cargando;
  final double alto;

  const BotonAccion({
    super.key,
    required this.icono,
    required this.texto,
    required this.color,
    required this.onPressed,
    this.primario = false,
    this.cargando = false,
    this.alto = 58,
  });

  @override
  Widget build(BuildContext context) {
    final habilitado = onPressed != null && !cargando;
    final activo = habilitado ? color : Paleta.apagado;

    return SizedBox(
      height: alto,
      width: double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: primario && habilitado
              ? LinearGradient(
                  colors: [activo, Color.lerp(activo, Paleta.cianProfundo, 0.6)!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: primario && habilitado ? null : Paleta.superficieAlta,
          border: Border.all(
            color: primario && habilitado ? Colors.transparent : activo.withValues(alpha: 0.55),
            width: 1.2,
          ),
          boxShadow: habilitado
              ? [
                  BoxShadow(
                    color: activo.withValues(alpha: primario ? 0.4 : 0.18),
                    blurRadius: 24,
                    spreadRadius: -6,
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (cargando)
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation(
                          primario ? Colors.black : activo,
                        ),
                      ),
                    )
                  else
                    Icon(
                      icono,
                      size: 21,
                      color: primario && habilitado ? const Color(0xFF00131C) : activo,
                    ),
                  const SizedBox(width: 11),
                  Text(
                    texto,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: primario && habilitado ? const Color(0xFF00131C) : activo,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Píldora de conexión del encabezado (punto + texto).
class PildoraConexion extends StatelessWidget {
  final bool conectado;
  final String texto;

  const PildoraConexion({super.key, required this.conectado, required this.texto});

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

/// Marca de la app (logo + nombre).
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
              BoxShadow(color: Paleta.cian.withValues(alpha: 0.35), blurRadius: 18, spreadRadius: -4),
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

/// Tarjeta de actividad: muestra el último evento del sistema (conectada,
/// activado, desactivado, alarma, desconectada) y las alarmas registradas.
/// Sin GPS ni ubicación: la mochila solo genera eventos del sistema.
class TarjetaActividad extends StatelessWidget {
  final ServicioBackpack servicio;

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
                      fontSize: 15, color: Paleta.textoTenue),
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
              const Icon(Icons.notifications_active_outlined,
                  size: 20, color: Paleta.rojo),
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
