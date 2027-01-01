// Entrada 3D leve da home Galaxy Pay.
//
// Cada bloco nasce inclinado em perspectiva (rotateX/rotateY),
// sobe alguns pixels e assenta no lugar, um depois do outro.
// É animação de entrada única, sem loop contínuo, pra não pesar
// em aparelho fraco (Moto E13, 2 GB) nem gastar bateria.
// Com "reduzir animações" ligado no aparelho, mostra direto.
import 'dart:async';

import 'package:flutter/material.dart';

class Entrada3DGalaxy extends StatefulWidget {
  const Entrada3DGalaxy({
    super.key,
    required this.child,
    this.ordem = 0,
    this.intensidade = 1,
  });

  final Widget child;

  /// Posição na fila da home: 0 entra primeiro, 1 depois, etc.
  final int ordem;

  /// 1 = inclinação padrão; menor = mais discreto.
  final double intensidade;

  @override
  State<Entrada3DGalaxy> createState() => _Entrada3DGalaxyState();
}

class _Entrada3DGalaxyState extends State<Entrada3DGalaxy>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controle;
  late final Animation<double> _progresso;
  Timer? _atrasoTimer;

  @override
  void initState() {
    super.initState();
    _controle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _progresso = CurvedAnimation(parent: _controle, curve: Curves.easeOutCubic);
    // Escada curta: cada bloco espera um pouco mais que o anterior,
    // sem deixar a tela lenta pra usar.
    // 520ms + até 5×60ms de escada = tudo assentado em <1s.
    final atraso = Duration(milliseconds: 60 * widget.ordem.clamp(0, 5));
    _atrasoTimer = Timer(atraso, () {
      if (mounted) _controle.forward();
    });
  }

  @override
  void dispose() {
    _atrasoTimer?.cancel();
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return widget.child;
    return AnimatedBuilder(
      animation: _progresso,
      child: widget.child,
      builder: (context, child) {
        final t = _progresso.value;
        final restante = 1 - t;
        final inclinacao = 0.16 * widget.intensidade;
        return Opacity(
          opacity: t.clamp(0, 1),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012) // perspectiva 3D
              ..rotateX(inclinacao * restante)
              ..rotateY(-inclinacao * 0.6 * restante)
              ..translate(0.0, 26.0 * restante),
            child: child,
          ),
        );
      },
    );
  }
}

/// Fundo espacial estático com profundidade: dois brilhos radiais
/// (ciano no topo, dourado embaixo) atrás dos blocos. Sem vídeo,
/// sem partícula e sem animação contínua — custo zero por frame
/// depois de pintado, ideal pra celular fraco.
class FundoEspacialGalaxy extends StatelessWidget {
  const FundoEspacialGalaxy({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.8, -0.9),
            radius: 1.1,
            colors: [Color(0x3322D3EE), Color(0x0004081A)],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.9, 0.85),
              radius: 1.0,
              colors: [Color(0x26F5C451), Color(0x0004081A)],
            ),
          ),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Cartão que inclina acompanhando o dedo (arrastar), com sombra
/// ciano e dourada se movendo junto da inclinação. Ao soltar,
/// volta suave pro plano. Só Transform + sombra: leve, sem loop.
/// Com "reduzir animações", fica estático.
class CartaoInclinavelGalaxy extends StatefulWidget {
  const CartaoInclinavelGalaxy({super.key, required this.child});

  final Widget child;

  @override
  State<CartaoInclinavelGalaxy> createState() =>
      _CartaoInclinavelGalaxyState();
}

class _CartaoInclinavelGalaxyState extends State<CartaoInclinavelGalaxy> {
  double _tiltX = 0; // inclinação frente/trás (rotateX)
  double _tiltY = 0; // inclinação esquerda/direita (rotateY)

  void _voltar() => setState(() {
        _tiltX = 0;
        _tiltY = 0;
      });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return widget.child;
    return GestureDetector(
      // Arrastar inclina; limite curto pra não virar o cartão.
      onPanUpdate: (d) => setState(() {
        _tiltY = (_tiltY + d.delta.dx * 0.004).clamp(-0.14, 0.14);
        _tiltX = (_tiltX - d.delta.dy * 0.004).clamp(-0.14, 0.14);
      }),
      onPanEnd: (_) => _voltar(),
      onPanCancel: _voltar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0012) // perspectiva 3D
          ..rotateX(_tiltX)
          ..rotateY(_tiltY),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            // Sombra ciano acompanha a inclinação num sentido...
            BoxShadow(
              color: const Color(0xFF22D3EE).withOpacity(0.22),
              blurRadius: 24,
              offset: Offset(_tiltY * 60, 10 - _tiltX * 40),
            ),
            // ...e a dourada no sentido contrário, dando profundidade.
            BoxShadow(
              color: const Color(0xFFF5C451).withOpacity(0.14),
              blurRadius: 32,
              offset: Offset(-_tiltY * 45, 14 + _tiltX * 30),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
