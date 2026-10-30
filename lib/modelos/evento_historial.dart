/// Un evento del historial: qué pasó y a qué hora.
class EventoHistorial {
  final String mensaje;
  final DateTime hora;

  EventoHistorial(this.mensaje, this.hora);

  /// Las alarmas se pintan en rojo y con más peso en la lista.
  bool get esAlarma => mensaje.toLowerCase().contains('alarma');

  /// Los errores y avisos se pintan en ámbar.
  bool get esError =>
      mensaje.contains('Error') ||
      mensaje.contains('No se encontró') ||
      mensaje.contains('denegados') ||
      mensaje.contains('perdió');

  /// Hora en formato HH:MM:SS para la columna izquierda de la fila.
  String get horaFormateada {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    final s = hora.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
