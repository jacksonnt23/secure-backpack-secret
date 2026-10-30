# Secure Backpack

App Android (Flutter) para controlar por Bluetooth LE la mochila de seguridad
**Secure Backpack** (FANIOT / ESP32): conectar, activar/desactivar la protección
y recibir la alarma por movimiento brusco.

> **Estado:** rama estable = **v9 restaurada**. Las versiones v10/v11
> (notificaciones nativas con botones que controlaban sin abrir la app) se
> descartaron porque los botones no respondían. Ver
> [docs/historial-de-versiones.md](docs/historial-de-versiones.md).

---

## Bloques del repositorio

| Bloque | Carpeta | Qué contiene |
|---|---|---|
| **App** | `lib/` | Código Dart: lógica BLE, estado, UI móvil/escritorio. |
| **Android** | `android/` | Proyecto nativo Android (manifest, gradle, recursos). |
| **Otras plataformas** | `ios/`, `web/`, `windows/`, `linux/`, `macos/` | Soporte Flutter generado (solo Android está probado). |
| **Pruebas** | `test/` | Arranque de la app y generador de íconos. |
| **Documentación** | `docs/` | Arquitectura, protocolo BLE, build, pendientes y publicación. |
| **Firmware** | `firmware/` | Punto de entrada para el sketch del ESP32 (ver su README). |
| **CI** | `.github/workflows/` | Análisis y tests automáticos en cada push. |

### Estructura de `lib/`

```
lib/
├─ main.dart                       arranque de la app
├─ modelos/
│  └─ evento_historial.dart        un evento del historial
├─ servicios/
│  ├─ servicio_mochila.dart        conexión BLE, estado e historial
│  └─ notificador.dart             notificación de alarma (Android)
└─ ui/
   ├─ tema.dart                    colores y breakpoints
   ├─ pantalla_principal.dart      arma los datos y elige el layout
   ├─ vista_movil.dart             layout de celular
   ├─ vista_escritorio.dart        layout de PC
   └─ componentes/
      ├─ anillo_estado.dart        anillo de estado
      ├─ boton_accion.dart         botón grande
      ├─ chip_metrica.dart         dato corto con ícono
      ├─ marca_app.dart            logo y nombre
      ├─ panel_historial.dart      lista de eventos
      ├─ pildora_conexion.dart     indicador de conexión
      ├─ tarjeta.dart              caja base y título de sección
      └─ tarjeta_actividad.dart    última actividad y alarmas
```

---

## Arranque rápido

```bash
flutter pub get
flutter run -d <tu-dispositivo>
```

Build de release:

```bash
flutter build apk --release
```

Más detalle en [docs/instalacion-y-build.md](docs/instalacion-y-build.md).

---

## Documentación

- [Arquitectura](docs/arquitectura.md) — cómo está organizado el código.
- [Protocolo BLE](docs/protocolo-ble.md) — UUIDs, comandos y estados.
- [Instalación y build](docs/instalacion-y-build.md) — requisitos y comandos.
- [Pendientes](docs/pendientes.md) — **qué falta para que sea apta para todo público**.
- [Privacidad y publicación](docs/privacidad-y-publicacion.md) — Play Store.
- [Historial de versiones](docs/historial-de-versiones.md) — v8, v9, v10, v11 y la vuelta a v9.
- [Cómo colaborar](CONTRIBUTING.md) — para amigos con acceso al repo.

---

## Reglas del proyecto

- Solo se compila desde la raíz de este repo.
- El protocolo BLE (`ARMAR` / `DESARMAR` / `ALARMA`) **no se cambia** sin
  actualizar también el firmware.
- No subir keystores, `key.properties`, tokens ni `local.properties`.
