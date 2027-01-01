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

  testWidgets('reduzir animações mostra direto, sem Transform',
      (tester) async {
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
            of: find.byType(Entrada3DGalaxy),
            matching: find.byType(Transform)),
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
    final gesto = await tester.startGesture(tester.getCenter(find.text('Órbita')));
    await gesto.moveBy(const Offset(60, -30));
    await tester.pump(const Duration(milliseconds: 200));
    var caixa = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first);
    // Inclinado: matriz fora da identidade.
    expect(caixa.transform!.storage[0], isNot(1));
    await gesto.up();
    await tester.pump(const Duration(milliseconds: 300));
    caixa = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first);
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
}
