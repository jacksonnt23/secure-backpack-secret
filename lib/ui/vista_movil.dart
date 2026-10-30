import 'package:flutter/material.dart';

import 'pantalla_backpack.dart';
import 'tema.dart';
import 'widgets/anillo_estado.dart';
import 'widgets/comunes.dart';
import 'widgets/panel_historial.dart';

/// Diseño para teléfonos: una sola columna, controles grandes, scroll cómodo.
class VistaMovil extends StatelessWidget {
  final DatosPantalla datos;

  const VistaMovil({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    final servicio = datos.servicio;
    final ancho = MediaQuery.sizeOf(context).width;
    final tamanoAnillo = (ancho - 72).clamp(200.0, 320.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            const Expanded(child: MarcaApp()),
            if (datos.conectado)
              IconButton(
                onPressed: datos.alDesconectar,
                icon: const Icon(Icons.power_settings_new, color: Paleta.textoTenue),
                tooltip: 'Desconectar',
              ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: PildoraConexion(
            conectado: datos.conectado,
            texto: datos.conectado ? servicio.nombreDispositivo : 'Sin dispositivo',
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: AnilloEstado(
            progreso: datos.progreso,
            color: datos.color,
            encabezado: 'Estado',
            titulo: datos.titulo,
            subtitulo: datos.subtitulo,
            icono: datos.icono,
            girando: datos.buscando,
            latiendo: datos.activado,
            tamano: tamanoAnillo.toDouble(),
          ),
        ),
        const SizedBox(height: 26),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChipMetrica(
                valor: datos.tiempoConectado,
                etiqueta: 'conectado',
                icono: Icons.schedule,
              ),
              const SizedBox(width: 10),
              ChipMetrica(
                valor: '${servicio.alarmas}',
                etiqueta: 'alarmas',
                icono: Icons.notifications_active_outlined,
                color: Paleta.rojo,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        BotonAccion(
          icono: Icons.bluetooth_searching,
          texto: datos.buscando ? 'Buscando...' : 'Conectar',
          color: Paleta.cian,
          primario: true,
          cargando: datos.buscando,
          onPressed: datos.alConectar,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: BotonAccion(
                icono: Icons.lock_outline,
                texto: 'Activar',
                color: Paleta.verde,
                cargando: servicio.enviandoComando && !datos.activado,
                onPressed: datos.alActivar,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BotonAccion(
                icono: Icons.lock_open,
                texto: 'Desactivar',
                color: Paleta.ambar,
                cargando: servicio.enviandoComando && datos.activado,
                onPressed: datos.alDesactivar,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        TarjetaActividad(servicio: servicio),
        const SizedBox(height: 22),
        PanelHistorial(eventos: servicio.historial, altoMaximo: 320),
      ],
    );
  }
}
