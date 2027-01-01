// Server-Driven UI (SDUI) simulado: no produto real, o servidor
// Galaxy Pay manda um JSON dizendo quais seções a home mostra, em
// que ordem, com que texto e qual ação cada botão chama — troca a
// home sem publicar APK novo. Nesta versão o JSON é local (abaixo),
// no mesmo formato que o servidor vai mandar.
//
// Blindagem: o JSON só escolhe entre componentes e ações que o app
// já conhece (whitelist das features). Tipo desconhecido ou ação
// fora da lista é ignorado, texto tem teto de tamanho e nada aqui
// vira código executável. JSON quebrado = home padrão, sem travar.
import 'dart:convert';

import '../features/registro_features.dart';

class SduiAcao {
  const SduiAcao({required this.id, required this.rotulo});
  final String id;
  final String rotulo;
}

class SduiSecao {
  const SduiSecao({
    required this.tipo,
    required this.titulo,
    required this.texto,
    required this.acoes,
  });

  /// 'banner' ou 'atalhos' (únicos tipos que o app sabe desenhar).
  final String tipo;
  final String titulo;
  final String texto;
  final List<SduiAcao> acoes;
}

const _tiposConhecidos = {'banner', 'atalhos'};

String _texto(Object? v, int teto) {
  final t = v is String ? v.trim() : '';
  return t.length > teto ? t.substring(0, teto) : t;
}

/// Lê o JSON do servidor (ou o local simulado) e devolve só seções
/// válidas e permitidas. Nunca lança: erro = lista vazia (fallback).
List<SduiSecao> lerSduiHome(String jsonBruto) {
  try {
    final raiz = jsonDecode(jsonBruto);
    if (raiz is! Map<String, dynamic>) return const [];
    final secoes = raiz['secoes'];
    if (secoes is! List) return const [];
    final permitidas = acoesSduiPermitidas;
    final saida = <SduiSecao>[];
    for (final item in secoes.take(6)) {
      if (item is! Map<String, dynamic>) continue;
      final tipo = _texto(item['tipo'], 24);
      if (!_tiposConhecidos.contains(tipo)) continue;
      final titulo = _texto(item['titulo'], 80);
      if (titulo.isEmpty) continue;
      final acoes = <SduiAcao>[];
      final acoesBrutas = item['acoes'];
      if (acoesBrutas is List) {
        for (final a in acoesBrutas.take(4)) {
          if (a is! Map<String, dynamic>) continue;
          final id = _texto(a['id'], 40);
          final rotulo = _texto(a['rotulo'], 32);
          if (id.isEmpty || rotulo.isEmpty) continue;
          if (!permitidas.contains(id)) continue; // whitelist
          acoes.add(SduiAcao(id: id, rotulo: rotulo));
        }
      }
      saida.add(SduiSecao(
        tipo: tipo,
        titulo: titulo,
        texto: _texto(item['texto'], 220),
        acoes: acoes,
      ));
    }
    return saida;
  } catch (_) {
    return const [];
  }
}

/// JSON local que simula a resposta do servidor nesta versão.
/// No produto real vem de GET /v1/home (contrato em contrato_api),
/// com o mesmo formato e a mesma whitelist valendo.
const sduiHomeLocalJson = '''
{
  "versao": 1,
  "secoes": [
    {
      "tipo": "banner",
      "titulo": "Novidades da tua órbita",
      "texto": "Pix com autodetectação de chave e comprovante completo: colou a chave, já vê quem recebe antes de confirmar.",
      "acoes": [
        {"id": "abrir_pix", "rotulo": "Testar Pix"},
        {"id": "abrir_cofrinho", "rotulo": "Cofrinho"}
      ]
    },
    {
      "tipo": "atalhos",
      "titulo": "Vai direto",
      "texto": "",
      "acoes": [
        {"id": "abrir_cartao", "rotulo": "Meu cartão"},
        {"id": "abrir_seguranca", "rotulo": "Segurança"},
        {"id": "abrir_ajuda", "rotulo": "Ajuda"}
      ]
    }
  ]
}
''';
