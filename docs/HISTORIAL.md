# Historial de versiones

## v9 restaurada — actual (rama estable)

Se volvió al enfoque de notificaciones de **v9** porque era la última versión que
funcionaba bien:

- `flutter_local_notifications` 17.2.4.
- Notificación de alarma con botones **Activar / Desactivar** que abren la app
  (`showsUserInterface: true`).
- Sin notificación de control persistente.
- Se eliminó todo el código nativo de v10/v11 (`ComandosPlugin.kt`,
  `ComandoReceiver.kt`, `EscritorBle.kt`, `<receiver>` del manifest y
  `androidx.core-ktx`).
- Se mantienen las mejoras de conexión de v8/v9: filtro robusto por nombre/MAC,
  fallback de conexión directa por MAC, `isConnected`, sin `createBond`.

## v11 — descartada

Intento de arreglar los botones de v10. Se agregó confirmación real de escritura
y fallback GATT nativo, pero los botones seguían sin responder en el celular.

## v10 — descartada

Notificaciones 100% nativas (Kotlin) con un `BroadcastReceiver` propio para
escribir `ARMAR`/`DESARMAR` sin abrir la app, más una notificación de control
persistente. Los botones aparecían pero no hacían nada.

## v9 — base de la restauración

- Botones de notificación con `showsUserInterface: true` (abren la app).
- Se quitó `createBond()`: ya no aparece el pedido de acceso a contactos ni el
  dispositivo en los ajustes Bluetooth del teléfono.
- Comunicación GATT directa.

## v8 — conexión robusta

- Filtro `_esNuestroDispositivo()` tolerante (MAC/nombre, mayúsculas/minúsculas,
  nombre vacío si coincide la MAC).
- Fallback de conexión directa por MAC en Android.
- `isConnected` para saltar `connect()` si el teléfono ya tiene el enlace.
- Permisos sin bloqueo por ubicación.

## v7 y anteriores

- Base de la app: escaneo, conexión, activar/desactivar, alarma y UI móvil /
  escritorio.
