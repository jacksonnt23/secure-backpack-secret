# Protocolo BLE

> Mantener en sincronía con el firmware. Si cambia algo acá, cambia en los dos
> lados.

## Dispositivo

| Dato | Valor |
|---|---|
| Nombre anunciado | `Secure Backpack` |
| MAC conocida | `A0:A3:B3:0D:B3:5E` |
| Servicio | `12345678-1234-1234-1234-123456789abc` |
| Característica | `12345678-1234-1234-1234-123456789abd` |
| Propiedades | `WRITE` + `NOTIFY` |
| Transporte | BLE (`TRANSPORT_LE`) |

## Comandos (app → mochila)

Se escriben como ASCII, sin salto de línea:

| UI | Comando interno |
|---|---|
| Activar | `ARMAR` |
| Desactivar | `DESARMAR` |

## Eventos (mochila → app)

Se reciben por notificación (`setNotifyValue(true)`):

| Mensaje | Significado |
|---|---|
| `ALARMA` | Movimiento brusco detectado |

Se compara con `.trim()` porque el ESP32 puede mandar `\n`.

## Reglas

- La app **no** envía `ALARMA`: solo la recibe.
- La app **no** cambia el estado local hasta que la escritura termina bien.
- Timeouts actuales: escaneo 8 s, conexión 15 s, escritura 3 s.
- Sin autenticación en el protocolo: cualquiera con acceso BLE y la MAC puede
  armar/desarmar. Ver [pendientes](pendientes.md).
