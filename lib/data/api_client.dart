// Data: camada HTTP/JSON preparada (flutter-handling-http-and-json).
// Hoje o único uso real é o ViaCEP (público, sem dado pessoal).
// A API do Galaxy Pay NÃO existe ainda: conta/Pix/cartão esperam a
// instituição parceira autorizada. Nenhum endpoint foi inventado aqui
// e nenhum dado do usuário é enviado pra servidor nenhum.
//
// Regras Galaxy Pay (v1.0.1):
// - Timeout em TODA chamada: nenhuma espera para sempre; passou do
//   prazo, desiste e responde em modo degradado (ApiException.degradado).
// - Repetir automaticamente SÓ consulta segura (GET de leitura).
// - Pix/pagamento NUNCA repetir sem chave de idempotência; com chave,
//   a retentativa usa a MESMA chave.
// - Segredo NUNCA no APK: chave de parceiro fica só no cofre do
//   servidor; o app só fala com o servidor Galaxy Pay.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/seguranca_app.dart';

class ApiException implements Exception {
  ApiException(this.mensagem, {this.statusCode, this.degradado = false});
  final String mensagem;
  final int? statusCode;

  /// true quando desistiu por timeout/rede: app mostra modo degradado
  /// em vez de travar esperando.
  final bool degradado;
  @override
  String toString() => 'ApiException($statusCode): $mensagem';
}

class ApiClient {
  ApiClient({this.timeout = const Duration(seconds: 15)});
  final Duration timeout;

  static const _esperasRetry = [
    Duration(seconds: 1),
    Duration(seconds: 3),
  ];

  void _exigirHttps(Uri uri) {
    if (uri.scheme != 'https') {
      throw ApiException('Só HTTPS é permitido.');
    }
  }

  Future<Map<String, dynamic>> _umaChamada(
      Uri uri, String metodo, Map<String, dynamic>? corpoJson,
      {String? chaveIdempotencia}) async {
    final client = HttpClient()..connectionTimeout = timeout;
    // Certificate pinning preparado (core/seguranca_app.dart): sem
    // pin configurado, certificado inválido é recusado sempre (TLS
    // normal do sistema). Com pin pro host, este callback só aceita
    // o certificado fixado quando a cadeia falha. A trava completa
    // contra proxy com CA instalada no aparelho é montar o
    // HttpClient com SecurityContext só com o certificado do
    // servidor Galaxy Pay — entra junto com o servidor real, que
    // ainda não existe; nenhum fingerprint foi inventado.
    client.badCertificateCallback = (cert, host, port) {
      if (!ConfigSeguranca.pinningAtivado) return false;
      final sha1 = cert.sha1
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      return certificadoAceito(host, sha1);
    };
    try {
      final req = metodo == 'GET'
          ? await client.getUrl(uri).timeout(timeout)
          : await client.postUrl(uri).timeout(timeout);
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (chaveIdempotencia != null) {
        req.headers.set('Idempotency-Key', chaveIdempotencia);
      }
      if (corpoJson != null) {
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(corpoJson));
      }
      final resp = await req.close().timeout(timeout);
      final corpo =
          await resp.transform(utf8.decoder).join().timeout(timeout);
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw ApiException('Servidor respondeu ${resp.statusCode}.',
            statusCode: resp.statusCode);
      }
      final dados = corpo.isEmpty ? <String, dynamic>{} : jsonDecode(corpo);
      if (dados is! Map<String, dynamic>) {
        throw ApiException('Resposta inesperada do servidor.');
      }
      return dados;
    } finally {
      client.close(force: true);
    }
  }

  bool _repetivel(Object e) =>
      e is TimeoutException ||
      e is SocketException ||
      (e is ApiException && (e.statusCode ?? 0) >= 500);

  /// GET JSON: consulta segura, pode repetir (timeout em toda tentativa).
  Future<Map<String, dynamic>> getJson(Uri uri) async {
    _exigirHttps(uri);
    Object? ultimoErro;
    for (var tentativa = 0; tentativa <= _esperasRetry.length; tentativa++) {
      try {
        return await _umaChamada(uri, 'GET', null);
      } catch (e) {
        ultimoErro = e;
        if (!_repetivel(e) || tentativa == _esperasRetry.length) break;
        await Future<void>.delayed(_esperasRetry[tentativa]);
      }
    }
    throw ApiException(
        'Sem conexão com o servidor — modo degradado. ($ultimoErro)',
        degradado: true);
  }

  /// POST de pagamento/Pix: exige chave de idempotência. Sem chave,
  /// nem chama. Com chave, retry só com a MESMA chave.
  Future<Map<String, dynamic>> postPagamentoJson(
      Uri uri, Map<String, dynamic> corpo,
      {required String chaveIdempotencia}) async {
    _exigirHttps(uri);
    if (chaveIdempotencia.trim().isEmpty) {
      throw ApiException(
          'Pagamento sem chave de idempotência não é enviado nem repetido.');
    }
    Object? ultimoErro;
    for (var tentativa = 0; tentativa <= _esperasRetry.length; tentativa++) {
      try {
        return await _umaChamada(uri, 'POST', corpo,
            chaveIdempotencia: chaveIdempotencia);
      } catch (e) {
        ultimoErro = e;
        if (!_repetivel(e) || tentativa == _esperasRetry.length) break;
        await Future<void>.delayed(_esperasRetry[tentativa]);
      }
    }
    throw ApiException(
        'Pagamento não confirmado — modo degradado, conferir antes de '
        'tentar de novo com a mesma chave. ($ultimoErro)',
        degradado: true);
  }
}

class EnderecoCep {
  const EnderecoCep(
      {required this.logradouro,
      required this.bairro,
      required this.cidade,
      required this.uf});
  final String logradouro;
  final String bairro;
  final String cidade;
  final String uf;

  factory EnderecoCep.fromJson(Map<String, dynamic> json) => EnderecoCep(
        logradouro: '${json['logradouro'] ?? ''}'.trim(),
        bairro: '${json['bairro'] ?? ''}'.trim(),
        cidade: '${json['localidade'] ?? ''}'.trim(),
        uf: '${json['uf'] ?? ''}'.trim(),
      );

  String get resumo {
    final partes = [logradouro, bairro].where((e) => e.isNotEmpty).join(', ');
    final cidadeUf = uf.isEmpty ? cidade : '$cidade/$uf';
    return partes.isEmpty ? cidadeUf : '$partes — $cidadeUf';
  }
}

/// Exemplo real da camada: ViaCEP público. Só o CEP digitado vai na URL.
class ViaCepService {
  ViaCepService([ApiClient? client]) : _client = client ?? ApiClient();
  final ApiClient _client;

  Future<EnderecoCep?> buscar(String cepDigitos) async {
    final dados = await _client
        .getJson(Uri.https('viacep.com.br', '/ws/$cepDigitos/json/'));
    if (dados['erro'] != null) return null;
    return EnderecoCep.fromJson(dados);
  }
}
