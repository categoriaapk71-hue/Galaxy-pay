// Testes dos 3 pilares: features, SDUI com whitelist, segurança
// preparada e conta reativa.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/core/sdui.dart';
import 'package:galaxy_pay/core/seguranca_app.dart';
import 'package:galaxy_pay/data/conta.dart';
import 'package:galaxy_pay/features/registro_features.dart';
import 'package:galaxy_pay/ui/home_sdui.dart';

void main() {
  test('features registradas: pix, cartao, cofrinho e ajuda', () {
    expect(featuresGalaxy.map((f) => f.id),
        containsAll(['pix', 'cartao', 'cofrinho', 'ajuda']));
    expect(featurePorAcao('abrir_pix')?.id, 'pix');
    expect(featurePorAcao('abrir_cartao')?.aba, 2);
    expect(featurePorAcao('acao_inventada'), isNull);
  });

  test('sdui local: secoes validas com acoes da whitelist', () {
    final secoes = lerSduiHome(sduiHomeLocalJson);
    expect(secoes.length, 2);
    expect(secoes.first.tipo, 'banner');
    expect(secoes.first.titulo, 'Novidades da tua órbita');
    for (final secao in secoes) {
      for (final acao in secao.acoes) {
        expect(acoesSduiPermitidas, contains(acao.id));
      }
    }
  });

  test('sdui blindado: tipo e acao desconhecidos sao ignorados', () {
    final secoes = lerSduiHome('{"secoes": ['
        '{"tipo": "banner", "titulo": "Ok", "texto": "x", "acoes": ['
        '{"id": "abrir_pix", "rotulo": "Pix"},'
        '{"id": "apagar_conta", "rotulo": "Apagar"},'
        '{"id": "abrir_url", "rotulo": "Link estranho"}]},'
        '{"tipo": "script", "titulo": "Codigo", "acoes": []},'
        '{"tipo": "banner", "titulo": "", "acoes": []}]}');
    expect(secoes.length, 1);
    expect(secoes.single.acoes.map((a) => a.id), ['abrir_pix']);
    expect(lerSduiHome('json quebrado'), isEmpty);
    expect(lerSduiHome('[]'), isEmpty);
  });

  test('seguranca: integrity e pinning preparados, desligados', () {
    expect(ConfigSeguranca.playIntegrityAtivado, isFalse);
    expect(ConfigSeguranca.pinningAtivado, isFalse);
    // Sem pin configurado, TLS normal decide.
    expect(certificadoAceito('api.exemplo.com', 'AA:BB'), isTrue);
    expect(avaliarAmbiente().nivel, NivelAmbiente.ok);
    expect(
        avaliarAmbiente(rootDetectado: true).nivel, NivelAmbiente.riscoAlto);
    expect(avaliarAmbiente(emuladorDetectado: true).nivel, NivelAmbiente.aviso);
  });

  test('conta reativa avisa quem escuta a cada operacao', () {
    var avisos = 0;
    void escuta() => avisos++;
    conta.addListener(escuta);
    addTearDown(() => conta.removeListener(escuta));
    expect(conta.guardarCofrinho(1), isTrue);
    expect(conta.retirarCofrinho(1), isTrue);
    expect(avisos, 2);
  });

  testWidgets('secoes sdui desenham e chamam a acao ligada', (tester) async {
    var tocouPix = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SecoesSduiHome(aoTocarAcao: {
            'abrir_pix': () => tocouPix = true,
            'abrir_cofrinho': () {},
            'abrir_cartao': () {},
            'abrir_seguranca': () {},
            'abrir_ajuda': () {},
          }),
        ),
      ),
    ));
    expect(find.text('NOVIDADES DA TUA ÓRBITA'), findsOneWidget);
    expect(find.text('Vai direto'), findsOneWidget);
    await tester.tap(find.text('Testar Pix'));
    expect(tocouPix, isTrue);
  });
}
