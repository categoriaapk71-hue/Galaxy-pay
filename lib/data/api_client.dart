// Data: camada HTTP/JSON preparada (flutter-handling-http-and-json).
// Hoje o único uso real é o ViaCEP (público, sem dado pessoal).
// A API do Galaxy Pay NÃO existe ainda: conta/Pix/cartão esperam a
// instituição parceira autorizada. Nenhum endpoint foi inventado aqui
// e nenhum dado do usuário é enviado pra servidor nenhum.
import 'dart:convert';
import 'dart:io';

class ApiException implements Exception {
  ApiException(this.mensagem, {this.statusCode});
  final String mensagem;
  final int? statusCode;
  @override
  String toString() => 'ApiException($statusCode): $mensagem';
}

class ApiClient {
  ApiClient({this.timeout = const Duration(seconds: 8)});
  final Duration timeout;

  /// GET JSON com HTTPS obrigatório, timeout, status conferido e
  /// uma nova tentativa só em falha de rede (GET é seguro repetir).
  Future<Map<String, dynamic>> getJson(Uri uri) async {
    if (uri.scheme != 'https') {
      throw ApiException('Só HTTPS é permitido.');
    }
    Object? ultimoErro;
    for (var tentativa = 0; tentativa < 2; tentativa++) {
      final client = HttpClient()..connectionTimeout = timeout;
      try {
        final req = await client.getUrl(uri).timeout(timeout);
        req.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final resp = await req.close().timeout(timeout);
        final corpo =
            await resp.transform(utf8.decoder).join().timeout(timeout);
        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          throw ApiException('Servidor respondeu ${resp.statusCode}.',
              statusCode: resp.statusCode);
        }
        final dados = jsonDecode(corpo);
        if (dados is! Map<String, dynamic>) {
          throw ApiException('Resposta inesperada do servidor.');
        }
        return dados;
      } on ApiException {
        rethrow;
      } catch (e) {
        ultimoErro = e;
        if (tentativa == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 600));
        }
      } finally {
        client.close(force: true);
      }
    }
    throw ApiException('Sem conexão com o servidor. ($ultimoErro)');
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
