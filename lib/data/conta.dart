// Data: modelo da conta do cliente (protótipo simulado, só na memória).
// Estado reativo: Conta é ChangeNotifier — toda operação que mexe em
// saldo/cofrinho/cartão avisa quem escuta (home, extrato) e a tela
// atualiza sozinha, sem setState espalhado. Equivalente Flutter do
// StateFlow: fonte única de verdade, UI só observa.
import 'package:flutter/foundation.dart';

import 'pix_chave.dart';
/// CPF/CNPJ sempre mascarado no comprovante, nunca completo.
String mascararDoc(String? v) {
  final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
  if (d.length == 11) return '***.${d.substring(3, 6)}.${d.substring(6, 9)}-**';
  if (d.length == 14) return '**.***.${d.substring(5, 8)}/****-**';
  return '***.***.***-**';
}

String mascararChave(String? v) {
  final t = (v ?? '').trim();
  final d = t.replaceAll(RegExp(r'\D'), '');
  if (d.length == 11 || d.length == 14) return mascararDoc(d);
  if (t.contains('@')) {
    final partes = t.split('@');
    return '${partes.first.length >= 2 ? partes.first.substring(0, 2) : '*'}***@${partes.last}';
  }
  if (d.length >= 10) return '(${d.substring(0, 2)}) *****-${d.substring(d.length - 4)}';
  return t.length > 24 ? '${t.substring(0, 10)}…${t.substring(t.length - 6)}' : t;
}

class Movimento {
  Movimento(this.titulo, this.detalhe, this.valor,
      {this.categoria = 'Conta',
      this.quando = 'Hoje',
      String? id,
      this.status = 'Concluído',
      this.chave = '—',
      this.pagadorNome = '',
      this.pagadorDoc = '***.***.***-**',
      this.pagadorInst = 'Galaxy Pay (parceiro autorizado em preparação)',
      this.destinatarioNome = '',
      this.destinatarioDoc = '***.***.***-**',
      this.destinatarioInst =
          'Galaxy Pay (parceiro autorizado em preparação)',
      String? dataHora})
      : id = id ??
            'GP${DateTime.now().microsecondsSinceEpoch.toRadixString(36).toUpperCase()}',
        dataHora = dataHora ?? _agora();
  static String _agora() {
    final n = DateTime.now();
    String dois(int v) => v.toString().padLeft(2, '0');
    return '${dois(n.day)}/${dois(n.month)}/${n.year}, ${dois(n.hour)}:${dois(n.minute)}:${dois(n.second)}';
  }

  final String titulo;
  final String detalhe;
  final double valor;
  final String categoria;
  final String quando;
  final String id;
  final String status;
  final String chave;
  final String pagadorNome;
  final String pagadorDoc;
  final String pagadorInst;
  final String destinatarioNome;
  final String destinatarioDoc;
  final String destinatarioInst;
  final String dataHora;

  /// JSON local da movimentação simulada: só campos já mascarados
  /// (CPF/CNPJ e chave nunca completos), pra persistir no aparelho.
  Map<String, dynamic> paraJson() => {
        'titulo': titulo,
        'detalhe': detalhe,
        'valor': valor,
        'categoria': categoria,
        'quando': quando,
        'id': id,
        'status': status,
        'chave': chave,
        'pagadorNome': pagadorNome,
        'pagadorDoc': pagadorDoc,
        'pagadorInst': pagadorInst,
        'destinatarioNome': destinatarioNome,
        'destinatarioDoc': destinatarioDoc,
        'destinatarioInst': destinatarioInst,
        'dataHora': dataHora,
      };

  factory Movimento.deJson(Map<String, dynamic> j) {
    String texto(String k, [String padrao = '']) =>
        j[k] is String ? j[k] as String : padrao;
    return Movimento(
      texto('titulo', 'Movimento'),
      texto('detalhe'),
      j['valor'] is num ? (j['valor'] as num).toDouble() : 0,
      categoria: texto('categoria', 'Conta'),
      quando: texto('quando', 'Hoje'),
      id: texto('id').isEmpty ? null : texto('id'),
      status: texto('status', 'Concluído'),
      chave: texto('chave', '—'),
      pagadorNome: texto('pagadorNome'),
      pagadorDoc: texto('pagadorDoc', '***.***.***-**'),
      pagadorInst: texto('pagadorInst',
          'Galaxy Pay (parceiro autorizado em preparação)'),
      destinatarioNome: texto('destinatarioNome'),
      destinatarioDoc: texto('destinatarioDoc', '***.***.***-**'),
      destinatarioInst: texto('destinatarioInst',
          'Galaxy Pay (parceiro autorizado em preparação)'),
      dataHora: texto('dataHora').isEmpty ? null : texto('dataHora'),
    );
  }

  String get textoComprovante => [
        'COMPROVANTE GALAXY PAY',
        titulo,
        reais(valor.abs()),
        'Status: $status',
        'Data/hora: $dataHora',
        'Pagador: $pagadorNome · CPF/CNPJ $pagadorDoc · $pagadorInst',
        'Destinatário: $destinatarioNome · CPF/CNPJ $destinatarioDoc · $destinatarioInst',
        'Chave/código: $chave',
        'ID da transação: $id',
        'Versão de teste: nenhum dinheiro real se moveu.',
      ].join('\n');
}

class Conta extends ChangeNotifier {
  String nome = '';
  String usuario = '';
  String senhaHash = '';
  String endereco = '';
  String cpfTeste = '';
  String profissao = '';
  String email = '';
  String celular = '';
  // Só na memória nesta versão de teste: dado de identidade não
  // entra no cache local.
  DateTime? dataNascimento;
  String renda = '';
  String estiloCartao = 'Órbita';
  String desbloqueio = ''; // '', 'biometria', 'senha_aparelho', 'nenhum'

  // Cartão físico
  bool cartaoBloqueado = false;
  bool fisicoPedido = false;
  String fisicoStatus = 'Ainda não pedido';
  double limiteDiario = 2000;

  // Cartão virtual (simulado, números fictícios)
  bool virtualCriado = false;
  bool virtualAtivo = false;
  bool virtualBloqueado = false;
  String numeroVirtual = '5412 •••• •••• 6180';
  String numeroVirtualCompleto = '5412 0000 0000 6180';
  String validadeVirtual = '12/30';
  String cvvVirtual = '618';
  String numeroFisico = '5412 •••• •••• 2027';
  String numeroFisicoCompleto = '5412 0000 0000 2027';
  String validadeFisico = '12/30';
  String cvvFisico = '027';

  double saldoSimulado = 1000;
  double cofrinho = 0;
  final List<String> notificacoes = [
    'Bem-vindo ao Galaxy Pay! Tua conta tá pronta 🚀',
    'Cria teu cartão virtual pra comprar online.',
  ];
  final List<Movimento> movimentos = [
    Movimento('Saldo inicial', 'Galaxy Pay', 1000,
        pagadorNome: 'Galaxy Pay', destinatarioNome: 'Kleyson'),
  ];

  // Idempotência completa: chave gerada uma vez por intenção e reusada
  // no retry; mesma chave com valor diferente é recusada; duplicado em
  // andamento volta "processando" sem duplicar débito.
  final Map<String, (double, String)> _idempotencia = {};
  String ultimoStatusIdempotencia = '';
  bool _chaveNova(String? chave, double valor) {
    if (chave == null) return true;
    final anterior = _idempotencia[chave];
    if (anterior != null) {
      ultimoStatusIdempotencia =
          anterior.$1 != valor ? 'recusada_valor_diferente' : anterior.$2;
      return false;
    }
    _idempotencia[chave] = (valor, 'processando');
    ultimoStatusIdempotencia = 'processando';
    return true;
  }

  void _concluirChave(String? chave, double valor) {
    if (chave != null) _idempotencia[chave] = (valor, 'concluida');
    ultimoStatusIdempotencia = 'concluida';
  }

  void atualizarEmail(String novo) {
    email = novo.trim();
    notifyListeners();
  }

  void atualizarCelular(String novo) {
    celular = novo.trim();
    notifyListeners();
  }

  void atualizarDataNascimento(DateTime nova) {
    dataNascimento = nova;
    notifyListeners();
  }

  void trocarSenhaHash(String novoHash) {
    senhaHash = novoHash;
    notifyListeners();
  }

  String get _meuNome => nome.isEmpty ? 'Kleyson' : nome;
  Movimento _mov(String titulo, String detalhe, double valor,
          {required String categoria,
          String chave = '—',
          String? pagadorNome,
          String? pagadorDoc,
          String? pagadorInst,
          String? destinatarioNome,
          String? destinatarioDoc,
          String? destinatarioInst}) =>
      Movimento(titulo, detalhe, valor,
          categoria: categoria,
          chave: chave,
          pagadorNome: pagadorNome ?? _meuNome,
          pagadorDoc: pagadorDoc ?? mascararDoc(cpfTeste),
          pagadorInst: pagadorInst ??
              'Galaxy Pay (parceiro autorizado em preparação)',
          destinatarioNome: destinatarioNome ?? _meuNome,
          destinatarioDoc: destinatarioDoc ?? mascararDoc(cpfTeste),
          destinatarioInst: destinatarioInst ??
              'Galaxy Pay (parceiro autorizado em preparação)');

  bool pixSimulado(double valor,
      {String? chaveIdempotencia,
      String destino = '',
      bool transferencia = false,
      String? destinatarioNomeManual,
      String? destinatarioInstManual}) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    if (!_chaveNova(chaveIdempotencia, valor)) return false;
    // Autodetectação: chave conhecida no diretório fictício já traz
    // quem recebe; desconhecida usa o nome/instituição preenchidos
    // manualmente na tela (nunca nome inventado).
    final det = detectarChavePix(destino);
    final detectado = det.destinatario;
    saldoSimulado -= valor;
    movimentos.insert(
        0,
        _mov(transferencia ? 'Transferência enviada' : 'Pix enviado',
            transferencia ? 'Transferência' : 'Pix', -valor,
            categoria: 'Pix',
            chave: mascararChave(destino),
            destinatarioNome: detectado?.nome ??
                ((destinatarioNomeManual ?? '').trim().isNotEmpty
                    ? destinatarioNomeManual!.trim()
                    : transferencia && destino.isNotEmpty
                        ? destino
                        : 'Destinatário da chave Pix'),
            destinatarioDoc:
                detectado?.docMascarado ?? mascararDoc(destino),
            destinatarioInst: detectado?.instituicao ??
                ((destinatarioInstManual ?? '').trim().isNotEmpty
                    ? destinatarioInstManual!.trim()
                    : 'Instituição do destinatário (confirmada na chave)')));
    _concluirChave(chaveIdempotencia, valor);
    notifyListeners();
    return true;
  }

  bool pagarBoletoSimulado(double valor, {String? chaveIdempotencia, String codigo = ''}) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    if (!_chaveNova(chaveIdempotencia, valor)) return false;
    saldoSimulado -= valor;
    final cod = codigo.replaceAll(RegExp(r'\D'), '');
    movimentos.insert(
        0,
        _mov('Boleto pago', 'Boleto', -valor,
            categoria: 'Boleto',
            chave: cod.length > 12
                ? '${cod.substring(0, 6)}…${cod.substring(cod.length - 6)}'
                : mascararChave(codigo),
            destinatarioNome: 'Beneficiário do boleto',
            destinatarioDoc: mascararDoc(''),
            destinatarioInst:
                'Banco / instituição recebedora do boleto'));
    _concluirChave(chaveIdempotencia, valor);
    notifyListeners();
    return true;
  }

  bool cobrarQrSimulado(double valor, {bool deposito = false}) {
    if (valor <= 0) return false;
    saldoSimulado += valor;
    movimentos.insert(
        0,
        _mov(
            deposito ? 'Depósito recebido' : 'Recebimento QR com gorjeta',
            deposito ? 'Depósito via Pix' : 'QR com gorjeta',
            valor,
            categoria: 'Pix',
            chave: deposito ? 'Pix pra tua chave Galaxy' : 'QR Galaxy Pay',
            pagadorNome: deposito ? _meuNome : 'Cliente pagador do QR',
            pagadorDoc: mascararDoc(deposito ? cpfTeste : ''),
            pagadorInst: deposito
                ? 'Instituição de origem do Pix'
                : 'Instituição do pagador'));
    notifyListeners();
    return true;
  }

  bool recargaSimulada(double valor, {String? chaveIdempotencia, String numero = '', String operadora = 'Operadora'}) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    if (!_chaveNova(chaveIdempotencia, valor)) return false;
    saldoSimulado -= valor;
    movimentos.insert(
        0,
        _mov('Recarga de celular', 'Recarga de telefone', -valor,
            categoria: 'Recarga',
            chave: mascararChave(numero),
            destinatarioNome: 'Telefone ${mascararChave(numero)}',
            destinatarioDoc: mascararDoc(''),
            destinatarioInst: operadora));
    notificacoes.insert(0, 'Recarga de ${reais(valor)} confirmada.');
    _concluirChave(chaveIdempotencia, valor);
    notifyListeners();
    return true;
  }

  bool guardarCofrinho(double valor) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    saldoSimulado -= valor;
    cofrinho += valor;
    movimentos.insert(
        0,
        _mov('Guardado no cofrinho', 'Cofrinho Galaxy', -valor,
            categoria: 'Cofrinho',
            chave: 'Cofrinho Galaxy',
            destinatarioNome: 'Cofrinho Galaxy de $_meuNome'));
    notifyListeners();
    return true;
  }

  bool retirarCofrinho(double valor) {
    if (valor <= 0 || valor > cofrinho) return false;
    cofrinho -= valor;
    saldoSimulado += valor;
    movimentos.insert(
        0,
        _mov('Retirado do cofrinho', 'Cofrinho Galaxy', valor,
            categoria: 'Cofrinho',
            chave: 'Cofrinho Galaxy',
            pagadorNome: 'Cofrinho Galaxy de $_meuNome'));
    notifyListeners();
    return true;
  }

  bool compraVirtualSimulada(double valor, {String loja = 'Loja de teste'}) {
    if (!virtualCriado || !virtualAtivo || virtualBloqueado) return false;
    if (valor <= 0 || valor > saldoSimulado || valor > limiteDiario) {
      return false;
    }
    saldoSimulado -= valor;
    movimentos.insert(
        0,
        _mov('Compra no cartão virtual', loja, -valor,
            categoria: 'Cartão',
            chave: 'Cartão virtual •••• 6180',
            destinatarioNome: loja,
            destinatarioDoc: mascararDoc(''),
            destinatarioInst: 'Instituição do estabelecimento'));
    notifyListeners();
    return true;
  }

  /// Restaura movimentações simuladas salvas neste aparelho
  /// (persistência local). Saldo/cofrinho acompanham pra home não
  /// voltar ao valor inicial depois de fechar e abrir o app.
  void restaurarSimulado({
    required List<Movimento> movimentosSalvos,
    double? saldoSalvo,
    double? cofrinhoSalvo,
  }) {
    if (movimentosSalvos.isEmpty) return;
    movimentos
      ..clear()
      ..addAll(movimentosSalvos.take(100));
    if (saldoSalvo != null && saldoSalvo >= 0) saldoSimulado = saldoSalvo;
    if (cofrinhoSalvo != null && cofrinhoSalvo >= 0) {
      cofrinho = cofrinhoSalvo;
    }
    notifyListeners();
  }

  void criarVirtual() {
    virtualCriado = true;
    virtualAtivo = false;
    virtualBloqueado = false;
    notifyListeners();
  }

  void pedirFisico() {
    fisicoPedido = true;
    fisicoStatus = 'A caminho';
    notifyListeners();
  }

  bool aumentarLimite() {
    if (limiteDiario >= 10000) return false;
    limiteDiario = (limiteDiario + 1000).clamp(0, 10000).toDouble();
    notifyListeners();
    return true;
  }
}

final conta = Conta();
String reais(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';
