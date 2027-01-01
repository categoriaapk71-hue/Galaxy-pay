// Data: modelo da conta de teste (simulada, só na memória do aparelho).
class Movimento {
  const Movimento(this.titulo, this.detalhe, this.valor);
  final String titulo; final String detalhe; final double valor;
}
class Conta {
  String nome = ''; String usuario = ''; String senhaHash = '';
  String endereco = ''; String cpfTeste = ''; String profissao = '';
  String estiloCartao = 'Órbita'; bool cartaoBloqueado = false;
  double saldoSimulado = 1000;
  final List<Movimento> movimentos = [
    const Movimento('Saldo inicial de teste', 'Valor fictício do protótipo', 1000),
  ];
  bool pixSimulado(double valor) {
    if (valor <= 0 || valor > saldoSimulado) return false;
    saldoSimulado -= valor;
    movimentos.insert(0, Movimento('Pix simulado enviado', 'Nenhum dinheiro real saiu', -valor));
    return true;
  }
}
final conta = Conta();
String reais(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';
