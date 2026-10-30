# Secure Backpack

App Android (Flutter) para controlar por Bluetooth LE la mochila de seguridad
**Secure Backpack** (FANIOT / ESP32): conectar, activar/desactivar la protección
y recibir la alarma por movimiento brusco.

> **Estado:** rama estable = **v9 restaurada**. Las versiones v10/v11
> (notificaciones nativas con botones que controlaban sin abrir la app) se
> descartaron porque los botones no respondían. Ver [docs/HISTORIAL.md](docs/HISTORIAL.md).

---

## Bloques del repositorio

| Bloque | Carpeta | Qué contiene |
|---|---|---|
| **App** | `lib/` | Código Dart: lógica BLE, estado, UI móvil/escritorio. |
| **Android** | `android/` | Proyecto nativo Android (manifest, gradle, recursos). |
| **Otras plataformas** | `ios/`, `web/`, `windows/`, `linux/`, `macos/` | Soporte Flutter generado (solo Android está probado). |
| **Pruebas** | `test/` | Tests de widget y del generador de íconos. |
| **Documentación** | `docs/` | Arquitectura, protocolo BLE, build, roadmap y publicación. |
| **Firmware** | `firmware/` | Punto de entrada para el sketch del ESP32 (ver su README). |
| **CI** | `.github/workflows/` | Análisis y tests automáticos en cada push. |

### Estructura de `lib/`

```
lib/
├─ main.dart                    arranque de la app
├─ modelo/
│  └─ evento_log.dart           evento del historial
├─ servicios/
│  ├─ servicio_backpack.dart    TODA la lógica BLE y el estado
│  └─ notificador.dart          notificaciones de alarma (v9)
└─ ui/
   ├─ tema.dart                 paleta y breakpoints
   ├─ pantalla_backpack.dart    elige layout y calcula datos
   ├─ vista_movil.dart          layout celular
   ├─ vista_escritorio.dart     layout PC
   └─ widgets/                  anillo, tarjetas, chips, botones, historial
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

Más detalle en [docs/INSTALACION-Y-BUILD.md](docs/INSTALACION-Y-BUILD.md).

---

## Documentación

- [Arquitectura](docs/ARQUITECTURA.md) — cómo está organizado el código.
- [Protocolo BLE](docs/PROTOCOLO-BLE.md) — UUIDs, comandos y estados.
- [Instalación y build](docs/INSTALACION-Y-BUILD.md) — requisitos y comandos.
- [Roadmap](docs/ROADMAP.md) — **qué falta para que sea apta para todo público**.
- [Privacidad y publicación](docs/PRIVACIDAD-Y-PUBLICACION.md) — Play Store.
- [Historial de versiones](docs/HISTORIAL.md) — v8, v9, v10, v11 y la vuelta a v9.
- [Cómo colaborar](CONTRIBUTING.md) — para amigos con acceso al repo.

---

## Reglas del proyecto

- Solo se compila desde la raíz de este repo.
- El protocolo BLE (`ARMAR` / `DESARMAR` / `ALARMA`) **no se cambia** sin
  actualizar también el firmware.
- No subir keystores, `key.properties`, tokens ni `local.properties`.
