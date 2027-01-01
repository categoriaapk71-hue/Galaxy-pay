// Contrato app–base–parceiro Galaxy Pay (escrito antes de programar).
//
// Rotas (recursos no plural, nomes/status padronizados e previsíveis):
//   GET    /contas/{id}                 -> conta
//   GET    /contas/{id}/movimentos      -> página de extrato
//   POST   /pix                         -> cria Pix (chave de idempotência)
//   POST   /pagamentos                  -> boleto/recarga (idem)
//   GET    /cartoes                     -> cartões
//   POST   /webhooks/pix                -> aviso do parceiro (assinatura)
// Entrada/saída sempre validadas: nada externo é confiança cega
// (app, parceiro, webhook e resposta do parceiro passam por validação).
// Evoluir somando: campo novo é opcional, campo antigo não some e
// versão antiga não quebra. O que é visível é compromisso: não muda
// sem aviso, com prazo e migração combinados.

/// Erro padronizado: código + mensagem pra pessoa + detalhe técnico
/// seguro. Nunca vaza interno nem sensível (CPF/senha/chave/token).
class ErroPadrao {
  const ErroPadrao(this.codigo, this.mensagem, [this.detalheSeguro = '']);
  final String codigo;
  final String mensagem;
  final String detalheSeguro;

  Map<String, dynamic> toJson() => {
        'codigo': codigo,
        'mensagem': mensagem,
        if (detalheSeguro.isNotEmpty) 'detalhe': sanitizar(detalheSeguro),
      };

  static String sanitizar(String texto) => texto
      .replaceAll(RegExp(r'\d{3}\.?\d{3}\.?\d{3}-?\d{2}'), '[cpf]')
      .replaceAll(
          RegExp(r'(token|chave|senha|secret)[=: ]+\S+', caseSensitive: false),
          r'$1=[oculto]');
}

/// Status padronizados de operação.
enum StatusOperacao { processando, concluida, recusada, naFila, degradado }

/// Paginação página + tamanho + total, leve pra celular fraco.
class Pagina<T> {
  const Pagina(this.itens,
      {required this.pagina, required this.tamanho, required this.total});
  final List<T> itens;
  final int pagina;
  final int tamanho;
  final int total;
  bool get temProxima => (pagina + 1) * tamanho < total;

  static Pagina<T> de<T>(List<T> todos, {int pagina = 0, int tamanho = 20}) {
    final tam = tamanho.clamp(1, 50); // teto leve
    final inicio = (pagina * tam).clamp(0, todos.length);
    final fim = (inicio + tam).clamp(0, todos.length);
    return Pagina(todos.sublist(inicio, fim),
        pagina: pagina, tamanho: tam, total: todos.length);
  }
}

/// Validação de tudo que vem de fora. Campo desconhecido é ignorado
/// (evoluir somando); campo novo opcional não quebra versão antiga.
Map<String, dynamic> validarMapa(Object? bruto, List<String> campos) {
  if (bruto is! Map) {
    throw const ErroPadrao('resposta_invalida', 'Resposta inesperada.');
  }
  return {
    for (final c in campos)
      if (bruto.containsKey(c)) c: bruto[c],
  };
}

double validarValor(Object? bruto) {
  final v = bruto is num ? bruto.toDouble() : double.tryParse('$bruto');
  if (v == null || v.isNaN || v.isInfinite || v < 0) {
    throw const ErroPadrao('valor_invalido', 'Valor inválido.');
  }
  return v;
}

/// Webhook Pix: só com assinatura conferida; mesmo aviso duas vezes é
/// ignorado pela chave do evento. Evento guardado em fila, resposta
/// rápida pro parceiro e processamento depois — falha no meio não
/// perde nada (continua na fila).
class FilaWebhooks {
  final List<Map<String, dynamic>> _fila = [];
  final Set<String> _eventosVistos = {};
  int get pendentes => _fila.length;

  /// Retorna true se aceitou (assinatura ok e evento novo).
  bool receber(Map<String, dynamic> evento,
      {required bool Function(Map<String, dynamic>) assinaturaConfere}) {
    final chave = '${evento['id'] ?? ''}';
    if (chave.isEmpty || !assinaturaConfere(evento)) return false;
    if (!_eventosVistos.add(chave)) return false; // duplicado: ignora
    _fila.add(evento); // guarda primeiro, responde rápido, processa depois
    return true;
  }

  Future<int> processar(
      Future<void> Function(Map<String, dynamic>) tratar) async {
    var feitos = 0;
    while (_fila.isNotEmpty) {
      try {
        await tratar(_fila.first);
        _fila.removeAt(0);
        feitos++;
      } catch (_) {
        break; // falha no meio: fica na fila pra próxima rodada
      }
    }
    return feitos;
  }
}

/// Rate limit do parceiro: respeita o teto com fila e prioridade —
/// cliente esperando na tela primeiro, o resto espera a vez.
class FilaPrioridade {
  final List<(int, Future<void> Function())> _fila = [];
  static const clienteEsperando = 0;
  static const segundoPlano = 1;

  void enfileirar(Future<void> Function() tarefa,
      {int prioridade = segundoPlano}) {
    _fila.add((prioridade, tarefa));
    _fila.sort((a, b) => a.$1.compareTo(b.$1));
  }

  int get pendentes => _fila.length;

  Future<void> drenar({required int tetoPorRodada}) async {
    var feitas = 0;
    while (_fila.isNotEmpty && feitas < tetoPorRodada) {
      final (_, tarefa) = _fila.removeAt(0);
      await tarefa();
      feitas++;
    }
  }
}

/// Parceiro fora do ar não derruba: saldo/extrato da última cópia e
/// operações na fila. Log só tempo/erro, sem CPF/senha/chave.
class UltimaCopia {
  double? saldo;
  List<String> extrato = const [];
  final List<String> operacoesNaFila = [];
  final List<String> log = [];

  void registrarLog(String evento) =>
      log.add('${DateTime.now().toIso8601String()} ${ErroPadrao.sanitizar(evento)}');
}

/// Marca no bot/servidor/app: português simples, sem promessa de
/// ganho, sem dizer que é banco licenciado; assinaturas órbita,
/// TON 618, Galaxy Coin e slogan "Teu dinheiro, tua órbita.".
/// Bot: FAQ Pix/cartão/limite da base oficial grátis primeiro; IA
/// (Claude API preparada no servidor, ainda não ligada/paga) só
/// no não resolvido. Registra conversa: perguntas, quantas a base
/// resolveu, quantas foram pra IA e custo estimado. Teto mensal de IA
/// com alerta — estourou, base + humano. Limite por pessoa hora/dia,
/// cache de repetidas, modelo barato no comum e forte no difícil.
/// Confere antes de mostrar: nunca inventa saldo/taxa/prazo (só dado
/// da base). Revisão semanal das não resolvidas pra ensinar a base.
class BotBase {
  BotBase({this.tetoMensalIa = 50, this.custoPorIa = 0.02});
  final double tetoMensalIa;
  final double custoPorIa;

  static const faq = <String, String>{
    'pix': 'Pix é grátis e cai na hora na conta Galaxy Pay.',
    'cartao': 'Cartão pré-pago sem anuidade; virtual ativa na hora.',
    'limite': 'Limite diário ajustável no app, até R\$ 10.000.',
  };

  int perguntas = 0;
  int resolvidasBase = 0;
  int resolvidasIa = 0;
  final List<String> naoResolvidas = []; // revisão semanal
  final Map<String, String> _cache = {};
  final Map<String, List<DateTime>> _porPessoa = {};

  double get custoEstimadoIa => resolvidasIa * custoPorIa;
  bool get tetoEstourado => custoEstimadoIa >= tetoMensalIa;
  bool get alertaTeto => custoEstimadoIa >= tetoMensalIa * 0.8;

  bool _dentroDoLimite(String pessoa) {
    final agora = DateTime.now();
    final lista = _porPessoa.putIfAbsent(pessoa, () => [])
      ..removeWhere((t) => agora.difference(t).inDays >= 1);
    final naHora =
        lista.where((t) => agora.difference(t).inHours < 1).length;
    if (naHora >= 30 || lista.length >= 200) return false;
    lista.add(agora);
    return true;
  }

  /// Retorna (resposta, origem) — origem: base | cache | ia | humano.
  (String, String) responder(String pergunta,
      {String pessoa = 'anon', String? Function(String)? ia}) {
    perguntas++;
    final chave = pergunta.toLowerCase().trim();
    if (_cache.containsKey(chave)) return (_cache[chave]!, 'cache');
    for (final e in faq.entries) {
      if (chave.contains(e.key)) {
        resolvidasBase++;
        _cache[chave] = e.value;
        return (e.value, 'base');
      }
    }
    // Não resolvido: IA só aqui, dentro do teto e do limite da pessoa.
    if (!tetoEstourado && _dentroDoLimite(pessoa) && ia != null) {
      final r = ia(pergunta);
      if (r != null && r.isNotEmpty) {
        resolvidasIa++;
        _cache[chave] = r;
        return (r, 'ia');
      }
    }
    naoResolvidas.add(pergunta);
    return ('Vou te passar pra uma pessoa do time.', 'humano');
  }
}
