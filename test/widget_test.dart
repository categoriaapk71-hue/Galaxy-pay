import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/main.dart';

void main() {
  test('senha valida exige 8, letra, numero e simbolo', () {
    expect(senhaValida('teste123!'), isTrue);
    expect(senhaValida('curta1!'), isFalse);
    expect(senhaValida('semnumero!'), isFalse);
    expect(senhaValida('semsimbolo1'), isFalse);
  });
  test('cep valido tem 8 digitos', () {
    expect(cepValido('21061700'), isTrue);
    expect(cepValido('21061-700'), isTrue);
    expect(cepValido('123'), isFalse);
  });
  test('cpf de teste gerado e valido e formatado', () {
    final cpf = gerarCpfTeste();
    expect(cpfValido(cpf), isTrue);
    expect(cpf.length, 14);
    expect(cpfValido('111.111.111-11'), isFalse);
    expect(cpfValido('123'), isFalse);
  });
  testWidgets('abre na tela de login com aviso de prototipo', (tester) async {
    await tester.pumpWidget(const GalaxyPayApp());
    expect(find.text('Entrar'), findsWidgets);
    expect(find.textContaining('Protótipo de teste'), findsOneWidget);
    expect(find.textContaining('Cobrar'), findsNothing);
  });
  testWidgets('cadastro abre com hero e etapa 1 de 5', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalaxyPayApp());
    await tester.tap(find.text('Criar conta de teste'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Teu dinheiro'), findsOneWidget);
    expect(find.textContaining('Etapa 1 de 5'), findsOneWidget);
    expect(find.text('Gerar CPF de teste'), findsOneWidget);
    expect(find.text('Criar conta grátis'), findsOneWidget);
    expect(find.text('Já tenho conta'), findsOneWidget);
  });
}
