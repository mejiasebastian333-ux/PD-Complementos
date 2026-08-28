import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Fondo compartido por las 3 pantallas: negro plano + un unico degradado
/// suave confinado a la parte superior (como en la referencia), en vez de
/// colores repartidos por toda la vista.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Container(
      color: AppColors.background,
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: 320,
            child: ClipRect(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                child: Stack(
                  children: [
                    Positioned(
                      top: -60,
                      left: -40,
                      child: _blob(AppColors.washPeach, 220, 0.22),
                    ),
                    Positioned(
                      top: -30,
                      left: width * 0.28,
                      child: _blob(AppColors.washPurple, 260, 0.5),
                    ),
                    Positioned(
                      top: -50,
                      right: -50,
                      child: _blob(AppColors.washTeal, 240, 0.42),
                    ),
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _blob(Color color, double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}
