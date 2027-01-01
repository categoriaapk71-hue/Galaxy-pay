// Modelos da home Galaxy Pay (equivalente Flutter da camada
// model/ de um app Compose): dados puros, sem widget e sem regra
// de tela. Identidade própria Galaxy: ciano/dourado espacial.
import 'package:flutter/material.dart';

import '../data/conta.dart';

/// Foto imutável da conta pra home renderizar (UserAccount).
class UserAccount {
  const UserAccount({
    required this.nome,
    required this.saldo,
    required this.cofrinho,
    required this.limiteDiario,
    required this.estiloCartao,
    required this.cartaoBloqueado,
  });

  factory UserAccount.daConta(Conta c) => UserAccount(
        nome: c.nome.isEmpty ? 'viajante' : c.nome,
        saldo: c.saldoSimulado,
        cofrinho: c.cofrinho,
        limiteDiario: c.limiteDiario,
        estiloCartao: c.estiloCartao,
        cartaoBloqueado: c.cartaoBloqueado,
      );

  final String nome;
  final double saldo;
  final double cofrinho;
  final double limiteDiario;
  final String estiloCartao;
  final bool cartaoBloqueado;

  String get primeiroNome => nome.split(' ').first;
}

/// Movimentação da home/extrato (Transaction). Envolve o Movimento
/// da conta simulada e sabe virar JSON local — só dado mascarado,
/// nunca CPF/chave completa.
class Transaction {
  const Transaction(this.movimento);

  factory Transaction.deJson(Map<String, dynamic> j) =>
      Transaction(Movimento.deJson(j));

  final Movimento movimento;

  String get id => movimento.id;
  String get titulo => movimento.titulo;
  String get detalhe => movimento.detalhe;
  double get valor => movimento.valor;
  bool get entrada => valor >= 0;

  Map<String, dynamic> paraJson() => movimento.paraJson();
}

/// Atalho circular da home (ShortcutAction): id estável pra ação,
/// rótulo visível e ícone. A tela liga o id na função real.
class ShortcutAction {
  const ShortcutAction({
    required this.id,
    required this.rotulo,
    required this.icone,
  });

  final String id;
  final String rotulo;
  final IconData icone;
}

/// Ordem principal da home: Pix, Pagar, Transferir, Depositar e
/// Recarga primeiro; o resto continua acessível no carrossel.
const atalhosHome = <ShortcutAction>[
  ShortcutAction(id: 'pix', rotulo: 'Área Pix', icone: Icons.bolt),
  ShortcutAction(
      id: 'pagar', rotulo: 'Pagar', icone: Icons.qr_code_scanner_outlined),
  ShortcutAction(
      id: 'transferir', rotulo: 'Transferir', icone: Icons.swap_horiz),
  ShortcutAction(
      id: 'depositar', rotulo: 'Depositar', icone: Icons.arrow_downward),
  ShortcutAction(
      id: 'recarga',
      rotulo: 'Recarga de celular',
      icone: Icons.phone_iphone_outlined),
  ShortcutAction(
      id: 'boleto', rotulo: 'Pagar boleto', icone: Icons.receipt_outlined),
  ShortcutAction(
      id: 'cofrinho', rotulo: 'Cofrinho', icone: Icons.savings_outlined),
  ShortcutAction(id: 'cobrar_qr', rotulo: 'Cobrar QR', icone: Icons.qr_code_2),
  ShortcutAction(
      id: 'indicar', rotulo: 'Indicar', icone: Icons.group_add_outlined),
  ShortcutAction(
      id: 'seguranca', rotulo: 'Segurança', icone: Icons.shield_outlined),
  ShortcutAction(
      id: 'ajuda', rotulo: 'Robozinho', icone: Icons.smart_toy_outlined),
];
