// Data: banco local seguro/offline (Passo 5).
// Guarda cache da home (SDUI), saldo e extrato recentes cifrados
// com AES-256-GCM no Android: a chave é gerada no aparelho e fica
// no Android Keystore (cofre seguro), nunca escrita no código e
// nunca vista pelo Dart (canal 'br.galaxypay.galaxy_pay/cofre', MainActivity).
// Sem internet o app abre do cache; operação local marca
// pendenteSincronizacao e sincroniza quando a rede voltar.
// NUNCA senha, CPF completo ou token. Cache pequeno (Moto E13).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../model/modelos_home.dart';
import 'conta.dart';

class CacheCep {
  CacheCep({this.maximo = 20});
  final int maximo;
  final _itens = <String, String>{}; // ordem de inserção = mais antigo primeiro

  String? buscar(String cep) {
    final valor = _itens.remove(cep);
    if (valor == null) return null;
    _itens[cep] = valor; // vira o mais recente
    return valor;
  }

  void guardar(String cep, String endereco) {
    _itens.remove(cep);
    _itens[cep] = endereco;
    while (_itens.length > maximo) {
      _itens.remove(_itens.keys.first);
    }
  }

  Map<String, String> paraJson() => Map.of(_itens);

  void carregarJson(Map<String, dynamic> json) {
    _itens.clear();
    json.forEach((k, v) {
      if (v is String) guardar(k, v);
    });
  }
}

class CacheLocal {
  CacheLocal._();
  static final instancia = CacheLocal._();

  final cep = CacheCep();
  String estiloCartao = '';
  // Preferência de desbloqueio: '', 'biometria', 'senha_aparelho', 'nenhum'.
  // Só a escolha, nunca biometria nem senha do aparelho.
  String desbloqueio = '';

  // Órbita Segura: preferência local, SEM coletar nome real
  // de rede Wi-Fi (SSID). Só a escolha do cliente neste aparelho.
  bool orbitaSeguraAtiva = false;
  bool wifiCasaConfiavel = false;
  bool agoraNoWifiConfiavel = true;
  double limitePixForaDeCasa = 200;
  double tetoBoletoForaDeCasa = 500;
  // Limite por transação do Pix por aproximação.
  double limitePixAproximacao = 500;

  // Pix agendado/automático SIMULADOS, só neste aparelho, dados
  // fictícios no formato 'valor|quando|recorrencia|destino'.
  List<String> pixAgendados = [];
  List<String> pixAutomaticos = [];

  // Persistência local das movimentações SIMULADAS (equivalente
  // leve do Room neste protótipo): só neste aparelho, teto de 100,
  // campos já mascarados. Nunca senha, CPF completo ou token.
  List<Transaction> transacoesSimuladas = [];
  double? saldoSimuladoSalvo;
  double? cofrinhoSalvo;

  // Cache da tela inicial (JSON SDUI do servidor) pra abrir
  // offline do último layout recebido; vazio = usa o local.
  String homeSduiJsonCache = '';
  String cacheAtualizadoEm = '';
  bool pendenteSincronizacao = false;
  String ultimaSincronizacao = '';

  void guardarHomeSdui(String json) {
    if (json.trim().isEmpty) return;
    homeSduiJsonCache = json;
    cacheAtualizadoEm = DateTime.now().toIso8601String();
  }

  void confirmarSincronizacao() {
    pendenteSincronizacao = false;
    ultimaSincronizacao = DateTime.now().toIso8601String();
  }

  /// Sincroniza quando a internet voltar: [buscarHome] busca o
  /// JSON novo no servidor (null/erro = segue offline, cache fica
  /// e a pendência continua). Sucesso atualiza home e limpa a fila.
  Future<bool> sincronizarSeOnline(
      Future<String?> Function() buscarHome) async {
    try {
      final json = await buscarHome();
      if (json == null || json.trim().isEmpty) return false;
      guardarHomeSdui(json);
      confirmarSincronizacao();
      await salvar();
      return true;
    } catch (_) {
      pendenteSincronizacao = true;
      return false;
    }
  }

  /// Fotografa a conta simulada pra salvar junto do cache.
  void capturarContaSimulada(Conta c) {
    transacoesSimuladas =
        c.movimentos.take(100).map(Transaction.new).toList();
    saldoSimuladoSalvo = c.saldoSimulado;
    cofrinhoSalvo = c.cofrinho;
    cacheAtualizadoEm = DateTime.now().toIso8601String();
    // Mudou local: sincroniza com o servidor quando houver rede.
    pendenteSincronizacao = true;
  }

  /// Devolve as movimentações salvas pra conta, se houver.
  void restaurarContaSimulada(Conta c) {
    c.restaurarSimulado(
      movimentosSalvos:
          transacoesSimuladas.map((t) => t.movimento).toList(),
      saldoSalvo: saldoSimuladoSalvo,
      cofrinhoSalvo: cofrinhoSalvo,
    );
  }

  /// True quando a regra de limite menor deve valer na simulação.
  bool get foraDoWifiConfiavel => orbitaSeguraAtiva && !agoraNoWifiConfiavel;

  // Preferências de notificação por canal x tipo, só neste aparelho.
  // Nenhum aviso real é enviado no protótipo.
  final Map<String, bool> _notificacoes = {
    'app:transacao': true,
    'app:compra_cartao': true,
    'app:seguranca': true,
    'whatsapp:transacao': false,
    'whatsapp:compra_cartao': false,
    'whatsapp:seguranca': true,
    'email:transacao': false,
    'email:compra_cartao': false,
    'email:seguranca': true,
  };
  bool notificacao(String canal, String tipo) =>
      _notificacoes['$canal:$tipo'] ?? false;
  void definirNotificacao(String canal, String tipo, bool ligado) =>
      _notificacoes['$canal:$tipo'] = ligado;

  static const _cofre = MethodChannel('br.galaxypay.galaxy_pay/cofre');

  /// Só pros testes/desktop sem Android Keystore: permite o
  /// arquivo temporário antigo. No aparelho fica sempre false e
  /// nada é gravado em texto puro.
  bool permitirFallbackSemCofre = false;

  File get _arquivoLegado =>
      File('${Directory.systemTemp.path}/galaxy_pay_cache.json');

  Map<String, dynamic> paraJson() => {
        'cep': cep.paraJson(),
        'estiloCartao': estiloCartao,
        'desbloqueio': desbloqueio,
        'orbitaSeguraAtiva': orbitaSeguraAtiva,
        'wifiCasaConfiavel': wifiCasaConfiavel,
        'agoraNoWifiConfiavel': agoraNoWifiConfiavel,
        'limitePixForaDeCasa': limitePixForaDeCasa,
        'tetoBoletoForaDeCasa': tetoBoletoForaDeCasa,
        'limitePixAproximacao': limitePixAproximacao,
        'pixAgendados': pixAgendados,
        'pixAutomaticos': pixAutomaticos,
        'transacoesSimuladas':
            transacoesSimuladas.map((t) => t.paraJson()).toList(),
        'saldoSimuladoSalvo': saldoSimuladoSalvo,
        'cofrinhoSalvo': cofrinhoSalvo,
        'homeSduiJsonCache': homeSduiJsonCache,
        'cacheAtualizadoEm': cacheAtualizadoEm,
        'pendenteSincronizacao': pendenteSincronizacao,
        'ultimaSincronizacao': ultimaSincronizacao,
        'notificacoes': _notificacoes,
      };

  void _aplicarJson(Map<String, dynamic> dados) {
    final ceps = dados['cep'];
    if (ceps is Map<String, dynamic>) cep.carregarJson(ceps);
    if (dados['estiloCartao'] is String) {
      estiloCartao = dados['estiloCartao'] as String;
    }
    if (dados['desbloqueio'] is String) {
      desbloqueio = dados['desbloqueio'] as String;
    }
    if (dados['orbitaSeguraAtiva'] is bool) {
      orbitaSeguraAtiva = dados['orbitaSeguraAtiva'] as bool;
    }
    if (dados['wifiCasaConfiavel'] is bool) {
      wifiCasaConfiavel = dados['wifiCasaConfiavel'] as bool;
    }
    if (dados['agoraNoWifiConfiavel'] is bool) {
      agoraNoWifiConfiavel = dados['agoraNoWifiConfiavel'] as bool;
    }
    if (dados['limitePixForaDeCasa'] is num) {
      limitePixForaDeCasa = (dados['limitePixForaDeCasa'] as num).toDouble();
    }
    if (dados['tetoBoletoForaDeCasa'] is num) {
      tetoBoletoForaDeCasa = (dados['tetoBoletoForaDeCasa'] as num).toDouble();
    }
    if (dados['limitePixAproximacao'] is num) {
      limitePixAproximacao = (dados['limitePixAproximacao'] as num).toDouble();
    }
    if (dados['pixAgendados'] is List) {
      pixAgendados =
          (dados['pixAgendados'] as List).whereType<String>().toList();
    }
    if (dados['pixAutomaticos'] is List) {
      pixAutomaticos =
          (dados['pixAutomaticos'] as List).whereType<String>().toList();
    }
    final transacoes = dados['transacoesSimuladas'];
    if (transacoes is List) {
      transacoesSimuladas = transacoes
          .whereType<Map<String, dynamic>>()
          .map(Transaction.deJson)
          .take(100)
          .toList();
    }
    if (dados['saldoSimuladoSalvo'] is num) {
      saldoSimuladoSalvo = (dados['saldoSimuladoSalvo'] as num).toDouble();
    }
    if (dados['cofrinhoSalvo'] is num) {
      cofrinhoSalvo = (dados['cofrinhoSalvo'] as num).toDouble();
    }
    if (dados['homeSduiJsonCache'] is String) {
      homeSduiJsonCache = dados['homeSduiJsonCache'] as String;
    }
    if (dados['cacheAtualizadoEm'] is String) {
      cacheAtualizadoEm = dados['cacheAtualizadoEm'] as String;
    }
    if (dados['pendenteSincronizacao'] is bool) {
      pendenteSincronizacao = dados['pendenteSincronizacao'] as bool;
    }
    if (dados['ultimaSincronizacao'] is String) {
      ultimaSincronizacao = dados['ultimaSincronizacao'] as String;
    }
    final notif = dados['notificacoes'];
    if (notif is Map<String, dynamic>) {
      notif.forEach((k, v) {
        if (v is bool && _notificacoes.containsKey(k)) {
          _notificacoes[k] = v;
        }
      });
    }
  }

  Future<void> carregar() async {
    try {
      // 1) Cofre cifrado (Android Keystore) é a fonte oficial.
      final cifrado = await _cofre.invokeMethod<String>('ler', {'chave': 'cache'});
      if (cifrado != null && cifrado.isNotEmpty) {
        _aplicarJson(jsonDecode(cifrado) as Map<String, dynamic>);
        return;
      }
      // 2) Migração única do cache antigo em texto puro: lê,
      // grava cifrado e apaga o arquivo antigo.
      if (await _arquivoLegado.exists()) {
        final dados = jsonDecode(await _arquivoLegado.readAsString())
            as Map<String, dynamic>;
        _aplicarJson(dados);
        if (await salvar()) await _arquivoLegado.delete();
      }
    } on MissingPluginException {
      // Teste/desktop sem cofre: só lê o legado se permitido.
      if (!permitirFallbackSemCofre) return;
      try {
        if (!await _arquivoLegado.exists()) return;
        _aplicarJson(jsonDecode(await _arquivoLegado.readAsString())
            as Map<String, dynamic>);
      } catch (_) {}
    } catch (_) {
      // Cache corrompido não pode travar o app: começa vazio.
    }
  }

  /// Grava cifrado no cofre. Devolve false se o cofre não existe
  /// (teste) e o fallback não foi permitido — nada em texto puro.
  Future<bool> salvar() async {
    final texto = jsonEncode(paraJson());
    try {
      final ok = await _cofre.invokeMethod<bool>('gravar', {'chave': 'cache', 'valor': texto});
      return ok ?? false;
    } on MissingPluginException {
      if (!permitirFallbackSemCofre) return false;
      try {
        await _arquivoLegado.writeAsString(texto);
        return true;
      } catch (_) {
        return false;
      }
    } catch (_) {
      return false;
    }
  }

  Future<void> apagar() async {
    try {
      await _cofre.invokeMethod<bool>('apagar', {'chave': 'cache'});
    } catch (_) {}
    try {
      if (await _arquivoLegado.exists()) await _arquivoLegado.delete();
    } catch (_) {}
  }
}
