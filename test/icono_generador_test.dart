// Genera TODOS los PNG del launcher y de las notificaciones DESDE CÓDIGO.
//
// Se ejecuta con `flutter test test/icono_generador_test.dart`.
// Escribe directamente sobre android/app/src/main/res:
//   - mipmap-*/ic_launcher.png            (ícono tradicional, fondo dark)
//   - mipmap-*/ic_launcher_foreground.png  (foreground del ícono adaptativo)
//   - drawable-*/ic_notification.png       (silueta blanca para notificaciones)
//
// El test en sí solo verifica que la rasterización del glifo devuelve bytes:
// escribir los archivos es un efecto secundario deseado de la herramienta.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// ── Paleta (idéntica a lib/ui/tema.dart) ──────────────────────────────────
const _cian = Color(0xFF29D3FF);
const _colorCuerpo = Color(0xFF101B2B);
const _colorTapa = Color(0xFF16263C);
const _colorBolsillo = Color(0xFF1B2E47);

/// Densidad -> tamaño (px) de cada recurso.
const _legacy = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
const _foreground = {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432};
const _notificacion = {'mdpi': 24, 'hdpi': 36, 'xhdpi': 48, 'xxhdpi': 72, 'xxxhdpi': 96};

/// Dibuja el glifo de la mochila centrado en el origen, en un espacio de
/// 1024 unidades. [blanco] pinta una silueta monocromática (para el ícono de
/// notificación); en caso contrario usa la paleta de la app con acentos cian.
void _glifo(Canvas canvas, {required bool blanco}) {
  final colorTrazo = blanco ? Colors.white : _cian;
  final colorCuerpo = blanco ? Colors.white : _colorCuerpo;
  final colorTapa = blanco ? Colors.white : _colorTapa;
  final colorBolsillo = blanco ? Colors.white : _colorBolsillo;

  final trazo = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 16
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = colorTrazo;

  final cuerpo = Paint()..color = colorCuerpo;
  final tapa = Paint()..color = colorTapa;
  final bolsillo = Paint()..color = colorBolsillo;
  final rellenoCian = Paint()..color = _cian;

  // Asa superior (un aro: solo contorno para que "agujeree" el fondo).
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTRB(-78, -373, 78, -277),
      const Radius.circular(28),
    ),
    trazo,
  );
  if (blanco) {
    // Agujero del asa en silueta: para que el centro del aro quede hueco hay
    // que "repintar" el hueco... En monocromo lo resolvemos dibujando el aro
    // como un trazo grueso sobre el fondo transparente (así el centro queda
    // transparente por construcción).
  }

  // Cuerpo principal.
  canvas.drawRRect(
    RRect.fromLTRBAndCorners(
      -214, -243, 214, 373,
      topLeft: const Radius.circular(80),
      topRight: const Radius.circular(80),
      bottomLeft: const Radius.circular(86),
      bottomRight: const Radius.circular(86),
    ),
    cuerpo,
  );
  if (!blanco) {
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        -214, -243, 214, 373,
        topLeft: const Radius.circular(80),
        topRight: const Radius.circular(80),
        bottomLeft: const Radius.circular(86),
        bottomRight: const Radius.circular(86),
      ),
      trazo,
    );
  }

  // Tapa (bolsillo superior).
  canvas.drawRRect(
    RRect.fromLTRBAndCorners(
      -190, -203, 190, -85,
      topLeft: const Radius.circular(64),
      topRight: const Radius.circular(64),
      bottomLeft: const Radius.circular(40),
      bottomRight: const Radius.circular(40),
    ),
    tapa,
  );
  if (!blanco) {
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        -190, -203, 190, -85,
        topLeft: const Radius.circular(64),
        topRight: const Radius.circular(64),
        bottomLeft: const Radius.circular(40),
        bottomRight: const Radius.circular(40),
      ),
      trazo,
    );
  }

  // Bolsillo frontal grande.
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTRB(-188, -77, 188, 337),
      const Radius.circular(52),
    ),
    bolsillo,
  );
  if (!blanco) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-188, -77, 188, 337),
        const Radius.circular(52),
      ),
      trazo,
    );
  }

  // Cierres: costura horizontal de la tapa + cierre vertical central.
  final linea = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 8
    ..strokeCap = StrokeCap.round
    ..color = blanco ? Colors.white : _cian;

  canvas.drawLine(const Offset(-158, -65), const Offset(158, -65), linea);
  canvas.drawLine(const Offset(0, -37), const Offset(0, 287), linea);

  // Tirador del cierre (cuadradito central).
  if (blanco) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-18, -17, 18, 29),
        const Radius.circular(9),
      ),
      Paint()..color = Colors.white,
    );
  } else {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-18, -17, 18, 29),
        const Radius.circular(9),
      ),
      rellenoCian,
    );
  }
}

/// Fondo del ícono tradicional: squircle oscuro con un halo cian arriba.
void _fondo(Canvas canvas) {
  final gradiente = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(0, 0),
      const Offset(0, 1024),
      const [Color(0xFF0A1420), Color(0xFF060910)],
    );
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 1024, 1024),
    gradiente,
  );

  final halo = Paint()
    ..shader = ui.Gradient.radial(
      const Offset(512, 150),
      460,
      const [Color(0x2929D3FF), Color(0x0029D3FF)],
      const [0.0, 1.0],
    );
  canvas.drawRect(const Rect.fromLTWH(0, 0, 1024, 1024), halo);
}

/// Compone el glifo centrado en un canvas de [tamano] px.
Future<ui.Image> _icono(
  int tamano, {
  required bool conFondo,
  required bool blanco,
  double escala = 1,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  if (conFondo) _fondo(canvas);

  canvas.translate(tamano / 2, tamano / 2);
  canvas.scale(tamano / 1024 * escala);
  _glifo(canvas, blanco: blanco);

  final picture = recorder.endRecording();
  return picture.toImage(tamano, tamano);
}

Future<void> _guardar(ui.Image imagen, String ruta) async {
  final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
  final archivo = File(ruta);
  await archivo.parent.create(recursive: true);
  await archivo.writeAsBytes(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('genera íconos del launcher y notificación desde código',
      (tester) async {
    await tester.runAsync(() async {
      final res = Directory('android/app/src/main/res');

      for (final entry in _legacy.entries) {
        final img = await _icono(entry.value, conFondo: true, blanco: false);
        await _guardar(img, '${res.path}/mipmap-${entry.key}/ic_launcher.png');
      }
      for (final entry in _foreground.entries) {
        final img =
            await _icono(entry.value, conFondo: false, blanco: false, escala: 0.8);
        await _guardar(
            img, '${res.path}/mipmap-${entry.key}/ic_launcher_foreground.png');
      }
      for (final entry in _notificacion.entries) {
        final img = await _icono(entry.value,
            conFondo: false, blanco: true, escala: 0.72);
        await _guardar(
            img, '${res.path}/drawable-${entry.key}/ic_notification.png');
      }

      // Verificación de píxeles: que no hayan salido imágenes en blanco.
      final launcher = await _icono(192, conFondo: true, blanco: false);
      final notificacion =
          await _icono(192, conFondo: false, blanco: true, escala: 0.72);
      final foreground =
          await _icono(432, conFondo: false, blanco: false, escala: 0.8);

      // Launcher: centro con cuerpo oscuro y algo de cian (cierre) presente.
      final centro = await _pixel(launcher, 116, 120);
      final cian = await _pixel(launcher, 96, 98);
      expect((centro & 0xFF000000) >>> 24, greaterThan(200)); // alfa opaco
      expect((centro & 0x000000FF) + ((centro >> 8) & 0xFF), lessThan(120));
      expect(((cian >> 8) & 0xFF), greaterThan(150)); // canal verde del cian
      expect((cian & 0xFF), greaterThan(200)); // canal azul del cian

      // Launcher + foreground: el borde queda vacío (transparente).
      final esquinaL = await _pixel(launcher, 2, 2);
      expect((esquinaL & 0xFF000000) >>> 24, greaterThan(200));

      // Foreground adaptativo: centro con cuerpo y esquina transparente.
      final fCentro = await _pixel(foreground, 216, 270);
      final fEsquina = await _pixel(foreground, 2, 2);
      expect((fCentro & 0xFF000000) >>> 24, greaterThan(200));
      expect((fEsquina & 0xFF000000) >>> 24, lessThan(10));

      // Notificación: centro blanco y esquina transparente.
      final nCentro = await _pixel(notificacion, 96, 96);
      final nEsquina = await _pixel(notificacion, 3, 3);
      expect((nCentro & 0xFF000000) >>> 24, greaterThan(200));
      expect((nCentro & 0xFFFFFF), greaterThan(0xE00000));
      expect((nEsquina & 0xFF000000) >>> 24, lessThan(10));
    });

    // El test solo asegura que la herramienta terminó y dejó recursos.
    expect(
      File('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png').existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png')
          .existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/drawable-xxxhdpi/ic_notification.png')
          .existsSync(),
      isTrue,
    );
  });
}

/// Devuelve un color ARGB de un píxel (formato rawRgba de [ui.Image]).
Future<int> _pixel(ui.Image imagen, int x, int y) async {
  final datos =
      await imagen.toByteData(format: ui.ImageByteFormat.rawRgba);
  final offset = (y * imagen.width + x) * 4;
  final bytes = datos!.buffer.asUint8List();
  // rawRgba expone los canales en orden R,G,B,A.
  final a = bytes[offset + 3];
  final r = bytes[offset];
  final g = bytes[offset + 1];
  final b = bytes[offset + 2];
  return (a << 24) | (r << 16) | (g << 8) | b;
}