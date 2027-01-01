import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/data/cache_local.dart';
import 'package:galaxy_pay/data/conta.dart';
import 'package:galaxy_pay/model/modelos_home.dart';
import 'package:galaxy_pay/ui/home_sdui.dart';
import 'package:galaxy_pay/ui/tema.dart';
import 'package:galaxy_pay/viewmodel/home_view_model.dart';

void main() {
  test('tema Galaxy é ciano/dourado espacial, nunca roxo de outro banco', () {
    expect(GalaxyTheme.cianoPrincipal, const Color(0xFF22D3EE));
    expect(GalaxyTheme.douradoPrincipal, const Color(0xFFF5C451));
    expect(GalaxyTheme.fundoEspacial, const Color(0xFF04081A));
  });

  test('modelos: UserAccount, Transaction e ShortcutAction da home', () {
    final c = Conta()..nome = 'Kleyson Teste';
    final account = UserAccount.daConta(c);
    expect(account.primeiroNome, 'Kleyson');
    expect(account.saldo, c.saldoSimulado);
    expect(atalhosHome.take(5).map((a) => a.id),
        ['pix', 'pagar', 'transferir', 'depositar', 'recarga']);
    final t = Transaction(c.movimentos.first);
    expect(t.entrada, isTrue);
    expect(t.paraJson()['titulo'], 'Saldo inicial');
  });

  test('HomeViewModel alterna saldo e reage a movimentação', () {
    final c = Conta();
    final vm = HomeViewModel(c);
    var avisos = 0;
    vm.addListener(() => avisos++);
    expect(vm.isBalanceVisible, isTrue);
    vm.toggleBalanceVisibility();
    expect(vm.isBalanceVisible, isFalse);
    final antes = vm.transactions.length;
    expect(c.cobrarQrSimulado(25, deposito: true), isTrue);
    expect(vm.transactions.length, antes + 1);
    expect(vm.account.saldo, c.saldoSimulado);
    expect(avisos, greaterThanOrEqualTo(2));
    vm.dispose();
  });

  test('persistência local: transação simulada vai e volta mascarada', () {
    final c = Conta()..nome = 'Kleyson';
    c.pixSimulado(10, destino: 'maria.exemplo@teste.com');
    final cache = CacheLocal.instancia;
    cache.capturarContaSimulada(c);
    final json =
        jsonEncode(cache.transacoesSimuladas.map((t) => t.paraJson()).toList());
    expect(json.contains('maria.exemplo@teste.com'), isFalse);
    expect(json.contains('Pix enviado'), isTrue);

    final restaurada = Conta();
    cache.restaurarContaSimulada(restaurada);
    expect(restaurada.movimentos.first.titulo, 'Pix enviado');
    expect(restaurada.saldoSimulado, c.saldoSimulado);
  });

  testWidgets('componentes home: header, conta oculta, carrossel, pré-pago',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    String? tocado;
    await tester.pumpWidget(MaterialApp(
      theme: temaGalaxyEscuro(),
      home: Scaffold(
        body: ListView(children: [
          TopHeaderGalaxy(
            nome: 'Kleyson',
            saldoVisivel: false,
            aoAlternarSaldo: () {},
            aoAjuda: () {},
            aoConvidar: () {},
          ),
          const AccountSectionGalaxy(
              saldo: 1000, saldoVisivel: false, aoAbrirExtrato: _nada),
          ActionCarouselGalaxy(
              atalhos: atalhosHome, aoTocar: (a) => tocado = a.id),
          const MyCardsBannerGalaxy(aoTocar: _nada),
          const PrepaidCardSectionGalaxy(
              saldo: 1000,
              limiteDiario: 2000,
              bloqueado: false,
              aoBloquear: _nadaBool,
              saldoVisivel: false),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Kleyson'), findsOneWidget);
    expect(find.byTooltip('Mostrar saldo'), findsOneWidget);
    expect(find.byTooltip('Ajuda'), findsOneWidget);
    expect(find.byTooltip('Convidar'), findsOneWidget);
    expect(find.text('Conta'), findsOneWidget);
    expect(find.text('R\$ ••••••'), findsWidgets);
    expect(find.textContaining('Valores de demonstração'), findsOneWidget);
    expect(find.text('Saldo fictício de demonstração'), findsOneWidget);
    expect(find.text('Pagar'), findsOneWidget);
    expect(find.text('Transferir'), findsOneWidget);
    expect(find.text('Depositar'), findsOneWidget);
    expect(find.text('Área Pix'), findsOneWidget);
    expect(find.text('Meus cartões'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sem fatura — é pré-pago'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Cartão pré-pago Galaxy'), findsOneWidget);
    expect(find.textContaining('Fatura atual'), findsNothing);
    await tester.tap(find.text('Área Pix'));
    expect(tocado, 'pix');
    expect(tester.takeException(), isNull);
  });
}

void _nada() {}
void _nadaBool(bool _) {}
