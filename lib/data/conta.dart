// Data: modelo da conta de teste (simulada, só na memória do aparelho).
class Conta {
  String nome = '';
  String usuario = '';
  String senhaHash = '';
  String endereco = '';
  String cpfTeste = '';
  String profissao = '';
  String estiloCartao = 'Órbita';
  bool cartaoBloqueado = false;
}

/// Fonte única do estado simulado neste protótipo.
final conta = Conta();
