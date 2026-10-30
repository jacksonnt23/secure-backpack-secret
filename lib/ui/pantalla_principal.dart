import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../servicios/notificador.dart';
import '../servicios/servicio_mochila.dart';
import 'tema.dart';
import 'vista_escritorio.dart';
import 'vista_movil.dart';

/// Todo lo que necesitan las dos vistas ya calculado, para que el layout solo
/// dibuje y no repita reglas de negocio.
class DatosPantalla {
  final ServicioMochila servicio;
  final Color color;
  final double progreso;
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final String tiempoConectado;
  final VoidCallback? alConectar;
  final VoidCallback? alActivar;
  final VoidCallback? alDesactivar;
  final VoidCallback? alDesconectar;

  const DatosPantalla({
    required this.servicio,
    required this.color,
    required this.progreso,
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.tiempoConectado,
    required this.alConectar,
    required this.alActivar,
    required this.alDesactivar,
    required this.alDesconectar,
  });

  /// Colores y textos que dependen del estado.
  bool get conectado => servicio.estado.hayConexion;
  bool get activado => servicio.estado == EstadoBackpack.activado;
  bool get buscando => servicio.buscando;
}

/// Pantalla principal: escucha el servicio, arma los datos y elige el layout.
class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal>
    with WidgetsBindingObserver {
  // La misma instancia que usa toda la app.
  final ServicioMochila servicio = ServicioMochila.instancia;
  Timer? _reloj;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Solo para refrescar el contador de tiempo conectado.
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && servicio.conectadoDesde != null) setState(() {});
    });
    // No hay conexión automática: todo arranca con el botón Conectar.
  }

  /// Sabe si la app está visible o en segundo plano. Con la app abierta, la
  /// alarma se muestra en pantalla y no hace falta la notificación.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    servicio.appEnPrimerPlano = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) {
      // Al volver, la alarma ya se ve dentro de la app: se limpia la
      // notificación que haya quedado en la barra.
      unawaited(Notificador.instancia.cancelarAlarma());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reloj?.cancel();
    // El servicio no se destruye: es compartido y vive todo el proceso.
    super.dispose();
  }

  /// Diálogo para elegir entre los dispositivos encontrados (Android).
  /// En web el selector lo pone el navegador.
  Future<BluetoothDevice?> _elegirDispositivo(List<ScanResult> resultados) {
    return showDialog<BluetoothDevice>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dispositivos encontrados'),
        content: SizedBox(
          width: 420,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: resultados.length,
            itemBuilder: (context, index) {
              // Lista simple para el usuario final: solo el nombre del
              // dispositivo. Nada de dBm, RSSI, MAC ni UUIDs.
              final resultado = resultados[index];
              final nombre = resultado.device.platformName.isNotEmpty
                  ? resultado.device.platformName
                  : 'Dispositivo sin nombre';

              return ListTile(
                leading: const Icon(Icons.bluetooth, color: Paleta.cian),
                title: Text(nombre),
                onTap: () => Navigator.pop(context, resultado.device),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  /// Tiempo desde que se conectó, en formato H:MM:SS o MM:SS.
  String _tiempoConectado() {
    final desde = servicio.conectadoDesde;
    if (desde == null) return '—';
    final d = DateTime.now().difference(desde);
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  /// Calcula color, ícono y textos según el estado actual.
  DatosPantalla _construirDatos() {
    final estado = servicio.estado;
    final alarma = servicio.alarmaActiva;

    // Con alarma activa el círculo pasa a estado de alarma (rojo), pero los
    // botones Activar/Desactivar siguen habilitados: la alarma no bloquea los
    // controles.
    final color = alarma
        ? Paleta.rojo
        : switch (estado) {
            EstadoBackpack.activado => Paleta.verde,
            EstadoBackpack.conectado || EstadoBackpack.desactivado => Paleta.cian,
            EstadoBackpack.desconectado => Paleta.apagado,
          };

    final progreso = switch (estado) {
      EstadoBackpack.activado => 1.0,
      EstadoBackpack.conectado => 0.55,
      EstadoBackpack.desactivado => 0.55,
      EstadoBackpack.desconectado => 0.0,
    };

    final icono = alarma
        ? Icons.warning_amber_rounded
        : switch (estado) {
            EstadoBackpack.activado => Icons.verified_user,
            EstadoBackpack.conectado || EstadoBackpack.desactivado =>
              Icons.bluetooth_connected,
            EstadoBackpack.desconectado => Icons.bluetooth_disabled,
          };

    final titulo = alarma
        ? 'Alarma activada'
        : servicio.buscando
            ? 'Buscando'
            : estado.etiqueta;

    final subtitulo = alarma
        ? 'La mochila detectó un movimiento brusco'
        : switch (estado) {
            EstadoBackpack.activado => 'La mochila está protegida',
            EstadoBackpack.conectado => 'Sistema listo para usarse',
            EstadoBackpack.desactivado => 'Sistema desactivado',
            EstadoBackpack.desconectado => servicio.buscando
                ? 'Buscando el dispositivo'
                : 'Conecta el dispositivo para empezar',
          };

    return DatosPantalla(
      servicio: servicio,
      color: color,
      progreso: progreso,
      icono: icono,
      titulo: titulo,
      subtitulo: subtitulo,
      tiempoConectado: _tiempoConectado(),
      alConectar: servicio.estado.hayConexion || servicio.buscando
          ? null
          : () => servicio.conectar(elegirDispositivo: _elegirDispositivo),
      alActivar: servicio.puedeActivar ? servicio.activarSistema : null,
      alDesactivar: servicio.puedeDesactivar ? servicio.desactivarSistema : null,
      alDesconectar: servicio.estado.hayConexion ? servicio.desconectar : null,
    );
  }

  /// Dibuja el fondo y elige vista móvil o escritorio según el ancho.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FondoDegradado(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: servicio,
            builder: (context, _) {
              final datos = _construirDatos();

              return LayoutBuilder(
                builder: (context, constraints) {
                  return Breakpoints.esEscritorio(constraints.maxWidth)
                      ? VistaEscritorio(datos: datos, ancho: constraints.maxWidth)
                      : VistaMovil(datos: datos);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
