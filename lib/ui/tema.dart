// Tema/marca Galaxy Pay: Sora nos títulos e números, corpo na fonte
// do aparelho (leve pro Moto E13, offline). Português simples, sem
// promessa de ganho e sem dizer que é banco licenciado. Assinaturas:
// órbita, TON 618, Galaxy Coin e o slogan "Teu dinheiro, tua órbita.".
import 'package:flutter/material.dart';

abstract final class CoresGalaxy {
  static const fundoEscuro = Color(0xFF04081A);
  static const superficie = Color(0xFF0B1533);
  static const superficie2 = Color(0xFF101D45);
  static const ciano = Color(0xFF22D3EE);
  static const dourado = Color(0xFFF5C451);
  static const texto = Color(0xFFEEF7FF);
  static const suave = Color(0xFFA7BCD6);
  static const erro = Color(0xFFFB7185);
  static const lilas = Color(0xFFE4E8FB);
  static const tinta = Color(0xFF141A33);
  static const suaveClaro = Color(0xFF4A5578);
  static const azul = Color(0xFF2F5CFF);
  static const azul2 = Color(0xFF0E9BC4);
  static const accent = Color(0xFF4F7CFF);
  static const verde = Color(0xFF34D399);
  static const verdeEscuro = Color(0xFF059669);
  static const ambar = Color(0xFFD97706);
  static const muted2 = Color(0xFF7E86B8);
  static const borda = Color(0x38608CFF);
  static const hero1 = Color(0xFF05060F);
  static const hero2 = Color(0xFF1B1060);
  static const hero3 = Color(0xFF173A9E);
}

const fonteGalaxy = 'Roboto'; // corpo: fonte do aparelho
const fonteTitulo = 'Sora'; // títulos e números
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
    textTheme: base.textTheme
        .apply(
          fontFamily: fonteGalaxy,
          fontFamilyFallback: fontesFallback,
          bodyColor: CoresGalaxy.texto,
          displayColor: CoresGalaxy.texto,
        )
        .copyWith(
          displayLarge: base.textTheme.displayLarge
              ?.copyWith(fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
          headlineLarge: base.textTheme.headlineLarge
              ?.copyWith(fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
          headlineMedium: base.textTheme.headlineMedium
              ?.copyWith(fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
          titleLarge: base.textTheme.titleLarge
              ?.copyWith(fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
        ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CoresGalaxy.superficie,
      labelStyle: const TextStyle(color: CoresGalaxy.suave),
      hintStyle: const TextStyle(color: Color(0xFF646CA3)),
      helperStyle: const TextStyle(color: CoresGalaxy.suave),
      errorStyle: const TextStyle(color: CoresGalaxy.erro, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: CoresGalaxy.borda)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: CoresGalaxy.borda)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: CoresGalaxy.ciano, width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: CoresGalaxy.erro)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: CoresGalaxy.erro, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: CoresGalaxy.dourado,
        foregroundColor: const Color(0xFF241A02),
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
            fontFamily: fonteGalaxy,
            fontFamilyFallback: fontesFallback,
            fontSize: 16,
            fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: CoresGalaxy.superficie,
      indicatorColor: const Color(0x664F7CFF),
      labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 13, color: CoresGalaxy.texto)),
    ),
  );
}
