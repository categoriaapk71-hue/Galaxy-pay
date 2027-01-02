import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/ui/animacao_3d.dart';

void main() {
  testWidgets('entrada 3D assenta e mostra o conteúdo', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Entrada3DGalaxy(ordem: 1, child: Text('Galaxy Pay')),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Galaxy Pay'), findsOneWidget);
    final transform = tester.widget<Transform>(find.byType(Transform).first);
    // No fim da animação a inclinação volta a zero (identidade).
    expect(transform.transform.storage[0], 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduzir animações mostra direto, sem Transform', (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const Scaffold(
        body: Entrada3DGalaxy(child: Text('Galaxy Pay')),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Galaxy Pay'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(Entrada3DGalaxy), matching: find.byType(Transform)),
        findsNothing);
  });

  testWidgets('cartão inclina com o dedo e volta ao soltar', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(
          child: CartaoInclinavelGalaxy(
            child: SizedBox(width: 200, height: 120, child: Text('Órbita')),
          ),
        ),
      ),
    ));
    final gesto =
        await tester.startGesture(tester.getCenter(find.text('Órbita')));
    await gesto.moveBy(const Offset(60, -30));
    await tester.pump(const Duration(milliseconds: 200));
    var caixa =
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer).first);
    // Inclinado: matriz fora da identidade.
    expect(caixa.transform!.storage[0], isNot(1));
    await gesto.up();
    await tester.pump(const Duration(milliseconds: 300));
    caixa =
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer).first);
    expect(caixa.transform!.storage[0], 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduzir animações: cartão estático e fundo presente',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const Scaffold(
        body: Stack(children: [
          Positioned.fill(child: FundoEspacialGalaxy()),
          CartaoInclinavelGalaxy(child: Text('Órbita')),
        ]),
      ),
    ));
    expect(find.text('Órbita'), findsOneWidget);
    expect(find.byType(FundoEspacialGalaxy), findsOneWidget);
    expect(find.byType(AnimatedContainer), findsNothing);
  });

  testWidgets('parallax: fundo acompanha rolagem sem quebrar', (tester) async {
    final rolagem = ScrollController();
    addTearDown(rolagem.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Stack(children: [
          Positioned.fill(child: FundoEspacialGalaxy(rolagem: rolagem)),
          ListView(controller: rolagem, children: const [
            SizedBox(height: 900, child: Text('topo')),
            Text('fim'),
          ]),
        ]),
      ),
    ));
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(find.byType(FundoEspacialGalaxy), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('microinteração: atalho encolhe no toque e dispara',
      (tester) async {
    var toques = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PressGalaxy(
          onTap: () => toques++,
          child: const SizedBox(width: 120, height: 80, child: Text('Pix')),
        ),
      ),
    ));
    final gesto = await tester.startGesture(tester.getCenter(find.text('Pix')));
    await tester.pump(const Duration(milliseconds: 160));
    final escala = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(escala.scale, lessThan(1));
    await gesto.up();
    await tester.pump();
    expect(toques, 1);
  });

  testWidgets('saldo conta até o valor e oculta em bolinhas', (tester) async {
    Widget tela(bool visivel) => MaterialApp(
          home: Scaffold(
            body: SaldoContagemGalaxy(
              valor: 100,
              visivel: visivel,
              formatar: (v) => 'R\$ ${v.toStringAsFixed(2)}',
              estilo: const TextStyle(fontSize: 24),
            ),
          ),
        );
    await tester.pumpWidget(tela(true));
    await tester.pumpAndSettle();
    expect(find.text('R\$ 100.00'), findsOneWidget);
    await tester.pumpWidget(tela(false));
    await tester.pumpAndSettle();
    expect(find.text('R\$ ••••••'), findsOneWidget);
  });

  testWidgets('skeleton mostra blocos e respeita reduzir animações',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const Scaffold(body: SkeletonGalaxy(linhas: 3)),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SkeletonGalaxy), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
