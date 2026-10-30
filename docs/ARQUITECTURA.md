# Arquitectura

## Capas

```
UI (lib/ui)  ──escucha──▶  ServicioBackpack (ChangeNotifier)  ──▶  flutter_blue_plus
     │                              │
     └──acciones────────────────────┘
                                    └──▶  Notificador (solo Android)
```

- **`ServicioBackpack`** es un singleton (`ServicioBackpack.instancia`) que
  concentra estado + BLE. La UI nunca habla con el plugin directamente.
- **`PantallaBackpack`** escucha al servicio con `AnimatedBuilder`, arma un
  objeto `DatosPantalla` y elige layout según el ancho (900 px).
- **`VistaMovil` / `VistaEscritorio`** solo dibujan: no tienen lógica BLE.
- **`Notificador`** muestra la notificación de alarma. Queda inerte en web,
  escritorio, debug y tests.

## Estados

```
desconectado ──conectar()──▶ conectado ──activar()──▶ activado
      ▲                         │  ▲                    │
      │                         │  └──desactivar()◀─────┘
      └────desconectar()────────┴───────────────────────┘
```

- `conectado`: enlace BLE listo, sistema sin armar.
- `activado`: la mochila está protegida (se envió `ARMAR`).
- `desactivado`: se envió `DESARMAR`.
- La alarma (`ALARMA`) no cambia el estado: enciende `alarmaActiva` y pinta la
  UI en rojo hasta que el usuario actúa.

## Flujo de conexión

1. El usuario toca **Conectar** (no hay auto-conexión).
2. Se piden permisos BLE (`BLUETOOTH_SCAN` + `BLUETOOTH_CONNECT`; ubicación solo
   best-effort para Android ≤ 11).
3. Escaneo de 8 s filtrando por nombre `Secure Backpack` o MAC conocida.
4. Si no aparece, en Android se intenta conexión directa por MAC (el teléfono ya
   lo conoce, estilo reloj inteligente).
5. Se descubren servicios, se guarda la característica de control y se activa
   `setNotifyValue(true)` para recibir `ALARMA`.
6. Si se pierde la conexión, el servicio vuelve a `desconectado` (hoy **no**
   reconecta solo).

## Notificaciones (v9)

- Solo se disparan con la app **fuera del primer plano**.
- Botones **Activar / Desactivar** con `showsUserInterface: true`: abren la app
  para que el usuario controle desde la pantalla.
- No se escribe BLE desde la notificación.

## Decisiones tomadas

- **Sin `createBond()`**: evita el diálogo de contactos y el dispositivo no queda
  en los ajustes Bluetooth del teléfono. La app usa GATT directo.
- **Sin auto-conexión**: el usuario decide cuándo conectar.
- **Web/Windows**: el código soporta web (Web Bluetooth) y escritorio, pero el
  objetivo real es Android.
