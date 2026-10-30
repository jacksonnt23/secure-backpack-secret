# Pendientes — qué falta para que sea apta para todo público

Lista priorizada de lo que falta para que una persona sin conocimientos técnicos
pueda instalar, usar y confiar en la app **sin errores**.

Leyenda: **P0** = bloqueante para publicar · **P1** = importante · **P2** = mejora.

---

## P0 — Bloqueantes para el público general

1. **Identidad de la app**
   - Cambiar `applicationId` (`com.example.secure_backpack1`) por uno propio
     (ej. `com.securebackpack.app`). Con `com.example` no se publica.
   - Firmar el release con un **keystore propio** (hoy usa claves debug).
   - Versionado real (`versionCode` / `versionName`) por entrega.

2. **Servicio en primer plano (crítico para una alarma)**
   - Hoy, si Android mata la app o la pantalla queda apagada mucho tiempo, se
     pierde la conexión BLE y **no hay alarma**. Para una mochila de seguridad
     esto es inaceptable.
   - Implementar un `ForegroundService` con notificación persistente que
     mantenga la conexión y la suscripción a `ALARMA`.
   - Definir qué pasa si el usuario cierra la app desde "Recientes".

3. **Reconexión automática y robustez BLE**
   - Hoy, si se corta, hay que tocar **Conectar** otra vez.
   - Reintentos con backoff, estado "Reconectando…", manejo de errores GATT 133,
     limpieza de conexiones colgadas.
   - Manejar Bluetooth apagado/encendido en caliente (hoy solo se loguea).

4. **Dispositivo por usuario (no MAC fija)**
   - La MAC `A0:A3:B3:0D:B3:5E` está hardcodeada: solo funciona con **una**
     mochila.
   - Escanear, listar y **guardar el dispositivo elegido**
     (`shared_preferences`), permitir cambiarlo y soportar varias mochilas.

5. **Permisos y batería guiados**
   - Pantalla de diagnóstico: Bluetooth encendido, permisos concedidos,
     notificaciones permitidas, optimización de batería desactivada.
   - Si el permiso quedó denegado para siempre → botón "Abrir ajustes".
   - Guía específica para Xiaomi/Samsung/Huawei (matan apps en segundo plano).

6. **Errores claros y accionables**
   - Reemplazar "Error Bluetooth" por mensajes concretos: "Bluetooth apagado",
     "Sin permisos", "Mochila no encontrada", "Fuera de alcance", "La mochila
     rechazó la conexión".
   - Nunca dejar al usuario sin feedback (hoy algunos caminos no avisan nada).

7. **Notificaciones de alarma confiables**
   - v9: los botones **abren la app**; no controlan sin abrirla.
   - Definir la experiencia final: o bien servicio en primer plano con acciones
     reales, o bien botones que abren la app pero con texto claro ("Abrir app
     para desactivar").
   - Verificar sonido/vibración con pantalla bloqueada y en modo No molestar.

8. **Historial persistente de incidentes**
   - Hoy el historial vive en memoria (máx. 10 eventos) y se pierde al cerrar.
   - Guardar fecha/hora de alarmas y comandos en disco, con exportación.

9. **Pruebas en celulares reales**
   - Matriz mínima: Android 11, 12, 13, 14 y 15; gama baja y alta; con pantalla
     bloqueada y en segundo plano.

10. **Seguridad del protocolo**
    - No hay autenticación: cualquiera con la MAC puede armar/desarmar.
    - Evaluar PIN/llave compartida en firmware + app antes de venderlo como
      producto de seguridad.

---

## P1 — Importantes

11. **Onboarding y ayuda**
    - Tutorial de 3 pasos (encender mochila → conectar → activar).
    - Pantalla de ayuda con qué significa cada estado y qué hacer si falla.

12. **Idiomas**
    - Textos hardcodeados en español. Internacionalizar (es/en) con `intl`.

13. **Accesibilidad**
    - Escalado de fuente, contraste, lectores de pantalla, tamaños táctiles
      mínimos, etiquetas semánticas.

14. **Feedback de acciones**
    - Vibración/sonido al activar/desactivar, estados de carga, bloqueo de
      botones mientras se envía un comando.

15. **Alarma más útil**
    - Acción "Silenciar" temporal, botón de prueba de alarma, y confirmación de
      que la mochila quedó armada.

16. **Batería de la mochila**
    - Si el firmware la reporta, mostrar nivel y avisar cuando está baja.

17. **Firmware y OTA**
    - Mostrar versión de firmware y permitir actualización (si el hardware lo
      soporta).

18. **Diagnóstico**
    - Crash reporting (Crashlytics/Sentry), logs exportables, pantalla "Acerca
      de" con versión de app y firmware.

19. **Calidad de código**
    - Limpiar avisos (`withOpacity` deprecado, `prefer_const`).
    - Sacar números mágicos (timeouts, 900 px) a constantes.
    - Separar aún más la capa BLE de la de estado para poder testearla.

20. **Tests y CI**
    - Tests unitarios del estado y de los mensajes de error.
    - `integration_test` en dispositivo real.
    - CI (GitHub Actions) que corra `analyze` + `test` en cada push.

---

## P2 — Publicación y extras

21. **Play Store**
    - Política de privacidad, términos, Data Safety, justificación de permisos.
    - Ícono, splash, capturas, feature graphic y descripción.

22. **Licencias de terceros**
    - Revisar la licencia de `flutter_blue_plus` (hoy `License.nonprofit`) para
      uso comercial.

23. **Actualizar dependencias**
    - `flutter_blue_plus` 2.3.14, `permission_handler` 13,
      `flutter_local_notifications` 17 → 22 (requiere migración).

24. **Plataformas**
    - Decidir si se mantienen web/Windows/Linux/macOS o se deja solo Android
      (hoy hay carpetas generadas sin probar).

25. **Tamaño del APK**
    - 44 MB: usar App Bundle y/o `--split-per-abi`.

26. **iOS**
    - La carpeta existe pero el flujo BLE no está probado ni configurado
      (`Info.plist`, permisos). O se soporta en serio o se documenta que no.

---

## Orden sugerido de trabajo

1. Servicio en primer plano + reconexión (P0.2 y P0.3).
2. Dispositivo guardado + permisos/batería guiados (P0.4 y P0.5).
3. Errores claros + historial persistente (P0.6 y P0.8).
4. Firma, applicationId y pruebas reales (P0.1 y P0.9).
5. Onboarding, accesibilidad e idiomas (P1.11–13).
6. Publicación (P2.21).
