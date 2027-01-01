// HomeViewModel: estado reativo da tela inicial (equivalente
// Flutter do StateFlow). A home só observa; quem muda saldo,
// movimentações ou visibilidade avisa e a tela redesenha sozinha.
import 'package:flutter/foundation.dart';

import '../data/conta.dart';
import '../model/modelos_home.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._conta) {
    _conta.addListener(_aoMudarConta);
  }

  final Conta _conta;
  bool _isBalanceVisible = true;

  bool get isBalanceVisible => _isBalanceVisible;
  UserAccount get account => UserAccount.daConta(_conta);
  List<Transaction> get transactions =>
      _conta.movimentos.map(Transaction.new).toList(growable: false);
  List<ShortcutAction> get shortcuts => atalhosHome;

  void toggleBalanceVisibility() {
    _isBalanceVisible = !_isBalanceVisible;
    notifyListeners();
  }

  void _aoMudarConta() => notifyListeners();

  @override
  void dispose() {
    _conta.removeListener(_aoMudarConta);
    super.dispose();
  }
}

// Estado compartilhado do app (sessão fictícia e aba atual).

// Estado simples sem pacote pesado (flutter-managing-state):
// - Efêmero (etapa do cadastro, mostrar senha/saldo): setState local.
// - Compartilhado (sessão fictícia, aba atual): ChangeNotifier abaixo,
//   fonte única em lib/data/conta.dart. Tema fixo: escuro no app,
//   lilás no cadastro (identidade Galaxy Pay), sem alternância por ora.


class EstadoApp extends ChangeNotifier {
  int _abaAtual = 0;
  int get abaAtual => _abaAtual;

  bool get logado => conta.usuario.isNotEmpty;

  void trocarAba(int aba) {
    if (_abaAtual == aba) return;
    _abaAtual = aba;
    notifyListeners();
  }

  void entrarTeste({required String usuario, required String senhaHash}) {
    conta.usuario = usuario;
    conta.senhaHash = senhaHash;
    if (conta.nome.isEmpty) conta.nome = usuario;
    _abaAtual = 0;
    notifyListeners();
  }

  void sairTeste() {
    conta.nome = '';
    conta.usuario = '';
    conta.senhaHash = '';
    conta.endereco = '';
    conta.cpfTeste = '';
    conta.profissao = '';
    conta.email = '';
    conta.celular = '';
    conta.renda = '';
    conta.cartaoBloqueado = false;
    conta.fisicoPedido = false;
    conta.fisicoStatus = 'Ainda não pedido';
    conta.limiteDiario = 2000;
    conta.virtualCriado = false;
    conta.virtualAtivo = false;
    conta.virtualBloqueado = false;
    _abaAtual = 0;
    notifyListeners();
  }
}

/// Instância única do protótipo (sem DI/pacote: app pequeno, Moto E13).
final estadoApp = EstadoApp();
