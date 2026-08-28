import 'package:flutter/material.dart';

/// Identidad visual de la app, basada en la referencia "Profico Academy":
/// fondo casi negro, un solo degradado suave arriba (no colores repartidos
/// por toda la pantalla) y tarjetas traslucidas con bordes casi invisibles.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF14141A);

  // Colores del "wash" superior, confinados a la parte de arriba de cada
  // pantalla. Nada de rosa: la referencia es purpura/teal/durazno.
  static const Color washPeach = Color(0xFFE8C9A8);
  static const Color washPurple = Color(0xFF6B3FA0);
  static const Color washTeal = Color(0xFF2F8F8A);

  static const Color textPrimary = Color(0xFFF2F2F5);
  static const Color textSecondary = Color(0xFF9A9AA5);

  static const Color glassFill = Color(0x0FFFFFFF);
  static const Color glassBorder = Color(0x1AFFFFFF);
}

Color colorForEstado(String estado) {
  switch (estado) {
    case 'pendiente':
      return const Color(0xFFF5A623);
    case 'en_camino':
      return const Color(0xFF4DA3FF);
    case 'entregado':
      return const Color(0xFF34D399);
    case 'cancelado':
      return const Color(0xFFF87171);
    default:
      return AppColors.textSecondary;
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.washPurple,
      secondary: AppColors.washTeal,
      surface: AppColors.surface,
      error: colorForEstado('cancelado'),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.textPrimary,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.background,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.washPurple,
      foregroundColor: AppColors.textPrimary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.glassFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.glassBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.washTeal, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
    ),
  );
}
