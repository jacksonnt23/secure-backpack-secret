import 'package:flutter/foundation.dart'
    show kIsWeb, kDebugMode, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// Aviso de alarma en el teléfono. Solo anda en un Android real: en web,
/// escritorio, debug y tests queda inerte para no romper el arranque.
///
/// Los botones de la notificación abren la app. El comando BLE se manda
/// desde la pantalla, nunca desde acá.
class Notificador {
  Notificador._();

  static final Notificador instancia = Notificador._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Un solo id: la alarma nueva reemplaza a la anterior en vez de sumarse.
  static const int _idAlarma = 0;

  /// True solo en un Android de verdad.
  bool get _esAndroidReal =>
      !kIsWeb &&
      !kDebugMode &&
      defaultTargetPlatform == TargetPlatform.android &&
      !const bool.fromEnvironment('FLUTTER_TEST');

  /// Prepara el plugin. Se llama una vez al arrancar.
  Future<void> inicializar() async {
    if (!_esAndroidReal) return;
    const ajustes = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
    );
    try {
      await _plugin.initialize(
        ajustes,
        onDidReceiveNotificationResponse: _alTocarNotificacion,
      );
    } catch (_) {
      // Si el plugin no está disponible (tests, por ejemplo), no rompemos
      // el arranque por eso.
    }
  }

  /// No hace falta nada: tocar el botón ya abre la app.
  void _alTocarNotificacion(NotificationResponse respuesta) {}

  /// Pide permiso de notificaciones en Android 13 o superior.
  Future<void> pedirPermisoAndroid() async {
    if (!_esAndroidReal) return;
    try {
      await Permission.notification.request();
    } catch (_) {}
  }

  /// Saca la notificación de la barra. Se llama al volver a la app.
  Future<void> cancelarAlarma() async {
    if (!_esAndroidReal) return;
    try {
      await _plugin.cancel(_idAlarma);
    } catch (_) {}
  }

  /// Muestra la alarma con sonido y vibración. Solo se llama con la app en
  /// segundo plano; si está abierta, la alarma se ve en la pantalla.
  Future<void> notificarAlarma({String? nombre}) async {
    if (!_esAndroidReal) return;

    final texto = (nombre == null || nombre.trim().isEmpty)
        ? 'Se detectó movimiento brusco en Secure Backpack'
        : 'Se detectó movimiento brusco en $nombre';

    const detalles = NotificationDetails(
      android: AndroidNotificationDetails(
        'canal_alarmas',
        'Alarmas Secure Backpack',
        channelDescription: 'Aviso de movimiento brusco detectado',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        actions: <AndroidNotificationAction>[
          // showsUserInterface abre la app al tocar el botón.
          AndroidNotificationAction(
            'activar',
            'Activar',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            'desactivar',
            'Desactivar',
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      ),
    );

    try {
      await _plugin.show(_idAlarma, '¡ALARMA!', texto, detalles);
    } catch (_) {}
  }
}
