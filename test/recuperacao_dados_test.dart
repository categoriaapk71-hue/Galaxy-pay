import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/core/validacao.dart';
import 'package:galaxy_pay/data/conta.dart';
import 'package:galaxy_pay/ui/recuperacao_dados.dart';
import 'package:galaxy_pay/ui/tema.dart';

void prepararConta() {
  conta.nome = 'Maria Teste';
  conta.usuario = 'maria.teste';
  conta.cpfTeste = '52998224725';
  conta.email = 'maria@teste.com';
  conta.celular = '(21) 99999-1111';
  conta.dataNascimento = null;
  conta.senhaHash = hashSimples('Galaxy123!');
}

Future<void> tocar(WidgetTester tester, String texto) async {
  await tester.scrollUntilVisible(find.text(texto), 250,
      scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

String codigoNaTela(WidgetTester tester) {
  final textos = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .join(' ');
  final m = RegExp(r'código[^0-9]*(\d{6})').firstMatch(textos);
  expect(m, isNotNull, reason: textos);
  return m!.group(1)!;
}

void main() {
  setUp(prepararConta);

  test('validações: e-mail, celular com DDD e nascimento 18+', () {
    expect(emailValido('voce@exemplo.com'), isTrue);
    expect(emailValido('voce@exemplo'), isFalse);
    expect(celularValido('(21) 99999-9999'), isTrue);
    expect(celularValido('99999-9999'), isFalse);
    expect(celularValido('(01) 99999-9999'), isFalse);
    expect(lerDataNascimento('31/02/2000'), isNull);
    final hoje = DateTime(2027, 1, 1);
    expect(erroDataNascimento(DateTime(2000, 6, 15), hoje: hoje), isNull);
    expect(erroDataNascimento(DateTime(2028, 1, 1), hoje: hoje),
        contains('futuro'));
    expect(erroDataNascimento(DateTime(2015, 1, 1), hoje: hoje),
        contains('18 anos'));
    expect(mascararEmail('maria@teste.com'), 'm•••@teste.com');
    expect(mascararTelefone('(21) 99999-1111'), '(21) •••••-1111');
  });

  testWidgets('recuperação: CPF, canal mascarado, código e nova senha',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: temaGalaxyEscuro(),
      home: const RecuperacaoAcessoPage(),
    ));
    await tester.enterText(find.byType(TextField).first, '52998224725');
    await tocar(tester, 'Continuar');
    expect(find.textContaining('m•••@teste.com'), findsOneWidget);
    await tocar(tester, 'Enviar código');
    expect(find.textContaining('nenhum e-mail, SMS ou WhatsApp real'),
        findsOneWidget);
    final codigo = codigoNaTela(tester);
    await tester.enterText(find.byType(TextField).first, '000000');
    await tocar(tester, 'Confirmar código');
    expect(find.textContaining('Código não confere'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, codigo);
    await tocar(tester, 'Confirmar código');
    expect(find.text('Crie sua nova senha'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Galaxy456!');
    await tester.enterText(find.byType(TextField).at(1), 'Galaxy456!');
    await tocar(tester, 'Salvar nova senha');
    expect(find.text('Senha trocada!'), findsOneWidget);
    expect(conta.senhaHash, hashSimples('Galaxy456!'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem acesso aos contatos: simulação e atendimento humano',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: temaGalaxyEscuro(),
      home: const RecuperacaoAcessoPage(),
    ));
    await tocar(tester, 'Perdi acesso ao e-mail e ao telefone');
    expect(find.textContaining('nenhum documento ou selfie real'),
        findsOneWidget);
    await tocar(tester, 'Simular: documento de identidade');
    await tocar(tester, 'Simular: selfie pra confirmar que é você');
    await tocar(tester, 'Solicitar atendimento humano');
    expect(find.textContaining('Protocolo de teste'), findsOneWidget);
  });

  testWidgets('dados da conta: telefone/e-mail com código e nascimento',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: temaGalaxyEscuro(),
      home: const DadosContaPage(),
    ));
    expect(find.textContaining('(21) •••••-1111'), findsOneWidget);
    expect(find.textContaining('m•••@teste.com'), findsOneWidget);

    // Telefone inválido não gera código.
    await tester.enterText(find.byType(TextField).at(0), '99999');
    await tocar(tester, 'Enviar código pro novo telefone');
    expect(find.textContaining('Telefone inválido'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '21988887777');
    await tocar(tester, 'Enviar código pro novo telefone');
    await tester.enterText(find.byType(TextField).at(1), codigoNaTela(tester));
    await tocar(tester, 'Salvar novo telefone');
    expect(conta.celular, '(21) 98888-7777');

    await tester.enterText(find.byType(TextField).at(2), 'nova@teste.com');
    await tocar(tester, 'Enviar código pro novo e-mail');
    await tester.enterText(find.byType(TextField).at(3), codigoNaTela(tester));
    await tocar(tester, 'Salvar novo e-mail');
    expect(conta.email, 'nova@teste.com');

    // Nascimento menor de idade é recusado; válido com senha salva.
    await tester.enterText(find.byType(TextField).at(4), '15/06/2015');
    await tester.enterText(find.byType(TextField).at(5), 'Galaxy123!');
    await tocar(tester, 'Salvar data de nascimento');
    expect(find.textContaining('precisa ter 18 anos ou mais'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(4), '15/06/2000');
    await tocar(tester, 'Salvar data de nascimento');
    expect(conta.dataNascimento, DateTime(2000, 6, 15));
    expect(tester.takeException(), isNull);
  });

  testWidgets('trocar senha logado exige senha atual', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: temaGalaxyEscuro(),
      home: const TrocarSenhaPage(),
    ));
    await tester.enterText(find.byType(TextField).at(0), 'Errada123!');
    await tester.enterText(find.byType(TextField).at(1), 'Galaxy789!');
    await tester.enterText(find.byType(TextField).at(2), 'Galaxy789!');
    await tocar(tester, 'Salvar nova senha');
    expect(find.textContaining('Senha atual não confere'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Galaxy123!');
    await tocar(tester, 'Salvar nova senha');
    expect(find.text('Senha trocada!'), findsOneWidget);
    expect(conta.senhaHash, hashSimples('Galaxy789!'));
  });
}
