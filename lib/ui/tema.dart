// Tema/marca Galaxy Pay: Sora nos títulos e números, corpo na fonte
// do aparelho (leve pro Moto E13, offline). Português simples, sem
// promessa de ganho e sem dizer que é banco licenciado. Assinaturas:
// órbita, TON 618, Galaxy Coin e o slogan "Teu dinheiro, tua órbita.".
import 'package:flutter/material.dart';

import '../core/capacidade_aparelho.dart';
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
    // Densidade adaptativa: toque confortável no celular,
    // compacto onde tem mouse/teclado (tablet/desktop/web).
    visualDensity: VisualDensity.adaptivePlatformDensity,
    focusColor: CoresGalaxy.ciano,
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
          displayLarge: base.textTheme.displayLarge?.copyWith(
              fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
          headlineLarge: base.textTheme.headlineLarge?.copyWith(
              fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
              fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
          titleLarge: base.textTheme.titleLarge?.copyWith(
              fontFamily: fonteTitulo, fontFamilyFallback: fontesFallback),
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
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: GalaxyPageTransitionsBuilder(),
      TargetPlatform.iOS: GalaxyPageTransitionsBuilder(),
    }),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 3,
        shadowColor: const Color(0x66F5C451),
        overlayColor: const Color(0x2EFFFFFF),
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
        overlayColor: const Color(0x2622D3EE),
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

/// Tema claro Galaxy: mesma identidade (ciano/dourado/órbita),
/// fundo claro pra quem prefere. PRONTO mas ainda não é o padrão:
/// as telas atuais usam os tokens escuros direto, então ligar o
/// claro antes de migrar os tokens deixaria tela misturada.
/// A identidade oficial segue o espaço profundo escuro; o claro
/// entra quando os tokens forem por tema, sem quebrar nada.
ThemeData temaGalaxyClaro() {
  final base = ThemeData.light(useMaterial3: true);
  const fundoClaro = Color(0xFFEEF4FF);
  const tinta = CoresGalaxy.tinta;
  // Ciano escurecido pra contraste AA em fundo claro.
  const cianoClaro = Color(0xFF0369A1);
  return base.copyWith(
    visualDensity: VisualDensity.adaptivePlatformDensity,
    focusColor: cianoClaro,
    scaffoldBackgroundColor: fundoClaro,
    colorScheme: const ColorScheme.light(
      primary: cianoClaro,
      secondary: CoresGalaxy.ambar,
      surface: Colors.white,
      onSurface: tinta,
      error: Color(0xFFBE123C),
    ),
    textTheme: base.textTheme.apply(
      fontFamily: fonteGalaxy,
      fontFamilyFallback: fontesFallback,
      bodyColor: tinta,
      displayColor: tinta,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFB9C6E8))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: cianoClaro, width: 2)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: GalaxyPageTransitionsBuilder(),
      TargetPlatform.iOS: GalaxyPageTransitionsBuilder(),
    }),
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
  );
}

/// Alto contraste (acessibilidade do sistema): texto branco puro,
/// bordas fortes e foco bem visível, mantendo ciano/dourado.
ThemeData temaGalaxyAltoContraste() {
  final base = temaGalaxyEscuro();
  return base.copyWith(
    colorScheme: const ColorScheme.highContrastDark(
      primary: CoresGalaxy.ciano,
      secondary: CoresGalaxy.dourado,
      surface: Color(0xFF000000),
      onSurface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.black,
    textTheme: base.textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      fillColor: Colors.black,
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.white, width: 1.6)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: CoresGalaxy.ciano, width: 3)),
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
        // Sombra em camadas: contato curta + ambiente azulada,
        // pra card parecer flutuar sobre o fundo espacial.
        boxShadow: const [
          BoxShadow(
              color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 4)),
          BoxShadow(
              color: Color(0x1F22D3EE), blurRadius: 26, offset: Offset(0, 12)),
        ],
      );
}

// UI: transições leves (flutter-animating-apps).
// Só fade + slide curto (transform/opacity), sem blur/partícula/loop: Moto E13 Go.
// Respeita "remover animações" do sistema (MediaQuery.disableAnimations).

const duracaoTransicao = Duration(milliseconds: 260);

/// Transição Galaxy compartilhada: entrada com fade + deslize +
/// escala curta, e a tela de trás recua de leve (parallax) quando
/// outra abre por cima. Só transform/opacity: leve no Moto E13.
Widget _transicaoGalaxy(BuildContext context, Animation<double> animacao,
    Animation<double> secundaria, Widget filho) {
  if (MediaQuery.of(context).disableAnimations) return filho;
  // 120 Hz: deslize um pouco maior e mais quadros = sensação de
  // app premium; aparelho fraco: deslize curto e barato.
  final deslize = switch (context.capacidade.qualidade) {
    QualidadeGalaxy.essencial => 0.045,
    QualidadeGalaxy.equilibrada => 0.06,
    QualidadeGalaxy.alta => 0.075,
  };
  final entrada = CurvedAnimation(parent: animacao, curve: Curves.easeOutCubic);
  final recuo = CurvedAnimation(parent: secundaria, curve: Curves.easeOutCubic);
  return FadeTransition(
    opacity: entrada,
    child: SlideTransition(
      position: Tween<Offset>(begin: Offset(deslize, 0.012), end: Offset.zero)
          .animate(entrada),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.985, end: 1).animate(entrada),
        child: SlideTransition(
          // Tela anterior desliza pra esquerda e escurece um pouco.
          position:
              Tween<Offset>(begin: Offset.zero, end: const Offset(-0.035, 0))
                  .animate(recuo),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1, end: 0.72).animate(recuo),
            child: filho,
          ),
        ),
      ),
    ),
  );
}

/// Aplica a transição Galaxy também nas rotas Material comuns
/// (MaterialPageRoute), sem precisar trocar cada chamada.
class GalaxyPageTransitionsBuilder extends PageTransitionsBuilder {
  const GalaxyPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
          PageRoute<T> route,
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child) =>
      _transicaoGalaxy(context, animation, secondaryAnimation, child);
}

Route<T> rotaAnimada<T>(Widget pagina, {RouteSettings? settings}) =>
    PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: duracaoTransicao,
      reverseTransitionDuration: duracaoTransicao,
      pageBuilder: (_, __, ___) => pagina,
      transitionsBuilder: _transicaoGalaxy,
    );

/// Troca de etapa/aba: fade + slide curto, ou corte seco se reduced motion.
Widget transicaoSuave(BuildContext context, Widget filho, Key chave) {
  final semAnimacao = MediaQuery.of(context).disableAnimations;
  return AnimatedSwitcher(
    duration: semAnimacao ? Duration.zero : context.capacidade.duracaoTransicao,
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    transitionBuilder: (filho, animacao) => FadeTransition(
      opacity: animacao,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.99, end: 1).animate(animacao),
        child: SlideTransition(
          position:
              Tween<Offset>(begin: const Offset(0.03, 0), end: Offset.zero)
                  .animate(animacao),
          child: filho,
        ),
      ),
    ),
    child: KeyedSubtree(key: chave, child: filho),
  );
}
