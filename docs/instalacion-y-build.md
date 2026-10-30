# Instalación y build

## Requisitos

- Flutter 3.x estable (proyecto con Dart `>=3.4.0 <4.0.0`).
- Android SDK + un dispositivo Android con BLE (el emulador no sirve).
- Para release: keystore propio (hoy firma con claves debug, ver pendientes).

## Comandos

```bash
flutter pub get          # dependencias
flutter analyze          # debe quedar sin errores (solo "info")
flutter test             # tests
flutter run -d <device>  # correr en el celular
```

Build de release:

```bash
flutter build apk --release
# salida: build/app/outputs/flutter-apk/app-release.apk
```

Para Play Store conviene un App Bundle:

```bash
flutter build appbundle --release
# salida: build/app/outputs/bundle/release/app-release.aab
```

## Permisos Android

Declarados en `android/app/src/main/AndroidManifest.xml`:

- `BLUETOOTH_SCAN` (con `neverForLocation`)
- `BLUETOOTH_CONNECT`
- `POST_NOTIFICATIONS` (Android 13+)
- `BLUETOOTH` / `BLUETOOTH_ADMIN` / `ACCESS_FINE_LOCATION` con
  `maxSdkVersion=30` (Android ≤ 11)

Se piden en runtime al tocar **Conectar**. Si el usuario deniega, la app muestra
un evento en el historial y no continúa.

## Notas

- `flutter_local_notifications` requiere **core library desugaring**
  (ya configurado en `android/app/build.gradle.kts`).
- No hay conexión automática: siempre se arranca desde el botón **Conectar**.
- El ícono de notificación es `android/app/src/main/res/drawable-*/ic_notification.png`.
