// Data: cache leve/offline (flutter-caching-data).
// Só dados não sensíveis do teste: resultado de CEP e estilo do cartão.
// NUNCA senha, CPF ou token. Cache pequeno com despejo (Moto E13, 2 GB).
import 'dart:convert';
import 'dart:io';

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
    } catch (_) {
      // Cache corrompido não pode travar o app: começa vazio.
    }
  }

  Future<void> salvar() async {
    try {
      await _arquivo.writeAsString(jsonEncode({
        'cep': cep.paraJson(),
        'estiloCartao': estiloCartao,
      }));
    } catch (_) {
      // Sem cache o app continua funcionando online.
    }
  }
}
