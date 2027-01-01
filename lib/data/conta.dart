// Data: modelo da conta do cliente (protótipo simulado, só na memória).
class Movimento {
  const Movimento(this.titulo, this.detalhe, this.valor,
      {this.categoria = 'Conta', this.quando = 'Hoje'});
  final String titulo;
  final String detalhe;
  final double valor;
  final String categoria;
  final String quando;
}

class Conta {
  String nome = '';
  String usuario = '';
  String senhaHash = '';
  String endereco = '';
  String cpfTeste = '';
  String profissao = '';
  String email = '';
  String celular = '';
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
    const Movimento('Saldo inicial', 'Galaxy Pay', 1000),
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

  bool pixSimulado(double valor, {String? chaveIdempotencia}) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    if (!_chaveNova(chaveIdempotencia, valor)) return false;
    saldoSimulado -= valor;
    movimentos.insert(
        0, Movimento('Pix enviado', 'Pix', -valor, categoria: 'Pix'));
    _concluirChave(chaveIdempotencia, valor);
    return true;
  }

  bool pagarBoletoSimulado(double valor, {String? chaveIdempotencia}) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    if (!_chaveNova(chaveIdempotencia, valor)) return false;
    saldoSimulado -= valor;
    movimentos.insert(
        0, Movimento('Boleto pago', 'Boleto', -valor, categoria: 'Boleto'));
    _concluirChave(chaveIdempotencia, valor);
    return true;
  }

  bool cobrarQrSimulado(double valor) {
    if (valor <= 0) return false;
    saldoSimulado += valor;
    movimentos.insert(
        0,
        Movimento('Recebimento QR com gorjeta', 'QR com gorjeta', valor,
            categoria: 'Pix'));
    return true;
  }

  bool recargaSimulada(double valor, {String? chaveIdempotencia}) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    if (!_chaveNova(chaveIdempotencia, valor)) return false;
    saldoSimulado -= valor;
    movimentos.insert(
        0,
        Movimento('Recarga de celular', 'Recarga de telefone', -valor,
            categoria: 'Recarga'));
    notificacoes.insert(0, 'Recarga de ${reais(valor)} confirmada.');
    _concluirChave(chaveIdempotencia, valor);
    return true;
  }

  bool guardarCofrinho(double valor) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    saldoSimulado -= valor;
    cofrinho += valor;
    movimentos.insert(
        0,
        Movimento('Guardado no cofrinho', 'Cofrinho Galaxy', -valor,
            categoria: 'Cofrinho'));
    return true;
  }

  bool retirarCofrinho(double valor) {
    if (valor <= 0 || valor > cofrinho) return false;
    cofrinho -= valor;
    saldoSimulado += valor;
    movimentos.insert(
        0,
        Movimento('Retirado do cofrinho', 'Cofrinho Galaxy', valor,
            categoria: 'Cofrinho'));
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
        Movimento('Compra no cartão virtual', loja, -valor,
            categoria: 'Cartão'));
    return true;
  }

  void criarVirtual() {
    virtualCriado = true;
    virtualAtivo = false;
    virtualBloqueado = false;
  }

  void pedirFisico() {
    fisicoPedido = true;
    fisicoStatus = 'A caminho';
  }

  bool aumentarLimite() {
    if (limiteDiario >= 10000) return false;
    limiteDiario = (limiteDiario + 1000).clamp(0, 10000).toDouble();
    return true;
  }
}

final conta = Conta();
String reais(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';
