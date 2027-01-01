import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/data/api_client.dart';
import 'package:galaxy_pay/data/cache_local.dart';
import 'package:galaxy_pay/data/conta.dart';
import 'package:galaxy_pay/data/pix_chave.dart';
import 'package:galaxy_pay/data/contrato_api.dart';
import 'package:galaxy_pay/main.dart';
import 'package:galaxy_pay/ui/pix_modalidades.dart';
import 'package:galaxy_pay/ui/cartao_detalhe.dart';
import 'package:galaxy_pay/ui/central_protecao.dart';
import 'package:galaxy_pay/ui/seu_dinheiro.dart';

void main() {
  test('senha: primeira maiuscula, resto minusculo, numero e simbolo', () {
    expect(senhaValida('Galaxy123!'), isTrue);
    expect(senhaValida('galaxy123!'), isFalse); // primeira minúscula
    expect(senhaValida('GALaxy123!'), isFalse); // maiúscula no resto
    expect(senhaValida('Galaxy123'), isFalse); // sem símbolo
    expect(senhaValida('Galaxyabc!'), isFalse); // sem número
    expect(senhaValida('Gala1!'), isFalse); // curta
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
  testWidgets('abre como cliente na abertura de conta etapa 1 de 8',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalaxyPayApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Teu dinheiro'), findsOneWidget);
    expect(find.textContaining('Etapa 1 de 8'), findsOneWidget);
    expect(find.text('Gerar CPF de teste'), findsOneWidget);
    expect(find.text('Criar conta grátis'), findsOneWidget);
    expect(find.text('Já tenho conta'), findsOneWidget);
    expect(find.textContaining('Protótipo'), findsNothing);
    expect(find.textContaining('CPF real'), findsWidgets);
  });
  testWidgets('ja tenho conta abre login com CPF e senha', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalaxyPayApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Já tenho conta'));
    await tester.pumpAndSettle();
    expect(find.text('CPF'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Abrir minha conta grátis'), findsOneWidget);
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
    // Passo 3: etapa 1 é CPF (campo 0), nome (1) e usuário (2).
    await tester.tap(find.text('Gerar CPF de teste'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).at(1), 'Maria Teste');
    await tester.enterText(find.byType(TextFormField).at(2), 'MARIA.Teste');
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Continuar'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Etapa 2 de 8'), findsOneWidget);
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
    for (final t in [
      'Início',
      'Extrato',
      'Cartão',
      'Ajuda',
      'Área Pix',
      'Pagar',
      'Transferir',
      'Depositar',
      'Recarga de celular',
      'Pagar boleto',
      'Cofrinho',
      'Cobrar QR',
      'Indicar',
      'Meus cartões',
      'Criar cartão virtual',
      'Pedir cartão físico',
      'Robozinho'
    ]) {
      expect(find.text(t), findsWidgets, reason: t);
    }
    await tester.scrollUntilVisible(find.text('Desbloqueio do aparelho'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Desbloqueio do aparelho'), findsWidgets);
  });
  testWidgets('atalhos home abrem pix, boleto, recarga e cofrinho',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ShellPage()));
    await tester.pumpAndSettle();
    // Pix
    await tester.tap(find.text('Área Pix').first);
    await tester.pumpAndSettle();
    expect(find.text('Enviar Pix'), findsOneWidget);
    expect(find.textContaining('simulado'), findsNothing);
    // Autodetectação: colou a chave de exemplo, já mostra quem recebe.
    await tester.enterText(
        find.byType(TextField).first, 'maria.exemplo@teste.com');
    await tester.pumpAndSettle();
    expect(find.textContaining('detectada'), findsOneWidget);
    expect(find.text('Maria Exemplo'), findsOneWidget);
    await tester.tap(find.text('Enviar Pix'));
    await tester.pumpAndSettle();
    // Passo 4: confirmação antes de pagar, destino detectado mascarado.
    expect(find.text('Confere antes de confirmar'), findsOneWidget);
    expect(find.text('Maria Exemplo'), findsWidgets);
    await tester.scrollUntilVisible(
        find.text('Confirmar pagamento simulado'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Confirmar pagamento simulado'));
    await tester.pumpAndSettle();
    expect(find.text('Comprovante'), findsOneWidget);
    expect(find.text('Destino'), findsOneWidget);
    expect(find.text('Origem'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Voltar pra conta'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Voltar pra conta'));
    await tester.pumpAndSettle();
    // Pagar boleto (carrossel horizontal: rola até aparecer)
    await tester.scrollUntilVisible(find.text('Pagar boleto').first, 200,
        scrollable: find.byType(Scrollable).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pagar boleto').first);
    await tester.pumpAndSettle();
    expect(find.text('Linha digitável'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    // Recarga de celular com campo de telefone
    await tester.scrollUntilVisible(find.text('Recarga de celular').first, -200,
        scrollable: find.byType(Scrollable).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recarga de celular').first);
    await tester.pumpAndSettle();
    expect(find.text('Telefone com DDD'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '21999999999');
    await tester.tap(find.text('Recarregar'));
    await tester.pumpAndSettle();
    expect(find.text('Confere antes de confirmar'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.text('Confirmar pagamento simulado'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Confirmar pagamento simulado'));
    await tester.pumpAndSettle();
    expect(find.text('Comprovante'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Voltar pra conta'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Voltar pra conta'));
    await tester.pumpAndSettle();
    // Cofrinho
    await tester.scrollUntilVisible(find.text('Cofrinho').first, 200,
        scrollable: find.byType(Scrollable).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cofrinho').first);
    await tester.pumpAndSettle();
    expect(find.text('Cofrinho Galaxy'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Confere antes de confirmar'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.text('Confirmar pagamento simulado'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Confirmar pagamento simulado'));
    await tester.pumpAndSettle();
    expect(find.text('Comprovante'), findsOneWidget);
    expect(find.textContaining('Guardado no cofrinho'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  test('pix simulado debita e registra extrato', () {
    final antes = conta.saldoSimulado;
    expect(conta.pixSimulado(10), isTrue);
    expect(conta.saldoSimulado, antes - 10);
    expect(conta.movimentos.first.titulo, 'Pix enviado');
    expect(conta.pixSimulado(999999), isFalse);
  });
  test('cartao virtual compra simulada e limite', () {
    conta.criarVirtual();
    expect(conta.compraVirtualSimulada(10), isFalse); // falta ativar
    conta.virtualAtivo = true;
    final antes = conta.saldoSimulado;
    expect(conta.compraVirtualSimulada(10), isTrue);
    expect(conta.saldoSimulado, antes - 10);
    expect(conta.movimentos.first.categoria, 'Cartão');
    conta.virtualBloqueado = true;
    expect(conta.compraVirtualSimulada(10), isFalse);
    conta.virtualBloqueado = false;
    final limiteAntes = conta.limiteDiario;
    expect(conta.aumentarLimite(), isTrue);
    expect(conta.limiteDiario, limiteAntes + 1000);
  });
  test('pix com mesma chave de idempotencia nao debita duas vezes', () {
    final antes = conta.saldoSimulado;
    expect(conta.pixSimulado(10, chaveIdempotencia: 'pix-teste-1'), isTrue);
    expect(conta.pixSimulado(10, chaveIdempotencia: 'pix-teste-1'), isFalse);
    expect(conta.saldoSimulado, antes - 10);
  });
  test('pagamento sem chave de idempotencia nem chama', () async {
    final client = ApiClient(timeout: const Duration(seconds: 1));
    await expectLater(
      client.postPagamentoJson(Uri.https('exemplo.com', '/pix'), {},
          chaveIdempotencia: ''),
      throwsA(isA<ApiException>()),
    );
  });

  test('mesma chave valor diferente recusada', () {
    expect(conta.pixSimulado(5, chaveIdempotencia: 'pix-teste-2'), isTrue);
    expect(conta.pixSimulado(6, chaveIdempotencia: 'pix-teste-2'), isFalse);
    expect(conta.ultimoStatusIdempotencia, 'recusada_valor_diferente');
  });
  test('webhook so assinatura conferida e duplicado ignorado', () async {
    final fila = FilaWebhooks();
    bool ok(Map<String, dynamic> e) => e['assinatura'] == 'ok';
    expect(fila.receber({'id': 'e1', 'assinatura': 'x'}, assinaturaConfere: ok),
        isFalse);
    expect(
        fila.receber({'id': 'e1', 'assinatura': 'ok'}, assinaturaConfere: ok),
        isTrue);
    expect(
        fila.receber({'id': 'e1', 'assinatura': 'ok'}, assinaturaConfere: ok),
        isFalse);
    expect(fila.pendentes, 1);
    expect(await fila.processar((_) async {}), 1);
    expect(fila.pendentes, 0);
  });
  test('paginacao pagina tamanho total leve', () {
    final p = Pagina.de(List.generate(100, (i) => i), pagina: 1, tamanho: 500);
    expect(p.tamanho, 50);
    expect(p.total, 100);
    expect(p.itens.first, 50);
  });
  test('erro padrao nao vaza cpf nem chave', () {
    final e = ErroPadrao('x', 'msg', 'cpf 123.456.789-00 chave=abc123');
    expect(e.toJson()['detalhe'], isNot(contains('123.456')));
    expect(e.toJson()['detalhe'], isNot(contains('abc123')));
  });
  test('bot faq base gratis, ia so nao resolvido, registra custo', () {
    final bot = BotBase();
    expect(bot.responder('como funciona o pix?').$2, 'base');
    expect(bot.responder('pergunta estranha', ia: (_) => 'resposta').$2, 'ia');
    expect(bot.perguntas, 2);
    expect(bot.resolvidasBase, 1);
    expect(bot.resolvidasIa, 1);
    expect(bot.custoEstimadoIa, greaterThan(0));
  });

  test('privacidade e seguranca honestas, sem promessa absoluta', () {
    final priv = PrivacidadeSeguranca.privacidadeSecoes
        .map((e) => '${e.$1} ${e.$2}')
        .join(' ');
    final seg = PrivacidadeSeguranca.segurancaSecoes
        .map((e) => '${e.$1} ${e.$2}')
        .join(' ');
    expect(PrivacidadeSeguranca.avisoDesenvolvimento,
        contains('parceiro autorizado em preparação'));
    expect(PrivacidadeSeguranca.avisoDesenvolvimento,
        contains('nenhum dinheiro real se move'));
    expect(PrivacidadeSeguranca.avisoDesenvolvimento,
        contains('não uses CPF/senha real'));
    expect(priv, contains('não é banco licenciado'));
    expect(priv, contains('categoriaapk71@gmail.com'));
    expect(priv, contains('01/01/2027'));
    expect(seg, contains('NUNCA pede tua senha'));
    expect(seg, contains('MED'));
    expect(PrivacidadeSeguranca.respostaBotPrivacidade,
        contains('Ajuda > Política de privacidade'));
    expect(PrivacidadeSeguranca.respostaBotSeguranca,
        contains('Ajuda > Termos de segurança'));
  });
  testWidgets('ajuda mostra privacidade e seguranca', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AjudaTab()));
    await tester.pumpAndSettle();
    expect(find.text('Política de privacidade'), findsWidgets);
    expect(find.text('Termos de segurança'), findsWidgets);
    expect(
        find.textContaining('parceiro autorizado em preparação'), findsWidgets);
    await tester.tap(find.text('Política de privacidade').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Primeiro, a verdade'), findsOneWidget);
  });

  test('tudo num lugar so: em breve honesto, sem promessa nem marca alheia',
      () {
    for (final texto in [
      ConteudoGalaxy.emBreveSeguros,
      ConteudoGalaxy.emBreveInvestimentos,
      ConteudoGalaxy.emBreveEmprestimo,
    ]) {
      expect(texto, contains('em breve'));
      expect(texto, contains('parceiro autorizado'));
      expect(texto, contains('Ainda não está'));
    }
    expect(ConteudoGalaxy.emBreveInvestimentos, contains('não promete ganho'));
    expect(ConteudoGalaxy.emBreveEmprestimo,
        contains('aprovação nunca é garantida'));
    expect(ConteudoGalaxy.orbitaSeguraExplicacao, contains('Órbita Segura'));
    expect(ConteudoGalaxy.orbitaSeguraExplicacao,
        contains('NÃO lê o nome da tua rede'));
    expect(ConteudoGalaxy.celularRoubadoResumo,
        contains('categoriaapk71@gmail.com'));
    expect(ConteudoGalaxy.celularRoubadoResumo, contains('protocolo'));
    expect(ConteudoGalaxy.baixarOficial, contains('loja oficial'));
    expect(ConteudoGalaxy.baixarOficial, contains('APK fora da loja é risco'));
    expect(ConteudoGalaxy.wifiSeguro, contains('nunca salva número de cartão'));
    final tudo = [
      ConteudoGalaxy.emBreveSeguros,
      ConteudoGalaxy.emBreveInvestimentos,
      ConteudoGalaxy.emBreveEmprestimo,
      ConteudoGalaxy.orbitaSeguraExplicacao,
      ConteudoGalaxy.celularRoubadoResumo,
      ConteudoGalaxy.baixarOficial,
      ConteudoGalaxy.wifiSeguro,
      ConteudoGalaxy.notificacoesExplicacao,
    ].join(' ');
    expect(tudo.toLowerCase(), isNot(contains('nubank')));
  });
  test('orbita segura e notificacoes sao preferencia local', () {
    final cache = CacheLocal.instancia;
    cache.orbitaSeguraAtiva = true;
    cache.agoraNoWifiConfiavel = false;
    expect(cache.foraDoWifiConfiavel, isTrue);
    cache.agoraNoWifiConfiavel = true;
    expect(cache.foraDoWifiConfiavel, isFalse);
    cache.orbitaSeguraAtiva = false;
    cache.definirNotificacao('whatsapp', 'transacao', true);
    expect(cache.notificacao('whatsapp', 'transacao'), isTrue);
    cache.definirNotificacao('whatsapp', 'transacao', false);
    expect(cache.notificacao('email', 'seguranca'), isTrue);
  });
  testWidgets('home tem hub tudo num lugar so e ajuda tem guia de roubo',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ShellPage()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Tudo num lugar só'), 400,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Tudo num lugar só'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Seguros'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Investimentos'), findsWidgets);
    expect(find.text('Empréstimo'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('ajuda abre guia celular roubado e orbita segura',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AjudaTab()));
    await tester.pumpAndSettle();
    expect(find.text('Órbita Segura'), findsWidgets);
    expect(find.text('Notificações'), findsWidgets);
    expect(find.text('Celular roubado ou perdido'), findsWidgets);
    expect(find.text('Baixar o app oficial'), findsWidgets);
    await tester.tap(find.text('Celular roubado ou perdido').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Apaga o celular'), findsWidgets);
    expect(find.textContaining('categoriaapk71@gmail.com'), findsWidgets);
  });

  test('seguranca digital: golpes, destaque e bot sem marca alheia', () {
    expect(SegurancaDigital.golpes.length, greaterThanOrEqualTo(18));
    final titulos = SegurancaDigital.golpes.map((g) => g.$1).join(' ');
    for (final t in [
      'Falsa central',
      'Engenharia social',
      'Phishing',
      'Vishing',
      'Smishing',
      'Loja falsa',
      'Comprovante de Pix falso',
      'Pix em dobro',
      'maquininha',
      'Taxa pra liberar',
      'Receita',
      'INSS',
      'clonado',
      'Carteira digital',
      'Carnaval',
    ]) {
      expect(titulos, contains(t), reason: t);
    }
    expect(SegurancaDigital.destaque, contains('NUNCA'));
    expect(SegurancaDigital.destaque, contains('senha'));
    expect(SegurancaDigital.caiuEmGolpe, contains('boletim'));
    expect(SegurancaDigital.caiuEmGolpe, contains('protocolo'));
    expect(SegurancaDigital.dicasOficiais, contains('BC Protege+'));
    expect(SegurancaDigital.dicasOficiais, contains('Celular Seguro'));
    expect(SegurancaDigital.dicasOficiais, contains('gov.br'));
    for (final q in [
      'falsa central ligou pra mim',
      'comprovante de pix falso?',
      'pix em dobro é verdade?',
      'golpe da maquininha',
      'loja falsa',
      'sms com 0800',
      'taxa pra liberar empréstimo',
      'celular clonado',
      'bc protege+',
      'caí num golpe',
    ]) {
      final r = SegurancaDigital.respostaBot(q);
      expect(r, isNotNull, reason: q);
      expect(r, contains('Segurança digital Galaxy'), reason: q);
    }
    final tudo = SegurancaDigital.golpes
        .map((g) => '${g.$1} ${g.$2} ${g.$3} ${g.$4}')
        .join(' ');
    expect(tudo.toLowerCase(), isNot(contains('nubank')));
  });
  testWidgets('ajuda abre central seguranca digital com busca', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AjudaTab()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Segurança digital Galaxy'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Segurança digital Galaxy').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Falsa central: a regra'), findsOneWidget);
    expect(find.textContaining('Buscar golpe'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'maquininha');
    await tester.pumpAndSettle();
    expect(find.text('Golpe da maquininha'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('seu dinheiro: educacao geral honesta e bot', () {
    expect(SeuDinheiro.dicas.length, greaterThanOrEqualTo(8));
    expect(SeuDinheiro.aviso, contains('educação financeira geral'));
    expect(SeuDinheiro.aviso, contains('não promete ganho'));
    final titulos = SeuDinheiro.dicas.map((d) => d.$1).join(' ');
    for (final t in [
      'Reserva de emergência',
      'Hábitos',
      'Criança',
      'Bem-estar',
      'lazer'
    ]) {
      expect(titulos, contains(t), reason: t);
    }
    for (final q in [
      'reserva de emergência',
      'cofrinho',
      'gastar menos',
      'crianças e dinheiro',
      'bem-estar financeiro'
    ]) {
      final r = SeuDinheiro.respostaBot(q);
      expect(r, isNotNull, reason: q);
      expect(r, contains('Seu dinheiro'), reason: q);
    }
  });
  testWidgets('ajuda abre area seu dinheiro', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AjudaTab()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Seu dinheiro'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seu dinheiro').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('educação financeira geral'), findsWidgets);
    expect(find.textContaining('Reserva de emergência'), findsWidgets);
  });

  test('pix aproximacao honesto: nfc, autenticacao, sem promessa', () {
    expect(ConteudoGalaxy.pixAproximacao, contains('NFC'));
    expect(ConteudoGalaxy.pixAproximacao, contains('autenticação'));
    expect(ConteudoGalaxy.pixAproximacao, contains('Nem todo celular'));
    expect(ConteudoGalaxy.pixAproximacao, contains('em preparação'));
    expect(ConteudoGalaxy.pixAproximacao, contains('juros'));
    expect(ConteudoGalaxy.pixAproximacao, contains('nada disso está liberado'));
  });
  testWidgets('pagina pix aproximacao abre e simula', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: PaginaPixAproximacao()));
    await tester.pumpAndSettle();
    expect(find.text('Pix por aproximação'), findsWidgets);
    await tester.scrollUntilVisible(
        find.text('Testar aproximação na maquininha'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testar aproximação na maquininha'));
    await tester.pumpAndSettle();
    expect(find.textContaining('autenticação'), findsWidgets);
    await tester.tap(find.text('Autenticar e pagar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pix por aproximação de'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('modalidades pix honestas, credito so em preparacao', () {
    expect(PixModalidades.modalidades.length, 5);
    final tudo = PixModalidades.modalidades
        .map((m) => '${m.$1} ${m.$2} ${m.$3}')
        .join(' ');
    for (final t in [
      'tradicional',
      'aproximação',
      'agendado',
      'automático',
      'crédito'
    ]) {
      expect(tudo, contains(t), reason: t);
    }
    expect(tudo, contains('em preparação com parceiro autorizado'));
    expect(tudo, contains('sem promessa de limite'));
    expect(PixModalidades.respostaBot('pix agendado'), isNotNull);
    expect(PixModalidades.respostaBot('pix automático'), isNotNull);
    expect(PixModalidades.respostaBot('modalidades do pix'), isNotNull);
  });
  testWidgets('pagina modalidades agenda e autoriza simulado', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: PaginaPixModalidades()));
    await tester.pumpAndSettle();
    expect(find.text('Quando usar cada Pix'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Agendar Pix'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agendar Pix'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lembrete de saldo'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('conhecer galaxy honesto, sem prova social inventada', () {
    expect(ConhecerGalaxy.hero, contains('Teu dinheiro, tua órbita'));
    expect(ConhecerGalaxy.hero, contains('protótipo simulado'));
    expect(ConhecerGalaxy.provaSocial, contains('não'));
    expect(ConhecerGalaxy.provaSocial, contains('inventar'));
    expect(ConhecerGalaxy.cartao, contains('Nebulosa'));
    expect(ConhecerGalaxy.cartao, contains('Eclipse'));
    expect(ConhecerGalaxy.cartao, contains('Órbita'));
    expect(ConhecerGalaxy.canais, contains('Libras'));
    expect(ConhecerGalaxy.canais, contains('em preparação'));
    expect(ConhecerGalaxy.respostaBot('tem conta pra mei?'), isNotNull);
    expect(ConhecerGalaxy.respostaBot('atendimento em libras'), isNotNull);
    expect(ConhecerGalaxy.respostaBot('canais de atendimento'), isNotNull);
    final tudo = '${ConhecerGalaxy.hero} ${ConhecerGalaxy.cartao} '
        '${ConhecerGalaxy.canais} ${ConhecerGalaxy.provaSocial}';
    expect(tudo.toLowerCase(), isNot(contains('milhões de clientes')));
  });
  testWidgets('pagina conhecer galaxy abre', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: PaginaConhecerGalaxy()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Teu dinheiro, tua órbita'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Novidades Galaxy'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Novidades Galaxy'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('sobre galaxy honesto, sem numero inventado', () {
    expect(SobreGalaxy.missao, contains('trabalhador'));
    expect(SobreGalaxy.quemSomos, contains('Kleyson'));
    expect(SobreGalaxy.quemSomos, contains('31/12/2026'));
    expect(SobreGalaxy.quemSomos, contains('Rio de Janeiro'));
    expect(SobreGalaxy.faseAtual, contains('parceiro autorizado'));
    expect(SobreGalaxy.faseAtual, contains('sem banco licenciado'));
    expect(SobreGalaxy.respostaBot('sobre a galaxy pay'), isNotNull);
    expect(SobreGalaxy.respostaBot('quem criou?'), isNotNull);
    expect(SobreGalaxy.respostaBot('qual a missão?'), isNotNull);
  });
  testWidgets('botao sobre na inicial abre pagina sobre', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ShellPage()));
    await tester.pumpAndSettle();
    expect(find.text('Galaxy'), findsWidgets);
    await tester.tap(find.text('Galaxy').first);
    await tester.pumpAndSettle();
    expect(find.text('Central de Proteção'), findsWidgets);
    expect(find.text('Roubaram meu celular'), findsWidgets);
    expect(find.text('Denunciar golpe'), findsWidgets);
    await tester.tap(find.text('Sobre').first);
    await tester.pumpAndSettle();
    expect(find.text('Sobre a Galaxy Pay'), findsWidgets);
    expect(find.textContaining('Nossa missão'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('central protecao honesta, sem selo reivindicado', () {
    expect(CentralProtecao.compromisso, contains('não é selo'));
    expect(CentralProtecao.compromisso, contains('meta futura'));
    final tudo =
        CentralProtecao.ajudaSeguranca.map((e) => '${e.$1} ${e.$2}').join(' ');
    for (final t in [
      '24 a 48',
      'imediato',
      'não reage',
      'Compra negada',
      'Permissões',
      'Lista de confiança'
    ]) {
      expect(tudo, contains(t), reason: t);
    }
    expect(CentralProtecao.respostaBot('central de proteção'), isNotNull);
    expect(CentralProtecao.respostaBot('roubaram meu celular'), isNotNull);
    expect(CentralProtecao.respostaBot('quero denunciar'), isNotNull);
    expect(CentralProtecao.respostaBot('compra negada'), isNotNull);
  });
  testWidgets('denunciar golpe gera protocolo sem dado sensivel',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: PaginaDenunciarGolpe()));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField).first, 'Ligaram fingindo ser do banco');
    await tester.tap(find.text('Registrar denúncia'));
    await tester.pumpAndSettle();
    expect(find.textContaining('GALAXY-DEN-'), findsOneWidget);
  });

  test('cartao detalhe honesto pre-pago sem promessa', () {
    expect(CartaoDetalhe.analise, contains('10 minutos'));
    expect(CartaoDetalhe.analise, contains('aprovação nunca é garantida'));
    expect(CartaoDetalhe.analise, contains('nenhum documento ou selfie'));
    expect(CartaoDetalhe.limite, contains('R\$ 100'));
    expect(CartaoDetalhe.galaxyCoin, contains('sem expirar'));
    expect(CartaoDetalhe.emPreparacao, contains('Google Pay'));
    expect(CartaoDetalhe.emPreparacao, contains('juros'));
    expect(CartaoDetalhe.respostaBot('tem google pay?'), isNotNull);
    expect(CartaoDetalhe.respostaBot('galaxy coin'), isNotNull);
    expect(CartaoDetalhe.respostaBot('abrir ticket'), isNotNull);
  });
  testWidgets('cartao detalhe abre ticket simulado', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: PaginaCartaoDetalhe()));
    await tester.pumpAndSettle();
    expect(find.text('Cartão Galaxy em detalhe'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Abrir ticket'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir ticket'));
    await tester.pumpAndSettle();
    expect(find.textContaining('GALAXY-TKT-'), findsOneWidget);
  });

  test('comprovante pix origem destino cpf mascarado', () {
    conta.nome = 'Kleyson Silva';
    conta.cpfTeste = '12345678901';
    final saldoAntes = conta.saldoSimulado;
    expect(conta.pixSimulado(10, destino: '98765432100'), isTrue);
    final mov = conta.movimentos.first;
    expect(conta.saldoSimulado, saldoAntes - 10);
    expect(mov.pagadorNome, 'Kleyson Silva');
    expect(mov.pagadorDoc, '***.456.789-**');
    expect(mov.destinatarioDoc, '***.654.321-**');
    expect(mov.chave, '***.654.321-**');
    expect(mov.textoComprovante, contains('ID da transação: ${mov.id}'));
    expect(mov.textoComprovante, isNot(contains('12345678901')));
    expect(mov.textoComprovante, isNot(contains('98765432100')));
  });

  test('autodetectacao pix tipos validacao e diretorio ficticio', () {
    final cpf = detectarChavePix('111.444.777-35');
    expect(cpf.tipo, 'CPF');
    expect(cpf.valida, isTrue);
    expect(cpf.destinatario?.nome, 'Maria Exemplo');
    expect(cpf.destinatario?.docMascarado, '***.444.777-**');

    final cnpj = detectarChavePix('11.222.333/0001-81');
    expect(cnpj.tipo, 'CNPJ');
    expect(cnpj.valida, isTrue);
    expect(cnpj.destinatario?.nome, 'Loja Exemplo LTDA');

    final email = detectarChavePix('Maria.Exemplo@Teste.com');
    expect(email.tipo, 'E-mail');
    expect(email.conhecida, isTrue);

    final tel = detectarChavePix('+55 (21) 99999-0000');
    expect(tel.tipo, 'Telefone');
    expect(tel.valida, isTrue);
    expect(tel.destinatario?.nome, 'João Exemplo');

    final aleatoria = detectarChavePix('123e4567-e89b-12d3-a456-426614174000');
    expect(aleatoria.tipo, 'Aleatória');
    expect(aleatoria.destinatario?.nome, 'Ana Exemplo');

    // Inválidas: dígito verificador errado / formato quebrado.
    expect(detectarChavePix('111.444.777-36').valida, isFalse);
    expect(detectarChavePix('11.222.333/0001-82').valida, isFalse);
    expect(detectarChavePix('sem-arroba.com').valida, isFalse);
    expect(detectarChavePix('123').valida, isFalse);
    expect(detectarChavePix('').valida, isFalse);

    // Válida mas desconhecida: não inventa destinatário.
    final desconhecida = detectarChavePix('outra.pessoa@teste.com');
    expect(desconhecida.valida, isTrue);
    expect(desconhecida.conhecida, isFalse);
    expect(desconhecida.destinatario, isNull);
  });

  test('pix detectado e manual caem no comprovante', () {
    expect(conta.pixSimulado(5, destino: 'maria.exemplo@teste.com'), isTrue);
    var mov = conta.movimentos.first;
    expect(mov.destinatarioNome, 'Maria Exemplo');
    expect(mov.destinatarioDoc, '***.444.777-**');
    expect(mov.destinatarioInst, contains('Banco Exemplo'));
    expect(mov.textoComprovante, contains('Maria Exemplo'));
    expect(mov.textoComprovante, isNot(contains('maria.exemplo@teste.com')));

    expect(
        conta.pixSimulado(5,
            destino: 'outra.pessoa@teste.com',
            destinatarioNomeManual: 'Pessoa Conferida',
            destinatarioInstManual: 'Banco Conferido'),
        isTrue);
    mov = conta.movimentos.first;
    expect(mov.destinatarioNome, 'Pessoa Conferida');
    expect(mov.destinatarioInst, 'Banco Conferido');
  });
}
