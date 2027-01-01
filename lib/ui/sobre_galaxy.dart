import 'package:flutter/material.dart';

import 'conhecer_galaxy.dart';
import 'privacidade_seguranca.dart';
import 'tema.dart';

/// "Sobre a Galaxy Pay": missão, quem somos, tecnologia, fase atual,
/// valores e canais. Textos próprios, números só reais — sem inventar
/// cliente, lucro ou tamanho. Protótipo em desenvolvimento, ainda não
/// é banco licenciado.
abstract final class SobreGalaxy {
  static const contato = 'categoriaapk71@gmail.com';

  static const missao =
      'Nossa missão é dinheiro simples pra quem trabalha: trabalhador e '
      'autônomo — mototáxi, motoboy, entregador, quem faz bico e quem '
      'tem o próprio negócio pequeno — recebendo, guardando e pagando '
      'sem complexidade, sem letra miúda e em português simples. Teu '
      'dinheiro, tua órbita.';

  static const quemSomos =
      'A Galaxy Pay nasceu em 31/12/2026, no Rio de Janeiro, criada '
      'pelo fundador Kleyson a partir de uma conversa sobre segurança '
      'de banco: em vez de só falar do problema, ele decidiu construir '
      'a solução do jeito dele — conta grátis, Pix, cartão pré-pago '
      'sem anuidade e cobrança por QR com gorjeta pra quem vive da '
      'rua. Hoje é um protótipo em desenvolvimento, testado no '
      'celular, passo a passo.';

  static const tecnologia =
      'Tecnologia leve, feita pra celular simples: aplicativo rápido '
      'em aparelho com pouca memória, segurança em camadas '
      '(desbloqueio do aparelho, Órbita Segura fora de casa, bloqueio '
      'de cartão na hora, avisos do teu jeito e central de golpes) e '
      'a regra número um — nunca pedimos senha, código, CPF completo '
      'ou cartão. Chave de parceiro, quando existir, fica só no '
      'servidor, nunca dentro do aplicativo.';

  static const faseAtual =
      'Fase atual, sem maquiagem: protótipo simulado, sem dinheiro '
      'real e ainda sem banco licenciado. Estamos buscando parceiro '
      'autorizado pelo Banco Central, com contrato e conta '
      'individualizada pra cada cliente, antes de qualquer conta de '
      'verdade abrir. Número aqui só entra se for real e verificável: '
      'nada de cliente, lucro ou tamanho inventado.';

  static const valores =
      'Nossos valores: verdade antes de propaganda (se é simulado, a '
      'gente diz que é simulado), português simples, preço claro antes '
      'de aceitar, segurança dos dois lados e respeito por quem '
      'trabalha na rua. Sem promessa de ganho fácil, sem taxa '
      'escondida e sem letra miúda.';

  static const canais =
      'Fala com a gente: robozinho e pessoa real com protocolo na aba '
      'Ajuda, e e-mail oficial $contato. Atendimento em Libras está em '
      'preparação. Desconfia de qualquer outro canal pedindo dado teu '
      'em nosso nome.';

  static String? respostaBot(String lower) {
    const fim = ' Página completa no botão Sobre, no canto inferior '
        'direito da tela inicial.';
    if (lower.contains('sobre a galaxy') ||
        lower.contains('sobre o galaxy') ||
        lower.contains('quem criou') ||
        lower.contains('quem é o fundador') ||
        lower.contains('quem e o fundador') ||
        lower.contains('fundador') ||
        lower.contains('quem somos')) {
      return '$quemSomos$fim';
    }
    if (lower.contains('missão') || lower.contains('missao')) {
      return '$missao$fim';
    }
    if (lower.contains('valores da galaxy') ||
        lower.contains('valores do galaxy')) {
      return '$valores$fim';
    }
    return null;
  }
}

class PaginaSobreGalaxy extends StatelessWidget {
  const PaginaSobreGalaxy({super.key});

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
          title: const Text('Sobre a Galaxy Pay'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const Text('Sobre a Galaxy Pay',
                  style: TextStyle(
                      fontFamily: fonteTitulo,
                      fontFamilyFallback: fontesFallback,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: CoresGalaxy.texto)),
              const SizedBox(height: 8),
              const Text('Teu dinheiro, tua órbita. 🚀',
                  style: TextStyle(
                      color: CoresGalaxy.dourado,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
              const SizedBox(height: 20),
              _secao('Nossa missão', SobreGalaxy.missao),
              _secao('Quem somos', SobreGalaxy.quemSomos),
              _secao('Tecnologia e segurança', SobreGalaxy.tecnologia),
              _secao('Fase atual, sem maquiagem', SobreGalaxy.faseAtual),
              _secao('Nossos valores', SobreGalaxy.valores),
              _secao('Canais de atendimento', SobreGalaxy.canais),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.rocket_launch_outlined,
                    color: CoresGalaxy.ciano),
                title: const Text('Conhecer o Galaxy Pay',
                    style: TextStyle(color: CoresGalaxy.texto)),
                subtitle: const Text(
                    'Segmentos, cartão, produtos e novidades.',
                    style: TextStyle(color: CoresGalaxy.suave)),
                trailing: const Icon(Icons.chevron_right,
                    color: CoresGalaxy.suave),
                onTap: () => abrirConhecerGalaxy(context),
              ),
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
              const SizedBox(height: 16),
              const Text(
                  'Galaxy Pay em protótipo simulado, ainda não é banco '
                  'licenciado. Contato oficial: ${SobreGalaxy.contato}',
                  style: TextStyle(
                      color: CoresGalaxy.suave, height: 1.45)),
            ],
          ),
        ),
      );
}

void abrirSobreGalaxy(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaSobreGalaxy(),
  ));
}
