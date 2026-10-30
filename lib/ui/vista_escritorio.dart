import 'package:flutter/material.dart';

import 'pantalla_principal.dart';
import 'tema.dart';
import 'componentes/anillo_estado.dart';
import 'componentes/boton_accion.dart';
import 'componentes/chip_metrica.dart';
import 'componentes/marca_app.dart';
import 'componentes/panel_historial.dart';
import 'componentes/pildora_conexion.dart';
import 'componentes/tarjeta.dart';
import 'componentes/tarjeta_actividad.dart';

/// Dashboard de escritorio: encabezado fijo arriba y dos columnas abajo.
/// No es la vista móvil estirada: cambia la distribución, los tamaños y
/// el historial pasa a ocupar toda la altura de su columna.
class VistaEscritorio extends StatelessWidget {
  final DatosPantalla datos;
  final double ancho;

  const VistaEscritorio({super.key, required this.datos, required this.ancho});

  @override
  Widget build(BuildContext context) {
    final servicio = datos.servicio;
    final amplio = ancho >= 1250;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.anchoMaximo),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: amplio ? 44 : 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Encabezado(datos: datos),
              const SizedBox(height: 24),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Columna izquierda: estado y métricas.
                    Expanded(
                      flex: 5,
                      child: Tarjeta(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
                        bordeColor: datos.color.withValues(alpha: 0.45),
                        resplandor: datos.conectado ? 1 : 0.35,
                        child: Column(
                          children: [
                            const Align(
                              alignment: Alignment.center,
                              child: TituloSeccion('Estado del dispositivo'),
                            ),
                            const Spacer(),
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
                                tamano: amplio ? 330 : 280,
                              ),
                            ),
                            const Spacer(),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                ChipMetrica(
                                  valor: datos.tiempoConectado,
                                  etiqueta: 'conectado',
                                  icono: Icons.schedule,
                                ),
                                ChipMetrica(
                                  valor: '${servicio.alarmas}',
                                  etiqueta: 'alarmas',
                                  icono: Icons.notifications_active_outlined,
                                  color: Paleta.rojo,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    // Columna derecha: controles, actividad e historial.
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Tarjeta(
                            padding: const EdgeInsets.all(26),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const TituloSeccion('Controles'),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: BotonAccion(
                                        icono: Icons.bluetooth_searching,
                                        texto: datos.buscando ? 'Buscando...' : 'Conectar',
                                        color: Paleta.cian,
                                        primario: true,
                                        cargando: datos.buscando,
                                        alto: 62,
                                        onPressed: datos.alConectar,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: BotonAccion(
                                        icono: Icons.lock_outline,
                                        texto: 'Activar',
                                        color: Paleta.verde,
                                        alto: 62,
                                        cargando:
                                            servicio.enviandoComando && !datos.activado,
                                        onPressed: datos.alActivar,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: BotonAccion(
                                        icono: Icons.lock_open,
                                        texto: 'Desactivar',
                                        color: Paleta.ambar,
                                        alto: 62,
                                        cargando:
                                            servicio.enviandoComando && datos.activado,
                                        onPressed: datos.alDesactivar,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 16,
                                      color: Paleta.textoTenue.withValues(alpha: 0.8),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _ayuda(datos),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Paleta.textoTenue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          TarjetaActividad(servicio: servicio),
                          const SizedBox(height: 24),
                          Expanded(
                            child: PanelHistorial(
                              eventos: servicio.historial,
                              expandido: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Texto de ayuda que cambia según el estado.
  String _ayuda(DatosPantalla datos) {
    if (!datos.conectado) {
      return 'Presioná Conectar para buscar y elegir Secure Backpack.';
    }
    if (datos.activado) {
      return 'La mochila está protegida: recibís un aviso ante un movimiento brusco.';
    }
    return 'El sistema está desactivado: tocá Activar para proteger la mochila.';
  }
}

/// Barra de arriba: marca, estado de conexión y botón para desconectar.
class _Encabezado extends StatelessWidget {
  final DatosPantalla datos;
  const _Encabezado({required this.datos});

  @override
  Widget build(BuildContext context) {
    final servicio = datos.servicio;

    return Row(
      children: [
        // Ícono de mochila que acompaña la marca.
        const Icon(Icons.backpack, color: Paleta.cian, size: 30),
        const SizedBox(width: 10),
        const MarcaApp(tamano: 1.15),
        const Spacer(),
        PildoraConexion(
          conectado: datos.conectado,
          texto: datos.conectado
              ? '${servicio.nombreDispositivo} · conectado'
              : 'Sin dispositivo',
        ),
        const SizedBox(width: 12),
        Container(
          decoration: BoxDecoration(
            color: Paleta.superficie,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Paleta.borde),
          ),
          child: IconButton(
            onPressed: datos.alDesconectar,
            icon: const Icon(Icons.power_settings_new, size: 20),
            color: datos.conectado ? Paleta.rojo : Paleta.apagado,
            tooltip: 'Desconectar',
          ),
        ),
      ],
    );
  }
}
