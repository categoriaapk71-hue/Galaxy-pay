// Data: cache leve/offline (flutter-caching-data).
// Só dados não sensíveis do teste: resultado de CEP e estilo do cartão.
// NUNCA senha, CPF ou token. Cache pequeno com despejo (Moto E13, 2 GB).
import 'dart:convert';
import 'dart:io';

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

  /// Fotografa a conta simulada pra salvar junto do cache.
  void capturarContaSimulada(Conta c) {
    transacoesSimuladas =
        c.movimentos.take(100).map(Transaction.new).toList();
    saldoSimuladoSalvo = c.saldoSimulado;
    cofrinhoSalvo = c.cofrinho;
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

  File get _arquivo =>
      File('${Directory.systemTemp.path}/galaxy_pay_cache.json');

  Future<void> carregar() async {
    try {
      if (!await _arquivo.exists()) return;
      final dados =
          jsonDecode(await _arquivo.readAsString()) as Map<String, dynamic>;
      final ceps = dados['cep'];
      if (ceps is Map<String, dynamic>) cep.carregarJson(ceps);
      final estilo = dados['estiloCartao'];
      if (estilo is String) estiloCartao = estilo;
      final desb = dados['desbloqueio'];
      if (desb is String) desbloqueio = desb;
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
        limitePixForaDeCasa =
            (dados['limitePixForaDeCasa'] as num).toDouble();
      }
      if (dados['tetoBoletoForaDeCasa'] is num) {
        tetoBoletoForaDeCasa =
            (dados['tetoBoletoForaDeCasa'] as num).toDouble();
      }
      if (dados['limitePixAproximacao'] is num) {
        limitePixAproximacao =
            (dados['limitePixAproximacao'] as num).toDouble();
      }
      if (dados['pixAgendados'] is List) {
        pixAgendados = (dados['pixAgendados'] as List)
            .whereType<String>()
            .toList();
      }
      if (dados['pixAutomaticos'] is List) {
        pixAutomaticos = (dados['pixAutomaticos'] as List)
            .whereType<String>()
            .toList();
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
        saldoSimuladoSalvo =
            (dados['saldoSimuladoSalvo'] as num).toDouble();
      }
      if (dados['cofrinhoSalvo'] is num) {
        cofrinhoSalvo = (dados['cofrinhoSalvo'] as num).toDouble();
      }
      final notif = dados['notificacoes'];
      if (notif is Map<String, dynamic>) {
        notif.forEach((k, v) {
          if (v is bool && _notificacoes.containsKey(k)) {
            _notificacoes[k] = v;
          }
        });
      }
    } catch (_) {
      // Cache corrompido não pode travar o app: começa vazio.
    }
  }

  Future<void> salvar() async {
    try {
      await _arquivo.writeAsString(jsonEncode({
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
        'notificacoes': _notificacoes,
      }));
    } catch (_) {
      // Sem cache o app continua funcionando online.
    }
  }
}
