import 'package:flutter/material.dart';

import '../tema.dart';

/// Botón grande de la pantalla. El primario va relleno con degradado; los
/// demás van con borde y fondo apenas más claro.
class BotonAccion extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color color;
  final VoidCallback? onPressed;
  final bool primario;
  final bool cargando;
  final double alto;

  const BotonAccion({
    super.key,
    required this.icono,
    required this.texto,
    required this.color,
    required this.onPressed,
    this.primario = false,
    this.cargando = false,
    this.alto = 58,
  });

  @override
  Widget build(BuildContext context) {
    final habilitado = onPressed != null && !cargando;
    final activo = habilitado ? color : Paleta.apagado;

    return SizedBox(
      height: alto,
      width: double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: primario && habilitado
              ? LinearGradient(
                  colors: [activo, Color.lerp(activo, Paleta.cianProfundo, 0.6)!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: primario && habilitado ? null : Paleta.superficieAlta,
          border: Border.all(
            color: primario && habilitado
                ? Colors.transparent
                : activo.withValues(alpha: 0.55),
            width: 1.2,
          ),
          boxShadow: habilitado
              ? [
                  BoxShadow(
                    color: activo.withValues(alpha: primario ? 0.4 : 0.18),
                    blurRadius: 24,
                    spreadRadius: -6,
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mientras se envía el comando, el icono se cambia por una
                  // ruedita para que se note que está trabajando.
                  if (cargando)
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation(
                          primario ? Colors.black : activo,
                        ),
                      ),
                    )
                  else
                    Icon(
                      icono,
                      size: 21,
                      color: primario && habilitado
                          ? const Color(0xFF00131C)
                          : activo,
                    ),
                  const SizedBox(width: 11),
                  Text(
                    texto,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: primario && habilitado
                          ? const Color(0xFF00131C)
                          : activo,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
