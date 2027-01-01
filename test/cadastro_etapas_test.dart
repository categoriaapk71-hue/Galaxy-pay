import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/main.dart';

Future<void> tocar(WidgetTester tester, String texto) async {
  await tester.scrollUntilVisible(find.text(texto), 250,
      scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'passo 3: cadastro na ordem CPF, contato, CEP, documento, '
      'senha e analise, com progresso e erros simples', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: CadastroPage()));
    await tester.pumpAndSettle();

    // Etapa 1: CPF + nome, progresso visível; erro simples sem preencher.
    expect(
        find.textContaining('Etapa 1 de 8 • 13% — CPF e nome'), findsOneWidget);
    await tocar(tester, 'Continuar');
    expect(find.textContaining('Etapa 1 de 8'), findsOneWidget);
    await tocar(tester, 'Gerar CPF de teste');
    await tester.enterText(find.byType(TextFormField).at(1), 'Maria Teste');
    await tester.enterText(find.byType(TextFormField).at(2), 'maria.teste');
    await tocar(tester, 'Continuar');

    // Etapa 2: e-mail/celular + código simulado.
    expect(find.textContaining('Etapa 2 de 8'), findsOneWidget);
    expect(find.textContaining('E-mail e celular'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'maria@teste.com');
    await tester.enterText(find.byType(TextFormField).at(1), '21999999999');
    await tocar(tester, 'Enviar códigos');
    expect(find.textContaining('nenhum e-mail, SMS ou WhatsApp real'),
        findsOneWidget);
    final textos = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .toList();
    final codEmail =
        textos.firstWhere((t) => t.startsWith('E-mail: ')).split(' ').last;
    final codTel =
        textos.firstWhere((t) => t.startsWith('WhatsApp: ')).split(' ').last;
    await tester.enterText(find.byType(TextFormField).at(2), codEmail);
    await tester.enterText(find.byType(TextFormField).at(3), codTel);
    await tocar(tester, 'Continuar');

    // Etapa 3: CEP preenche endereço; só número/complemento.
    expect(find.textContaining('Etapa 3 de 8'), findsOneWidget);
    expect(find.textContaining('Onde você mora?'), findsOneWidget);
    // Sem rede no teste, buscar CEP cai no endereço a confirmar.
    await tester.enterText(find.byType(TextFormField).at(0), '21061700');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Número *'), findsOneWidget);
    expect(find.text('Complemento'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), '106');
    await tocar(tester, 'Continuar');

    // Etapa 4: documento + selfie simulados, sem enviar nada real.
    expect(find.textContaining('Etapa 4 de 8'), findsOneWidget);
    expect(find.textContaining('Documento e selfie'), findsOneWidget);
    await tocar(tester, 'Continuar');
    expect(find.textContaining('Falta simular os três'), findsOneWidget);
    await tocar(tester, 'Simular: Frente do documento');
    await tocar(tester, 'Simular: Verso do documento');
    await tocar(tester, 'Simular: Selfie pra confirmar que é você');
    await tocar(tester, 'Continuar');

    // Etapa 5: senha com regra.
    expect(find.textContaining('Etapa 5 de 8'), findsOneWidget);
    expect(find.textContaining('Crie sua senha'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Galaxy123!');
    await tester.enterText(find.byType(TextFormField).at(1), 'Galaxy123!');
    await tocar(tester, 'Continuar');

    // Etapa 6: perfil; etapa 7: resumo/termos; etapa 8: análise.
    expect(find.textContaining('Etapa 6 de 8'), findsOneWidget);
    await tocar(tester, 'Motoboy');
    await tocar(tester, 'Até R\$ 1.621');
    await tocar(tester, 'Continuar');
    expect(find.textContaining('Etapa 7 de 8'), findsOneWidget);
    await tocar(
        tester, 'Li e aceito os termos da conta e a política de privacidade.');
    await tocar(tester, 'Enviar pra análise');
    expect(find.textContaining('Etapa 8 de 8 • 100%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.textContaining('Conta aprovada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
