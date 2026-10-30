# Firmware

Este bloque está reservado para el código del **ESP32 / FANIOT** de la mochila.

Todavía no está incluido en el repo. Cuando se agregue, la idea es:

```
firmware/
├─ README.md          este archivo
├─ src/               sketch / código del ESP32
├─ platformio.ini     o el proyecto Arduino correspondiente
└─ docs/              notas de hardware y pines
```

## Contrato con la app

El firmware debe exponer:

- Nombre BLE: `Secure Backpack`
- Servicio: `12345678-1234-1234-1234-123456789abc`
- Característica `WRITE + NOTIFY`: `12345678-1234-1234-1234-123456789abd`
- Recibe `ARMAR` / `DESARMAR` (ASCII)
- Envía `ALARMA` cuando detecta movimiento brusco

Ver [../docs/PROTOCOLO-BLE.md](../docs/PROTOCOLO-BLE.md).
