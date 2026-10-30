/// Evento del historial. Es la misma clase que estaba en main.dart,
/// solo movida a su propio archivo y con un par de helpers para la UI.
class EventoLog {
  final String mensaje;
  final DateTime hora;

  EventoLog(this.mensaje, this.hora);

  bool get esAlarma => mensaje.toLowerCase().contains('alarma');

  bool get esError =>
      mensaje.contains('Error') ||
      mensaje.contains('No se encontró') ||
      mensaje.contains('denegados') ||
      mensaje.contains('perdió');

  String get horaFormateada {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    final s = hora.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
