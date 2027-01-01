import 'package:flutter/material.dart';

import 'privacidade_seguranca.dart';
import 'seguranca_digital.dart';
import 'tema.dart';

/// "Conhecer o Galaxy Pay": hero, segmentos, cartão, grade de
/// produtos, novidades, segurança em camadas e canais — estrutura
/// genérica de apresentação, marca e textos próprios Galaxy.
/// Honesto: protótipo simulado, sem dinheiro real, sem promessa de
/// rendimento/crédito e SEM prova social inventada (nada de milhões
/// de clientes: estamos começando e número aqui só entra se for real
/// e verificável).
abstract final class ConhecerGalaxy {
  static const contato = 'categoriaapk71@gmail.com';

  static const hero =
      'Teu dinheiro, tua órbita. Conta digital pensada pra quem trabalha '
      'na rua e por conta própria: mototáxi, motoboy, entregador, '
      'autônomo. Hoje estamos em protótipo simulado, sem dinheiro real '
      'e ainda sem banco licenciado — a conta de verdade só abre com '
      'parceiro autorizado pelo Banco Central e contrato assinado.';

  static const segmentos = <(String, String)>[
    (
      'Trabalhador e autônomo',
      'Receber no Pix e no QR com gorjeta, cartão pré-pago sem '
          'anuidade e sem fatura, cofrinho pra meta e reserva. É o '
          'coração do Galaxy Pay.',
    ),
    (
      'Família',
      'Organizar o dinheiro de casa, meta em família no cofrinho e '
          'educação financeira simples na área Seu dinheiro.',
    ),
    (
      'Empresa e MEI (em preparação)',
      'Conta pra MEI e pequena empresa está em preparação, ainda sem '
          'data e sem promessa. Quando existir, será com parceiro '
          'autorizado e condições escritas antes de tu aceitar.',
    ),
  ];

  static const cartao =
      'Cartão pré-pago grátis, sem anuidade, sem fatura e com segunda '
      'via grátis no plano do lançamento. Três estilos pra escolher: '
      'Nebulosa, Eclipse e Órbita (a do buraco negro TON 618). Virtual '
      'pra compra online e físico pra rua, bloqueio na hora na aba '
      'Cartão. Neste protótipo, tudo simulado.';

  static const produtos = <(String, String)>[
    ('Pix e QR com gorjeta', 'Receber do cliente na hora, com gorjeta.'),
    ('Cartão pré-pago', 'Virtual e físico, limite do teu jeito.'),
    ('Metas e cofrinho', 'Reserva e objetivo com nome, sem rendimento '
        'prometido.'),
    ('Órbita Segura', 'Limite menor fora do Wi-Fi de confiança.'),
    ('Segurança digital', 'Guia de golpes em português simples.'),
    ('Indicação', 'No lançamento, indicar amigo vale recompensa com '
        'regras publicadas antes.'),
    ('Seu dinheiro', 'Comportamento financeiro sem juridiquês.'),
    ('Galaxy Coin', 'Pontos do Galaxy Pay no plano do lançamento, com '
        'regras claras quando existir.'),
  ];

  static const novidades =
      'Novidades desta versão: Tudo num lugar só na tela inicial, '
      'Órbita Segura, notificações por canal, guia de celular roubado, '
      'central Segurança digital Galaxy, área Seu dinheiro, Pix por '
      'aproximação simulado e modalidades do Pix com agendado e '
      'automático simulados.';

  static const segurancaCamadas =
      'Segurança em camadas: desbloqueio do aparelho, Órbita Segura '
      'fora de casa, bloqueio de cartão na hora, avisos do teu jeito, '
      'central de golpes e a regra número um — a gente nunca pede tua '
      'senha, código, CPF completo ou cartão. Sem promessa de proteção '
      'absoluta: cuidado dos dois lados.';

  static const canais =
      'Canais de atendimento nossos: robozinho e pessoa real com '
      'protocolo aqui na aba Ajuda, e e-mail oficial $contato. '
      'Atendimento em Libras está em preparação, ainda não disponível '
      '— a gente avisa aqui quando estiver. Desconfia de qualquer '
      'outro canal pedindo dado teu em nome do Galaxy Pay.';

  static const provaSocial =
      'Prova social honesta: estamos começando, em protótipo, e não '
      'vamos inventar número de cliente. Quando houver número real e '
      'verificável, ele aparece aqui.';

  static String? respostaBot(String lower) {
    const fim = ' Vê mais em Início > Tudo num lugar só > Conhecer o '
        'Galaxy.';
    if (lower.contains('libras')) {
      return 'Atendimento em Libras está em preparação no Galaxy Pay, '
          'ainda não disponível. Hoje o atendimento é pelo robozinho, '
          'pessoa real com protocolo na aba Ajuda e e-mail '
          '$contato.$fim';
    }
    if (lower.contains('empresa') ||
        lower.contains('mei') ||
        lower.contains('conta pj') ||
        lower.contains('pessoa jurídica') ||
        lower.contains('pessoa juridica')) {
      return 'Conta pra empresa e MEI está em preparação, sem data e '
          'sem promessa. Hoje o foco é trabalhador e autônomo, em '
          'protótipo simulado.$fim';
    }
    if (lower.contains('canais') ||
        lower.contains('canal de atendimento') ||
        lower.contains('telefone de vocês') ||
        lower.contains('telefone de voces')) {
      return '$canais$fim';
    }
    if (lower.contains('autônomo') ||
        lower.contains('autonomo') ||
        lower.contains('mototáxi') ||
        lower.contains('mototaxi') ||
        lower.contains('motoboy') ||
        lower.contains('segmento')) {
      return 'O Galaxy Pay é pensado pra trabalhador e autônomo — '
          'mototáxi, motoboy, entregador: Pix e QR com gorjeta, cartão '
          'pré-pago sem anuidade e cofrinho pra meta. Hoje é protótipo '
          'simulado.$fim';
    }
    if (lower.contains('novidade')) {
      return '$novidades$fim';
    }
    if (lower.contains('lista de espera')) {
      return 'A lista de espera fica no site/base do Galaxy Pay e '
          'guarda só nome, WhatsApp ou e-mail, profissão e indicação '
          'opcional — nada de CPF ou senha. Aqui no app tu testa a '
          'conta simulada.$fim';
    }
    return null;
  }
}

class PaginaConhecerGalaxy extends StatelessWidget {
  const PaginaConhecerGalaxy({super.key});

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
          title: const Text('Conhecer o Galaxy Pay'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const Text('Teu dinheiro, tua órbita. 🚀',
                  style: TextStyle(
                      fontFamily: fonteTitulo,
                      fontFamilyFallback: fontesFallback,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: CoresGalaxy.texto)),
              const SizedBox(height: 12),
              const Text(ConhecerGalaxy.hero,
                  style: TextStyle(
                      color: CoresGalaxy.texto, fontSize: 16, height: 1.5)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: CoresGalaxy.superficie,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: CoresGalaxy.dourado)),
                child: const Text(
                    'Como entrar hoje: aqui no aplicativo tu cria a '
                    'conta de teste simulada, com dados fictícios, e '
                    'testa tudo. Pra ser avisado do lançamento de '
                    'verdade, entra na lista de espera no site/base do '
                    'Galaxy Pay — só nome, WhatsApp ou e-mail, '
                    'profissão e indicação opcional.',
                    style: TextStyle(
                        color: CoresGalaxy.texto, height: 1.5)),
              ),
              const SizedBox(height: 24),
              const Text('Pra cada momento, um perfil',
                  style: TextStyle(
                      color: CoresGalaxy.texto,
                      fontWeight: FontWeight.bold,
                      fontSize: 20)),
              const SizedBox(height: 12),
              for (final (titulo, texto) in ConhecerGalaxy.segmentos)
                _secao(titulo, texto),
              _secao('Cartão pré-pago grátis', ConhecerGalaxy.cartao),
              const Text('Tudo que o Galaxy Pay prepara pra ti',
                  style: TextStyle(
                      color: CoresGalaxy.texto,
                      fontWeight: FontWeight.bold,
                      fontSize: 20)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  for (final (titulo, texto) in ConhecerGalaxy.produtos)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: CoresGalaxy.superficie,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: CoresGalaxy.borda)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(titulo,
                                style: const TextStyle(
                                    color: CoresGalaxy.ciano,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Expanded(
                                child: Text(texto,
                                    style: const TextStyle(
                                        color: CoresGalaxy.suave,
                                        height: 1.35))),
                          ]),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              _secao('Novidades Galaxy', ConhecerGalaxy.novidades),
              _secao('Segurança em camadas',
                  ConhecerGalaxy.segurancaCamadas),
              _secao('Canais de atendimento', ConhecerGalaxy.canais),
              _secao('Sem número inventado', ConhecerGalaxy.provaSocial),
              const Text('Ajuda e documentos',
                  style: TextStyle(
                      color: CoresGalaxy.texto,
                      fontWeight: FontWeight.bold,
                      fontSize: 20)),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.privacy_tip_outlined,
                    color: CoresGalaxy.ciano),
                title: const Text('Política de privacidade',
                    style: TextStyle(color: CoresGalaxy.texto)),
                trailing: const Icon(Icons.chevron_right,
                    color: CoresGalaxy.suave),
                onTap: () => abrirPrivacidade(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.shield_outlined,
                    color: CoresGalaxy.dourado),
                title: const Text('Termos de segurança',
                    style: TextStyle(color: CoresGalaxy.texto)),
                trailing: const Icon(Icons.chevron_right,
                    color: CoresGalaxy.suave),
                onTap: () => abrirSeguranca(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.security_outlined,
                    color: CoresGalaxy.ciano),
                title: const Text('Segurança digital Galaxy',
                    style: TextStyle(color: CoresGalaxy.texto)),
                trailing: const Icon(Icons.chevron_right,
                    color: CoresGalaxy.suave),
                onTap: () => abrirSegurancaDigital(context),
              ),
              const SizedBox(height: 16),
              const Text(
                  'Galaxy Pay em protótipo simulado, ainda não é banco '
                  'licenciado. Contato oficial: '
                  '${ConhecerGalaxy.contato}',
                  style: TextStyle(
                      color: CoresGalaxy.suave, height: 1.45)),
            ],
          ),
        ),
      );
}

void abrirConhecerGalaxy(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaConhecerGalaxy(),
  ));
}
