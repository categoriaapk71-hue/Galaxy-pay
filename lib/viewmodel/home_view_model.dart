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
