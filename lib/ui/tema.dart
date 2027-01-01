// Tema/marca Galaxy Pay: Sora nos títulos e números, corpo na fonte
// do aparelho (leve pro Moto E13, offline). Português simples, sem
// promessa de ganho e sem dizer que é banco licenciado. Assinaturas:
// órbita, TON 618, Galaxy Coin e o slogan "Teu dinheiro, tua órbita.".
import 'package:flutter/material.dart';

import '../core/design_tokens.dart' show RaioGalaxy;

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

// Tema Galaxy (tokens/formas) e transições leves.

// ui/theme Galaxy Pay: cores, tipografia e formas arredondadas
// num lugar só. Identidade própria: espaço profundo, ciano e
// dourado — nunca roxo nem marca de outro banco.



abstract final class GalaxyTheme {
  static const cianoPrincipal = CoresGalaxy.ciano;
  static const douradoPrincipal = CoresGalaxy.dourado;
  static const fundoEspacial = CoresGalaxy.fundoEscuro;
  static const superficie = CoresGalaxy.superficie;
  static const superficieAtalho = CoresGalaxy.superficie2;
  static const texto = CoresGalaxy.texto;
  static const textoSuave = CoresGalaxy.suave;
  static const borda = CoresGalaxy.borda;

  static const gradienteCabecalho = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A2A5E), Color(0xFF071228), fundoEspacial],
  );

  static RoundedRectangleBorder formaCard([double raio = RaioGalaxy.card]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(raio));

  static BoxDecoration decoracaoCard(
          {Color? cor, double raio = RaioGalaxy.card}) =>
      BoxDecoration(
        color: cor ?? superficie,
        borderRadius: BorderRadius.circular(raio),
        border: Border.all(color: borda),
      );
}

// UI: transições leves (flutter-animating-apps).
// Só fade + slide curto (transform/opacity), sem blur/partícula/loop: Moto E13 Go.
// Respeita "remover animações" do sistema (MediaQuery.disableAnimations).

const duracaoTransicao = Duration(milliseconds: 260);

Route<T> rotaAnimada<T>(Widget pagina, {RouteSettings? settings}) =>
    PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: duracaoTransicao,
      reverseTransitionDuration: duracaoTransicao,
      pageBuilder: (_, __, ___) => pagina,
      transitionsBuilder: (context, animacao, _, filho) {
        if (MediaQuery.of(context).disableAnimations) return filho;
        final curva =
            CurvedAnimation(parent: animacao, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curva,
          child: SlideTransition(
            position:
                Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
                    .animate(curva),
            child: filho,
          ),
        );
      },
    );

/// Troca de etapa/aba: fade + slide curto, ou corte seco se reduced motion.
Widget transicaoSuave(BuildContext context, Widget filho, Key chave) {
  final semAnimacao = MediaQuery.of(context).disableAnimations;
  return AnimatedSwitcher(
    duration: semAnimacao ? Duration.zero : duracaoTransicao,
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    transitionBuilder: (filho, animacao) => FadeTransition(
      opacity: animacao,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.03, 0), end: Offset.zero)
            .animate(animacao),
        child: filho,
      ),
    ),
    child: KeyedSubtree(key: chave, child: filho),
  );
}
