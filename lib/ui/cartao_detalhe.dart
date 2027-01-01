import 'package:flutter/material.dart';

import '../data/conta.dart';
import 'tema.dart';

/// Cartão Galaxy em detalhe: análise, limite, Galaxy Coin, ticket,
/// entrega e o que está em preparação. Adaptado ao Galaxy pré-pago,
/// textos próprios, protótipo simulado: aprovação nunca garantida,
/// limite inicial pequeno conforme histórico e nada de coletar
/// documento ou selfie agora.
abstract final class CartaoDetalhe {
  static const analise =
      'Análise em até 10 minutos no plano do lançamento, sem comprovar '
      'renda no início e sem pedir comprovante de residência pra '
      'começar. Ser maior de 18 anos e ter CPF regular são requisitos '
      'da conta real, e aprovação nunca é garantida — depende da '
      'análise do parceiro autorizado. Neste protótipo, a análise é '
      'simulada e nenhum documento ou selfie é coletado agora; isso '
      'só entra no futuro, com parceiro e aviso claro antes.';

  static const limite =
      'O Galaxy Pay é pré-pago: tu usa o saldo que colocou, sem fatura '
      'surpresa. Limite de compra começa pequeno, a partir de R\$ 100 '
      'conforme teu histórico de uso e análise, e cresce com o tempo '
      '— sem promessa de valor alto de saída. Diminuir limite é '
      'imediato; aumentar fora de casa segue a regra da Órbita '
      'Segura.';

  static const galaxyCoin =
      'Galaxy Coin: 1 coin a cada R\$ 1 em compras no plano do '
      'lançamento, sem expirar, com troca por saldo — 100 coins valem '
      'R\$ 1. Neste protótipo o saldo de coins é simulado e nenhuma '
      'coin de verdade é gerada ainda.';

  static const emPreparacao =
      'Em preparação, só com parceiro autorizado: Google Pay, compra '
      'internacional, pagamento por aproximação NFC na maquininha e '
      'crédito/parcelado. Parcelado, se existir, é com análise e '
      'parceiro, juros e custo total exibidos antes de tu aceitar — '
      'nada liberado hoje e sem promessa de limite ou parcela.';

  static const beneficios = <(String, String)>[
    ('Sem anuidade e sem fatura',
        'Pré-pago, emissão e segunda via grátis no plano do lançamento.'),
    ('Chip e aproximação',
        'Cartão físico com chip; NFC em preparação com parceiro.'),
    ('Compra física e online',
        'Virtual pra internet, físico pra rua, bloqueio instantâneo.'),
    ('Carteira com saldo e extrato',
        'Saldo, extrato e limites sempre visíveis no app.'),
    ('Indicação',
        'Indicar amigo com recompensa no lançamento, regras publicadas '
            'antes e sem pegadinha.'),
    ('Senha e biometria',
        'Desbloqueio do aparelho e autenticação nas transações.'),
    ('Notificações do teu jeito',
        'Avisos por app, WhatsApp e e-mail, por tipo de evento.'),
    ('Atendimento por ticket',
        'Chamado dentro do app, com protocolo e pessoa real.'),
  ];

  static String? respostaBot(String lower) {
    const fim = ' Vê em Início > Tudo num lugar só > Cartão em detalhe.';
    if (lower.contains('google pay') ||
        lower.contains('internacional') ||
        lower.contains('compra fora')) {
      return 'Google Pay e compra internacional estão em preparação, '
          'só com parceiro autorizado. Hoje o cartão é simulado.$fim';
    }
    if (lower.contains('galaxy coin') ||
        lower.contains('coins') ||
        lower.contains('pontos')) {
      return galaxyCoin + fim;
    }
    if (lower.contains('ticket') ||
        lower.contains('chamado') ||
        lower.contains('protocolo de atendimento')) {
      return 'Atendimento por ticket é dentro do app, com protocolo e '
          'pessoa real. Aqui tu abre um chamado simulado.$fim';
    }
    if (lower.contains('spc') ||
        lower.contains('serasa') ||
        lower.contains('comprovante de renda') ||
        lower.contains('análise') ||
        lower.contains('analise') ||
        lower.contains('aprovação') ||
        lower.contains('aprovacao')) {
      return analise + fim;
    }
    if (lower.contains('limite inicial') ||
        lower.contains('começa com quanto') ||
        lower.contains('comeca com quanto')) {
      return limite + fim;
    }
    if (lower.contains('produção do cartão') ||
        lower.contains('producao do cartao') ||
        lower.contains('entrega do cartão') ||
        lower.contains('entrega do cartao') ||
        lower.contains('rastrear cartão') ||
        lower.contains('rastrear cartao')) {
      return 'Tu acompanha produção e entrega do cartão físico aqui no '
          'app. Neste protótipo, o status é simulado.$fim';
    }
    if (lower.contains('selfie') || lower.contains('documento')) {
      return 'Documento e selfie só no futuro, com parceiro autorizado '
          'e aviso claro antes. Agora, no protótipo, a gente não '
          'coleta nada disso.$fim';
    }
    return null;
  }
}

class PaginaCartaoDetalhe extends StatefulWidget {
  const PaginaCartaoDetalhe({super.key});
  @override
  State<PaginaCartaoDetalhe> createState() => _PaginaCartaoDetalheState();
}

class _PaginaCartaoDetalheState extends State<PaginaCartaoDetalhe> {
  String assunto = 'Cartão';
  String protocoloTicket = '';

  Widget _secao(String titulo, String texto) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: CoresGalaxy.superficie,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CoresGalaxy.borda)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo,
              style: const TextStyle(
                  color: CoresGalaxy.texto,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          const SizedBox(height: 8),
          Text(texto,
              style: const TextStyle(
                  color: CoresGalaxy.texto, height: 1.5)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: CoresGalaxy.fundoEscuro,
        appBar: AppBar(
          backgroundColor: CoresGalaxy.fundoEscuro,
          foregroundColor: CoresGalaxy.texto,
          title: const Text('Cartão em detalhe'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const Icon(Icons.credit_card_outlined,
                  color: CoresGalaxy.dourado, size: 52),
              const SizedBox(height: 12),
              const Text('Cartão Galaxy em detalhe',
                  style: TextStyle(
                      fontFamily: fonteTitulo,
                      fontFamilyFallback: fontesFallback,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: CoresGalaxy.texto)),
              const SizedBox(height: 8),
              const Text(
                  'Pré-pago, sem anuidade e sem fatura. Protótipo '
                  'simulado, sem dinheiro real.',
                  style:
                      TextStyle(color: CoresGalaxy.suave, height: 1.45)),
              const SizedBox(height: 20),
              _secao('Análise rápida e honesta', CartaoDetalhe.analise),
              _secao('Limite que cresce contigo', CartaoDetalhe.limite),
              _secao('Galaxy Coin', CartaoDetalhe.galaxyCoin),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: CoresGalaxy.superficie,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: CoresGalaxy.borda)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Produção e entrega do cartão físico',
                          style: TextStyle(
                              color: CoresGalaxy.texto,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                      const SizedBox(height: 10),
                      Text(
                          conta.fisicoPedido
                              ? 'Status: ${conta.fisicoStatus}. '
                                  'Etapas: pedido recebido, produção, '
                                  'a caminho, entregue — aqui é '
                                  'simulação, nenhum cartão real foi '
                                  'produzido.'
                              : 'Ainda não pedido. Pede na aba Cartão e '
                                  'acompanha produção e entrega aqui. '
                                  'Neste protótipo, tudo simulado.',
                          style: const TextStyle(
                              color: CoresGalaxy.texto, height: 1.5)),
                    ]),
              ),
              const Text('Benefícios do cartão Galaxy',
                  style: TextStyle(
                      color: CoresGalaxy.texto,
                      fontWeight: FontWeight.bold,
                      fontSize: 20)),
              const SizedBox(height: 12),
              for (final (titulo, texto) in CartaoDetalhe.beneficios)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: CoresGalaxy.superficie,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoresGalaxy.borda)),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline,
                        color: CoresGalaxy.ciano),
                    title: Text(titulo,
                        style: const TextStyle(
                            color: CoresGalaxy.texto,
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(texto,
                        style: const TextStyle(
                            color: CoresGalaxy.suave, height: 1.4)),
                    minTileHeight: 64,
                  ),
                ),
              const SizedBox(height: 8),
              _secao('Em preparação com parceiro',
                  CartaoDetalhe.emPreparacao),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: CoresGalaxy.superficie,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: CoresGalaxy.borda)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Atendimento por ticket (simulado)',
                          style: TextStyle(
                              color: CoresGalaxy.texto,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                      const SizedBox(height: 8),
                      const Text(
                          'Abre um chamado dentro do app, com protocolo. '
                          'Nunca escreve senha, código ou CPF no ticket.',
                          style: TextStyle(
                              color: CoresGalaxy.suave, height: 1.45)),
                      const SizedBox(height: 14),
                      Wrap(spacing: 10, runSpacing: 10, children: [
                        for (final a in const [
                          'Cartão',
                          'Pix',
                          'Limite',
                          'Outro'
                        ])
                          ChoiceChip(
                            label: Text(a),
                            selected: assunto == a,
                            selectedColor: CoresGalaxy.dourado,
                            backgroundColor: CoresGalaxy.superficie,
                            side: const BorderSide(
                                color: CoresGalaxy.borda),
                            labelStyle: TextStyle(
                                color: assunto == a
                                    ? CoresGalaxy.fundoEscuro
                                    : CoresGalaxy.texto,
                                fontWeight: FontWeight.w600),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            onSelected: (_) =>
                                setState(() => assunto = a),
                          ),
                      ]),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => setState(() =>
                              protocoloTicket =
                                  'GALAXY-TKT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}'),
                          icon: const Icon(Icons.support_agent_outlined),
                          label: const Text('Abrir ticket (simulado)'),
                        ),
                      ),
                      if (protocoloTicket.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                            'Ticket de $assunto aberto nesta simulação. '
                            'Protocolo: $protocoloTicket. Na conta real, '
                            'uma pessoa de verdade responde por aqui.',
                            style: const TextStyle(
                                color: CoresGalaxy.ciano, height: 1.5)),
                      ],
                    ]),
              ),
            ],
          ),
        ),
      );
}

void abrirCartaoDetalhe(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaCartaoDetalhe(),
  ));
}
