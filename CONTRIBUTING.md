# Cómo colaborar

Repo privado, compartido con amigos de confianza para editar el proyecto.

## Primer uso

```bash
git clone https://github.com/jacksonnt23/secure-backpack-secret.git
cd secure-backpack-secret
flutter pub get
flutter run -d <tu-celular>
```

## Flujo de trabajo

1. Actualizar `main`:
   ```bash
   git checkout main
   git pull
   ```
2. Crear una rama por cambio:
   ```bash
   git checkout -b feature/mi-cambio
   ```
3. Hacer cambios y verificar:
   ```bash
   flutter analyze
   flutter test
   ```
4. Commit y push:
   ```bash
   git add -A
   git commit -m "Descripción corta del cambio"
   git push -u origin feature/mi-cambio
   ```
5. Abrir un **Pull Request** en GitHub y pedir revisión.

## Reglas

- **No** subir keystores, `key.properties`, `local.properties`, tokens ni
  contraseñas.
- **No** cambiar el protocolo BLE (`ARMAR` / `DESARMAR` / `ALARMA`) sin coordinar
  con el firmware.
- Mantener `flutter analyze` sin errores y `flutter test` en verde.
- Un PR = un tema. Evitar mezclar refactors con features.

## Acceso

El dueño del repo agrega colaboradores desde
**Settings → Collaborators → Add people**. Los colaboradores pueden hacer push
directo o trabajar con Pull Requests (recomendado).
