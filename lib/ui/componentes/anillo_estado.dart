import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tema.dart';

/// Anillo grande con el estado. Es lo primero que mira el usuario.
class AnilloEstado extends StatefulWidget {
  final double progreso; // 0..1
  final Color color;
  final String encabezado;
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final bool girando; // mientras busca dispositivos
  final bool latiendo; // cuando el sistema está activado
  final double tamano;

  const AnilloEstado({
    super.key,
    required this.progreso,
    required this.color,
    required this.encabezado,
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    this.girando = false,
    this.latiendo = false,
    this.tamano = 280,
  });

  @override
  State<AnilloEstado> createState() => _AnilloEstadoState();
}

/// Mueve el anillo cuando está buscando o cuando hay una alarma.
class _AnilloEstadoState extends State<AnilloEstado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _actualizarAnimacion();
  }

  @override
  void didUpdateWidget(covariant AnilloEstado oldWidget) {
    super.didUpdateWidget(oldWidget);
    _actualizarAnimacion();
  }

  /// Arranca o frena la animación según lo que pida el estado.
  void _actualizarAnimacion() {
    final debeAnimar = widget.girando || widget.latiendo;
    if (debeAnimar && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!debeAnimar && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grosor = widget.tamano * 0.062;

    return SizedBox(
      width: widget.tamano,
      height: widget.tamano,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final fase = _ctrl.value;
              final brillo = widget.latiendo
                  ? 0.6 + 0.4 * math.sin(fase * 2 * math.pi)
                  : 1.0;

              return Transform.rotate(
                angle: widget.girando ? fase * 2 * math.pi : 0,
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  tween: Tween(
                    begin: 0,
                    end: widget.girando ? 0.22 : widget.progreso,
                  ),
                  builder: (context, valor, __) => CustomPaint(
                    size: Size.square(widget.tamano),
                    painter: _PintorAnillo(
                      progreso: valor,
                      color: widget.color,
                      grosor: grosor,
                      brillo: brillo,
                    ),
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: EdgeInsets.all(widget.tamano * 0.18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.encabezado,
                  style: TextStyle(
                    fontSize: widget.tamano * 0.062,
                    fontWeight: FontWeight.w600,
                    color: widget.color,
                  ),
                ),
                SizedBox(height: widget.tamano * 0.03),
                FittedBox(
                  child: Text(
                    widget.titulo,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: widget.tamano * 0.155,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: Paleta.texto,
                    ),
                  ),
                ),
                SizedBox(height: widget.tamano * 0.035),
                Text(
                  widget.subtitulo,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: widget.tamano * 0.052,
                    color: Paleta.textoTenue,
                  ),
                ),
                SizedBox(height: widget.tamano * 0.045),
                Icon(
                  widget.icono,
                  size: widget.tamano * 0.095,
                  color: widget.color.withValues(alpha: 0.9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dibuja la pista gris, el arco de progreso y el punto de la punta.
class _PintorAnillo extends CustomPainter {
  final double progreso;
  final Color color;
  final double grosor;
  final double brillo;

  _PintorAnillo({
    required this.progreso,
    required this.color,
    required this.grosor,
    required this.brillo,
  });

  /// Dibuja el anillo completo.
  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final radio = (math.min(size.width, size.height) - grosor) / 2;
    final rect = Rect.fromCircle(center: centro, radius: radio);

    final pista = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..color = Paleta.superficieAlta;
    canvas.drawCircle(centro, radio, pista);

    if (progreso <= 0.001) return;

    final barrido = 2 * math.pi * progreso.clamp(0.0, 1.0);
    const inicio = -math.pi / 2;

    final resplandor = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.45 * brillo)
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, grosor * 0.9);
    canvas.drawArc(rect, inicio, barrido, false, resplandor);

    final arco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        transform: const GradientRotation(-math.pi / 2),
        colors: [
          color.withValues(alpha: 0.55),
          color,
          Color.lerp(color, Colors.white, 0.35)!,
        ],
        stops: const [0, 0.6, 1],
      ).createShader(rect);
    canvas.drawArc(rect, inicio, barrido, false, arco);

    // Punto luminoso en la punta del arco.
    final angulo = inicio + barrido;
    final punta = Offset(
      centro.dx + radio * math.cos(angulo),
      centro.dy + radio * math.sin(angulo),
    );
    canvas.drawCircle(
      punta,
      grosor * 0.28,
      Paint()..color = Colors.white.withValues(alpha: 0.9 * brillo),
    );
  }

  /// Solo repinta si cambió algo que se ve.
  @override
  bool shouldRepaint(covariant _PintorAnillo old) =>
      old.progreso != progreso ||
      old.color != color ||
      old.brillo != brillo ||
      old.grosor != grosor;
}
