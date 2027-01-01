// UI: transições leves (flutter-animating-apps).
// Só fade + slide curto (transform/opacity), sem blur/partícula/loop: Moto E13 Go.
// Respeita "remover animações" do sistema (MediaQuery.disableAnimations).
import 'package:flutter/material.dart';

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
