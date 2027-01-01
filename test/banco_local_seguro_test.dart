// Passo 5: banco local seguro/offline.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/data/cache_local.dart';
import 'package:galaxy_pay/data/conta.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const canal = MethodChannel('br.galaxypay.galaxy_pay/cofre');
  String? guardado;

  setUp(() {
    guardado = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (chamada) async {
      if (chamada.method == 'gravar') {
        guardado = (chamada.arguments as Map)['valor'] as String;
        return true;
      }
      if (chamada.method == 'ler') return guardado;
      if (chamada.method == 'apagar') {
        guardado = null;
        return true;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, null);
  });

  test('salva e lê pelo cofre: home, saldo, extrato e pendência',
      () async {
    final cache = CacheLocal.instancia;
    cache.guardarHomeSdui('{"versao":2,"secoes":[]}');
    final conta = Conta()..saldoSimulado = 321.0;
    cache.capturarContaSimulada(conta);
    expect(cache.pendenteSincronizacao, isTrue);
    expect(await cache.salvar(), isTrue);
    expect(guardado, contains('homeSduiJsonCache'));
    expect(guardado, isNot(contains('senha')));
    // Simula reabrir offline: limpa e lê do cofre.
    cache.homeSduiJsonCache = '';
    cache.saldoSimuladoSalvo = null;
    await cache.carregar();
    expect(cache.homeSduiJsonCache, contains('"versao":2'));
    expect(cache.saldoSimuladoSalvo, 321.0);
    expect(cache.pendenteSincronizacao, isTrue);
  });

  test('sincroniza quando internet volta e mantém fila offline',
      () async {
    final cache = CacheLocal.instancia;
    cache.pendenteSincronizacao = true;
    final offline =
        await cache.sincronizarSeOnline(() async => throw Exception('sem rede'));
    expect(offline, isFalse);
    expect(cache.pendenteSincronizacao, isTrue);
    final online = await cache
        .sincronizarSeOnline(() async => '{"versao":3,"secoes":[]}');
    expect(online, isTrue);
    expect(cache.pendenteSincronizacao, isFalse);
    expect(cache.homeSduiJsonCache, contains('"versao":3'));
    expect(cache.ultimaSincronizacao, isNotEmpty);
  });
}
