// Entrada 3D leve da home Galaxy Pay.
//
// Cada bloco nasce inclinado em perspectiva (rotateX/rotateY),
// sobe alguns pixels e assenta no lugar, um depois do outro.
// É animação de entrada única, sem loop contínuo, pra não pesar
// em aparelho fraco (Moto E13, 2 GB) nem gastar bateria.
// Com "reduzir animações" ligado no aparelho, mostra direto.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/capacidade_aparelho.dart';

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
  }

  bool _agendado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_agendado) return;
    _agendado = true;
    // Escada curta por aparelho: 120 Hz entra mais rápido e com
    // mais quadros; fraco mantém o ritmo leve de sempre.
    // 520ms + até 5 escadas = tudo assentado em <1s.
    final escada = context.capacidade.escadaEntrada;
    final atraso = escada * widget.ordem.clamp(0, 5);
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
              ..translate(0.0, 26.0 * restante)
              ..scale(1 - 0.018 * restante),
            child: child,
          ),
        );
      },
    );
  }
}

/// Fundo espacial com profundidade e parallax leve: nebulosas
/// ciano/dourada e duas camadas de estrelas (pintadas por código,
/// sem imagem/vídeo) se movem em ritmos diferentes conforme a
/// rolagem da home. Só Transform/CustomPaint barato; com
/// "reduzir animações" fica totalmente estático.
class FundoEspacialGalaxy extends StatelessWidget {
  const FundoEspacialGalaxy({super.key, this.rolagem});

  /// Controller da lista da home; sem ele o fundo é estático.
  final ScrollController? rolagem;

  Widget _camadas(double deslocamento, CapacidadeGalaxy capacidade) {
    // Parallax contido: fundo anda fração da rolagem, sem enjoar.
    // Aparelho moderno: mais profundidade; fraco: o leve de sempre.
    final forca = capacidade.forcaParallax;
    final longe = (deslocamento * 0.045 * forca).clamp(0.0, 42.0 * forca);
    final perto = (deslocamento * 0.10 * forca).clamp(0.0, 84.0 * forca);
    final (estrelasLonge, estrelasPerto) = capacidade.estrelasFundo;
    return Stack(fit: StackFit.expand, children: [
      Transform.translate(
        offset: Offset(0, -longe),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.8, -0.9),
              radius: 1.15,
              colors: [Color(0x3D22D3EE), Color(0x0004081A)],
            ),
          ),
          child: SizedBox.expand(),
        ),
      ),
      Transform.translate(
        offset: Offset(0, -perto * 0.55),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.9, 0.85),
              radius: 1.05,
              colors: [Color(0x2EF5C451), Color(0x0004081A)],
            ),
          ),
          child: SizedBox.expand(),
        ),
      ),
      // Estrelas longe: menores e mais lentas.
      Transform.translate(
        offset: Offset(0, -longe),
        child: CustomPaint(
            painter: _EstrelasGalaxy(
                semente: 7,
                total: estrelasLonge,
                raioMax: 1.15,
                opacidade: 0.5)),
      ),
      // Estrelas perto: poucas, maiores e mais rápidas = profundidade.
      Transform.translate(
        offset: Offset(0, -perto),
        child: CustomPaint(
            painter: _EstrelasGalaxy(
                semente: 29,
                total: estrelasPerto,
                raioMax: 1.9,
                opacidade: 0.85)),
      ),
      // Vinheta suave nas bordas pra dar volume sem blur pesado.
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.25,
            colors: [Color(0x00000000), Color(0x33000000)],
            stops: [0.62, 1],
          ),
        ),
        child: SizedBox.expand(),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final semAnimacao = MediaQuery.of(context).disableAnimations;
    final capacidade = context.capacidade;
    final controller = rolagem;
    return IgnorePointer(
      child: RepaintBoundary(
        child: (semAnimacao || controller == null)
            ? _camadas(0, capacidade)
            : AnimatedBuilder(
                animation: controller,
                builder: (_, __) => _camadas(
                    controller.hasClients ? controller.offset : 0, capacidade),
              ),
      ),
    );
  }
}

/// Estrelas determinísticas (mesma posição sempre, sem Random a
/// cada frame): baratas de pintar e sem tremer na rolagem.
class _EstrelasGalaxy extends CustomPainter {
  const _EstrelasGalaxy({
    required this.semente,
    required this.total,
    required this.raioMax,
    required this.opacidade,
  });
  final int semente;
  final int total;
  final double raioMax;
  final double opacidade;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < total; i++) {
      // Pseudo-aleatório estável por índice/semente.
      final a = ((i + 1) * 2654435761 + semente * 40503) & 0xffff;
      final b = ((i + 1) * 2246822519 + semente * 668265263) & 0xffff;
      final x = (a / 0xffff) * size.width;
      final y = (b / 0xffff) * (size.height + 120) - 60;
      final brilho = 0.35 + ((a >> 4) % 65) / 100;
      tinta.color =
          (i % 7 == 0 ? const Color(0xFFF5C451) : const Color(0xFFDFF6FF))
              .withOpacity((opacidade * brilho).clamp(0.0, 1.0));
      canvas.drawCircle(
          Offset(x, y), 0.55 + ((b >> 5) % 100) / 100 * raioMax, tinta);
    }
  }

  @override
  bool shouldRepaint(_EstrelasGalaxy old) =>
      old.semente != semente || old.total != total;
}

/// Microinteração de toque: encolhe de leve (96%) e volta com
/// mola curta, igual app de banco grande. Serve pra atalho,
/// card e botão (sem onTap, só o visual; o filho trata o toque).
/// Com "reduzir animações", toque direto sem escala.
class PressGalaxy extends StatefulWidget {
  const PressGalaxy({
    super.key,
    required this.child,
    this.onTap,
    this.raio = 20,
    this.rotuloSemantico,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double raio;
  final String? rotuloSemantico;

  @override
  State<PressGalaxy> createState() => _PressGalaxyState();
}

class _PressGalaxyState extends State<PressGalaxy> {
  bool _pressionado = false;

  void _muda(bool v) {
    if (_pressionado != v && mounted) setState(() => _pressionado = v);
  }

  @override
  Widget build(BuildContext context) {
    final semAnimacao = MediaQuery.of(context).disableAnimations;
    Widget conteudo = widget.child;
    if (widget.onTap != null) {
      conteudo = InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(widget.raio),
        splashColor: const Color(0x3322D3EE),
        highlightColor: const Color(0x14F5C451),
        child: conteudo,
      );
    }
    if (semAnimacao) return conteudo;
    // Moderno encolhe um tico mais e responde mais rápido;
    // fraco mantém o toque leve de sempre.
    final escalaToque = switch (context.capacidade.qualidade) {
      QualidadeGalaxy.essencial => 0.955,
      QualidadeGalaxy.equilibrada => 0.95,
      QualidadeGalaxy.alta => 0.945,
    };
    return Semantics(
      button: widget.onTap != null,
      label: widget.rotuloSemantico,
      child: MouseRegion(
        // Tablet/desktop/web: cursor de mãozinha no que é clicável.
        cursor:
            widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        child: Listener(
          onPointerDown: (_) => _muda(true),
          onPointerUp: (_) => _muda(false),
          onPointerCancel: (_) => _muda(false),
          child: AnimatedScale(
            scale: _pressionado ? escalaToque : 1,
            duration: const Duration(milliseconds: 130),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _pressionado ? 0.88 : 1,
              duration: const Duration(milliseconds: 130),
              child: conteudo,
            ),
          ),
        ),
      ),
    );
  }
}

/// Saldo com contagem suave ao abrir e ao mudar (Pix, depósito),
/// e troca animada pra bolinhas quando oculta. Números tabulares
/// pra não dançar a largura. Reduzir animações = valor direto.
class SaldoContagemGalaxy extends StatelessWidget {
  const SaldoContagemGalaxy({
    super.key,
    required this.valor,
    required this.visivel,
    required this.formatar,
    required this.estilo,
  });
  final double valor;
  final bool visivel;
  final String Function(double) formatar;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    final semAnimacao = MediaQuery.of(context).disableAnimations;
    final estiloFixo =
        estilo.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Semantics(
      label: visivel ? 'Saldo da conta' : 'Saldo oculto',
      child: AnimatedSwitcher(
        duration:
            semAnimacao ? Duration.zero : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (filho, animacao) => FadeTransition(
          opacity: animacao,
          child: SlideTransition(
            position:
                Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)
                    .animate(animacao),
            child: filho,
          ),
        ),
        child: visivel
            ? TweenAnimationBuilder<double>(
                key: const ValueKey('saldo-visivel'),
                tween: Tween<double>(begin: 0, end: valor),
                duration: semAnimacao
                    ? Duration.zero
                    : const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => Text(formatar(v), style: estiloFixo),
              )
            : Text('R\$ ••••••',
                key: const ValueKey('saldo-oculto'), style: estiloFixo),
      ),
    );
  }
}

/// Skeleton de carregamento Galaxy: blocos arredondados com brilho
/// passando, no lugar de rodinha solta. Só anima enquanto carrega;
/// com "reduzir animações", blocos parados.
class SkeletonGalaxy extends StatefulWidget {
  const SkeletonGalaxy({super.key, this.linhas = 3, this.altura = 16});
  final int linhas;
  final double altura;

  @override
  State<SkeletonGalaxy> createState() => _SkeletonGalaxyState();
}

class _SkeletonGalaxyState extends State<SkeletonGalaxy>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controle;

  @override
  void initState() {
    super.initState();
    _controle = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 950));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controle.stop();
    } else if (!_controle.isAnimating) {
      _controle.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const larguras = [1.0, 0.72, 0.86, 0.55, 0.64];
    return Semantics(
      label: 'Carregando',
      child: AnimatedBuilder(
        animation: _controle,
        builder: (context, _) {
          final t =
              MediaQuery.of(context).disableAnimations ? 0.35 : _controle.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < widget.linhas; i++) ...[
                FractionallySizedBox(
                  widthFactor: larguras[i % larguras.length],
                  child: Container(
                    height: widget.altura,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(
                        begin: Alignment(-1 + t * 2, 0),
                        end: Alignment(t * 2, 0),
                        colors: const [
                          Color(0xFF101D45),
                          Color(0xFF1D3468),
                          Color(0xFF101D45),
                        ],
                      ),
                    ),
                  ),
                ),
                if (i < widget.linhas - 1) const SizedBox(height: 10),
              ],
            ],
          );
        },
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
  State<CartaoInclinavelGalaxy> createState() => _CartaoInclinavelGalaxyState();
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
    // Aparelho moderno inclina um pouco mais (reflexo acompanha);
    // fraco mantém o limite curto e barato de sempre.
    final limite = context.capacidade.inclinacaoMaximaCartao;
    return GestureDetector(
      // Arrastar inclina; limite curto pra não virar o cartão.
      onPanStart: (_) => HapticFeedback.selectionClick(),
      onPanUpdate: (d) => setState(() {
        _tiltY = (_tiltY + d.delta.dx * 0.004).clamp(-limite, limite);
        _tiltX = (_tiltX - d.delta.dy * 0.004).clamp(-limite, limite);
      }),
      onPanEnd: (_) => _voltar(),
      onPanCancel: _voltar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0012) // perspectiva 3D
          ..rotateX(_tiltX)
          ..rotateY(_tiltY)
          ..scale((_tiltX != 0 || _tiltY != 0) ? 1.015 : 1.0),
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
        child: Stack(children: [
          widget.child,
          // Reflexo de luz: faixa clara que desliza conforme a
          // inclinação, igual plástico de cartão de verdade.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment(-1 - _tiltY * 5, -1 - _tiltX * 4),
                    end: Alignment(0.25 - _tiltY * 5, 0.7 - _tiltX * 4),
                    colors: const [
                      Color(0x00FFFFFF),
                      Color(0x2EFFFFFF),
                      Color(0x12F5C451),
                      Color(0x00FFFFFF),
                    ],
                    stops: const [0.32, 0.5, 0.62, 0.82],
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
