import 'package:flutter/foundation.dart'
    show kIsWeb, kDebugMode, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// ---------------------------------------------------------------------------
/// NOTIFICACIONES EN EL TELÉFONO (Android real) — versión v9.
///
/// La notificación de ALARMA avisa del movimiento brusco cuando la app está
/// fuera del primer plano. Sus botones usan `showsUserInterface: true`, así que
/// al tocarlos se abre la app para que el usuario controle la mochila desde la
/// pantalla (Activar / Desactivar). NO se escribe BLE desde la notificación.
///
/// MISMO CONTRATO DE PLATAFORMA QUE EL RESTO DEL PROYECTO: solo Android real.
/// En web / escritorio / debug / tests esta clase queda INERTE por guards,
/// así `flutter analyze` y `flutter test` se mantienen en verde.
/// ---------------------------------------------------------------------------
class Notificador {
  Notificador._();

  static final Notificador instancia = Notificador._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// ID fijo: una sola notificación de alarma (se reemplaza, no se acumula).
  static const int _idAlarma = 0;

  bool get _esAndroidReal =>
      !kIsWeb &&
      !kDebugMode &&
      defaultTargetPlatform == TargetPlatform.android &&
      !const bool.fromEnvironment('FLUTTER_TEST');

  /// Inicializa el plugin de notificaciones. Se llama una vez en main().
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
      // Sin implementación (tests, etc.): no romper el arranque.
    }
  }

  /// Los botones de la notificación abren la app (showsUserInterface), así que
  /// acá no hay nada que hacer: la pantalla ya muestra los controles.
  void _alTocarNotificacion(NotificationResponse respuesta) {}

  /// Pide POST_NOTIFICATIONS (Android 13+).
  Future<void> pedirPermisoAndroid() async {
    if (!_esAndroidReal) return;
    try {
      await Permission.notification.request();
    } catch (_) {}
  }

  /// Quita la notificación de ALARMA. Se llama al volver al primer plano.
  Future<void> cancelarAlarma() async {
    if (!_esAndroidReal) return;
    try {
      await _plugin.cancel(_idAlarma);
    } catch (_) {}
  }

  /// Muestra la notificación de ALARMA con sonido + vibración. Solo se llama
  /// desde el servicio cuando la app NO está en primer plano.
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
          // showsUserInterface: true → al tocar, se abre la app.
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
