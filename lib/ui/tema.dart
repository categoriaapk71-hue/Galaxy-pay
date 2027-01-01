// Tema central Galaxy Pay (flutter-theming-apps): cores da tela nova,
// Material 3, fonte Sora com fallback do sistema (sem baixar fonte:
// leve pro Moto E13 e funciona offline; se Sora não existir, usa a do aparelho).
import 'package:flutter/material.dart';

abstract final class CoresGalaxy {
  static const fundoEscuro = Color(0xFF050914);
  static const superficie = Color(0xFF0D1730);
  static const superficie2 = Color(0xFF12203F);
  static const ciano = Color(0xFF38E1FF);
  static const dourado = Color(0xFFFFC24B);
  static const texto = Color(0xFFE8F2FF);
  static const suave = Color(0xFFB7CBE8);
  static const erro = Color(0xFFFFB4AB);
  static const lilas = Color(0xFFE4E8FB);
  static const tinta = Color(0xFF141A33);
  static const suaveClaro = Color(0xFF4A5578);
  static const azul = Color(0xFF2F5CFF);
  static const azul2 = Color(0xFF0E7FD8);
  static const hero1 = Color(0xFF05060F);
  static const hero2 = Color(0xFF1B1060);
  static const hero3 = Color(0xFF173A9E);
}

const fonteGalaxy = 'Sora';
const fontesFallback = ['Roboto', 'sans-serif'];

ThemeData temaGalaxyEscuro() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: CoresGalaxy.fundoEscuro,
    colorScheme: const ColorScheme.dark(
      primary: CoresGalaxy.ciano,
      secondary: CoresGalaxy.dourado,
      surface: CoresGalaxy.superficie,
      onSurface: CoresGalaxy.texto,
      error: CoresGalaxy.erro,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: fonteGalaxy,
      fontFamilyFallback: fontesFallback,
      bodyColor: CoresGalaxy.texto,
      displayColor: CoresGalaxy.texto,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CoresGalaxy.superficie,
      labelStyle: const TextStyle(color: CoresGalaxy.suave),
      hintStyle: const TextStyle(color: Color(0xFF8FA8CC)),
      helperStyle: const TextStyle(color: CoresGalaxy.suave),
      errorStyle: const TextStyle(color: CoresGalaxy.erro, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF24365E))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF24365E))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CoresGalaxy.ciano, width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CoresGalaxy.erro)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CoresGalaxy.erro, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: CoresGalaxy.dourado,
        foregroundColor: CoresGalaxy.fundoEscuro,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
            fontFamily: fonteGalaxy,
            fontFamilyFallback: fontesFallback,
            fontSize: 17,
            fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: CoresGalaxy.ciano,
        minimumSize: const Size.fromHeight(56),
        side: const BorderSide(color: CoresGalaxy.ciano),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
            fontFamily: fonteGalaxy,
            fontFamilyFallback: fontesFallback,
            fontSize: 16,
            fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: CoresGalaxy.superficie,
      indicatorColor: CoresGalaxy.superficie2,
      labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 13, color: CoresGalaxy.texto)),
    ),
  );
}
