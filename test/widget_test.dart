import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/data/api_client.dart';
import 'package:galaxy_pay/data/cache_local.dart';
import 'package:galaxy_pay/data/conta.dart';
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
  test('cache de CEP despeja o mais antigo e nunca passa do limite', () {
    final cache = CacheCep(maximo: 2);
    cache.guardar('1', 'a');
    cache.guardar('2', 'b');
    expect(cache.buscar('1'), 'a');
    cache.guardar('3', 'c');
    expect(cache.buscar('2'), isNull);
    expect(cache.buscar('3'), 'c');
  });
  testWidgets('cadastro em tela pequena nao estoura e avanca com CPF gerado',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: CadastroPage()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Gerar CPF de teste'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Maria Teste');
    await tester.enterText(find.byType(TextFormField).at(1), 'MARIA.Teste');
    await tester.tap(find.text('Gerar CPF de teste'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Continuar'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Etapa 2 de 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test('EnderecoCep fromJson monta resumo e tolera campo faltando', () {
    final e = EnderecoCep.fromJson({
      'logradouro': 'Rua A',
      'bairro': 'Centro',
      'localidade': 'Rio',
      'uf': 'RJ'
    });
    expect(e.resumo, 'Rua A, Centro — Rio/RJ');
    expect(EnderecoCep.fromJson({}).resumo, '');
  });

  testWidgets('shell tem abas e acoes rapidas simuladas', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ShellPage()));
    await tester.pumpAndSettle();
    for (final t in ['Início','Extrato','Cartão','Ajuda','Pix','Cobrar QR','Indicar']) {
      expect(find.text(t), findsWidgets, reason: t);
    }
  });
  test('pix simulado debita e registra extrato', () {
    final antes = conta.saldoSimulado;
    expect(conta.pixSimulado(10), isTrue);
    expect(conta.saldoSimulado, antes - 10);
    expect(conta.movimentos.first.titulo, 'Pix simulado enviado');
    expect(conta.pixSimulado(999999), isFalse);
  });
}
