import 'package:flutter/material.dart';

import 'pantalla_principal.dart';
import 'tema.dart';
import 'componentes/anillo_estado.dart';
import 'componentes/boton_accion.dart';
import 'componentes/chip_metrica.dart';
import 'componentes/marca_app.dart';
import 'componentes/panel_historial.dart';
import 'componentes/pildora_conexion.dart';
import 'componentes/tarjeta_actividad.dart';

/// Diseño para teléfonos: una sola columna, controles grandes, scroll cómodo.
class VistaMovil extends StatelessWidget {
  final DatosPantalla datos;

  const VistaMovil({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    final servicio = datos.servicio;
    final ancho = MediaQuery.sizeOf(context).width;

    // El anillo se achica o agranda según el ancho del teléfono.
    final tamanoAnillo = (ancho - 72).clamp(200.0, 320.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      physics: const BouncingScrollPhysics(),
      children: [
        // Encabezado: marca y botón para desconectar.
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
        // Estado grande con el anillo.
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
        // Datos rápidos: tiempo conectado y alarmas.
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
        // Botón principal para conectar.
        BotonAccion(
          icono: Icons.bluetooth_searching,
          texto: datos.buscando ? 'Buscando...' : 'Conectar',
          color: Paleta.cian,
          primario: true,
          cargando: datos.buscando,
          onPressed: datos.alConectar,
        ),
        const SizedBox(height: 12),
        // Activar y desactivar, uno al lado del otro.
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
        // Última actividad y después la lista completa.
        TarjetaActividad(servicio: servicio),
        const SizedBox(height: 22),
        PanelHistorial(eventos: servicio.historial, altoMaximo: 320),
      ],
    );
  }
}
