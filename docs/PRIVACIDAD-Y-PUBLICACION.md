# Privacidad y publicación

## Antes de publicar en Play Store

- [ ] `applicationId` propio (no `com.example.*`).
- [ ] Firmar con keystore propio y guardarlo fuera del repo
      (`android/key.properties` está ignorado).
- [ ] `flutter build appbundle --release` (`.aab`).
- [ ] Política de privacidad publicada (URL).
- [ ] Términos y condiciones.
- [ ] Formulario **Data Safety** en Play Console.
- [ ] Justificar permisos: `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`,
      `POST_NOTIFICATIONS`; ubicación solo para Android ≤ 11.
- [ ] Capturas de pantalla, ícono 512×512, feature graphic 1024×500.
- [ ] Descripción corta y larga.
- [ ] Clasificación de contenido.

## Privacidad

La app:

- **No** recopila datos personales.
- **No** envía información a servidores.
- **No** usa analytics ni publicidad.
- Solo usa Bluetooth para hablar con la mochila.

Si más adelante se agrega crash reporting (Crashlytics/Sentry), hay que
declararlo en Data Safety y en la política de privacidad.

## Licencias

- `flutter_blue_plus` se usa hoy con `License.nonprofit`. **Revisar** si el uso
  comercial (venta de la mochila/app) requiere otra licencia.
- `flutter_local_notifications`, `permission_handler`: licencias permisivas
  (BSD/MIT), incluir avisos si corresponde.
