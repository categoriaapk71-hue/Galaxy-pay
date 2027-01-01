import 'package:flutter/material.dart';

import 'tema.dart';

/// Área "Seu dinheiro": comportamento financeiro em português simples,
/// ligada a metas/cofrinho e reserva de emergência. Educação geral,
/// textos e marca próprios do Galaxy Pay: sem promessa de ganho ou
/// rendimento e sem conselho financeiro personalizado de especialista
/// regulado. Protótipo simulado, sem dinheiro real.
abstract final class SeuDinheiro {
  static const aviso =
      'Isto aqui é educação financeira geral, pra te ajudar a pensar — '
      'não é conselho personalizado de especialista e não promete ganho '
      'nem rendimento. Cada família tem sua realidade: adapta as ideias '
      'ao teu bolso, sem culpa e sem pressa.';

  /// (título, texto curto, ligação com o app)
  static const dicas = <(String, String, String)>[
    (
      'Reserva de emergência: teu paraquedas',
      'Reserva é um dinheiro guardado só pra imprevisto: moto quebrou, '
          'remédio, semana sem trabalho. Começa pequeno — guardar um '
          'pouco toda semana já muda o jogo — e mira, com o tempo, '
          'alguns meses das tuas despesas essenciais.',
      'Treina no Cofrinho Galaxy: cria a meta "reserva" e guarda um '
          'valor simulado pra criar o hábito.',
    ),
    (
      'Meta com nome guarda melhor',
      'Dinheiro sem destino some. Meta com nome e prazo — "moto", '
          '"aniversário das crianças", "reserva" — segura a mão na '
          'hora de gastar por impulso.',
      'Usa Metas e cofrinho na tela inicial e acompanha no extrato.',
    ),
    (
      'Hábitos que drenam o bolso',
      'Assinatura esquecida, taxa que tu nem viu, compra por impulso '
          'no cansaço, delivery todo dia e parcelar sem olhar o total. '
          'Um por um parece pouco; juntos, comem o mês.',
      'Olha o extrato uma vez por semana e caça esses vazamentos.',
    ),
    (
      'Anota antes de gastar',
      'Quem anota enxerga. Não precisa planilha chique: lista simples '
          'do que entra, do que é fixo e do que sobra já evita o '
          'susto no fim do mês.',
      'O extrato do Galaxy Pay separa entradas, saídas, cartão e Pix '
          'pra tu enxergar rápido.',
    ),
    (
      'Comer fora e lazer sem culpa',
      'Lazer faz parte da vida. O segredo é separar um valor pra isso '
          'no orçamento — cinema, lanche com a família — e gastar esse '
          'valor tranquilo, sem invadir a reserva.',
      'Cria uma meta de lazer no cofrinho e usa só o que juntou.',
    ),
    (
      'Consumo consciente, também pras crianças',
      'Antes de comprar, pergunta: preciso mesmo? Dura? Cabe sem '
          'apertar o essencial? Ensinar criança a esperar e juntar pra '
          'um brinquedo vale mais que o brinquedo em si.',
      'Mostra o cofrinho pras crianças e junta junto com elas, nem '
          'que seja moeda.',
    ),
    (
      'Criança e dinheiro desde cedo',
      'Criança aprende vendo: falar de dinheiro em casa sem tabu, '
          'deixar ela escolher entre duas opções e guardar parte do '
          'que ganha cria adulto que não tem medo de conta.',
      'Meta em família no cofrinho vira aula prática, sem sermão.',
    ),
    (
      'Bem-estar financeiro e cabeça leve',
      'Dinheiro apertado pesa na cabeça, e cabeça cansada gasta pior: '
          'excesso de informação, trabalho sem pausa e comparação com '
          'os outros empurram pra compra por impulso. Descanso também '
          'é parte do orçamento.',
      'Tempo livre de verdade, sem tela de compra, protege o bolso e '
          'a saúde.',
    ),
    (
      'Pix na hora, pensamento antes',
      'Pix facilitou a vida de todo mundo, de todas as idades — e '
          'também facilitou gastar sem sentir. Antes de confirmar, '
          'confere valor e nome de quem recebe, com calma.',
      'No Galaxy Pay, a Órbita Segura limita o Pix fora de casa pra '
          'te proteger de impulso e de golpe.',
    ),
    (
      'Gerações aprendendo juntas',
      'Quem é mais velho ensina o valor de guardar; quem é mais novo '
          'ensina o aplicativo. Trocar esse conhecimento em família '
          'protege todo mundo de golpe e de dívida.',
      'Mostra a central Segurança digital Galaxy pra família inteira.',
    ),
  ];

  /// Resposta curta do bot; null se não reconhecer. Nunca pede dado.
  static String? respostaBot(String lower) {
    const fim = ' Mais na área Seu dinheiro, em Início > Tudo num lugar '
        'só. É educação geral, sem promessa de ganho, tá?';
    if (lower.contains('reserva de emergência') ||
        lower.contains('reserva de emergencia') ||
        lower.contains('reserva')) {
      return 'Reserva de emergência é teu paraquedas pro imprevisto: '
          'começa guardando um pouco toda semana e mira, com o tempo, '
          'alguns meses das despesas essenciais. Treina no Cofrinho '
          'Galaxy.$fim';
    }
    if (lower.contains('cofrinho') || lower.contains('meta')) {
      return 'Meta com nome guarda melhor: cria a meta no Cofrinho '
          'Galaxy (reserva, moto, lazer) e guarda um pouco por vez. '
          'Neste protótipo é simulado, sem rendimento.$fim';
    }
    if (lower.contains('gastar menos') ||
        lower.contains('economizar') ||
        lower.contains('sobrar dinheiro') ||
        lower.contains('comportamento financeiro') ||
        lower.contains('seu dinheiro') ||
        lower.contains('educação financeira') ||
        lower.contains('educacao financeira')) {
      return 'Pra sobrar: anota o que entra e o que é fixo, caça '
          'assinatura esquecida e compra por impulso no extrato, e '
          'separa um valor de lazer sem culpa.$fim';
    }
    if (lower.contains('criança') ||
        lower.contains('crianca') ||
        lower.contains('filho') ||
        lower.contains('filha')) {
      return 'Criança e dinheiro: fala do assunto sem tabu, deixa ela '
          'juntar pra algo que quer e mostra o cofrinho na prática. '
          'Esperar e guardar ensina mais que sermão.$fim';
    }
    if (lower.contains('bem-estar') ||
        lower.contains('bem estar') ||
        lower.contains('saúde financeira') ||
        lower.contains('saude financeira') ||
        lower.contains('ansiedade') ||
        lower.contains('estresse')) {
      return 'Bem-estar financeiro é cabeça leve também: descanso, '
          'menos comparação e orçamento simples ajudam a não gastar '
          'por impulso no cansaço.$fim';
    }
    if (lower.contains('comer fora') ||
        lower.contains('cinema') ||
        lower.contains('lazer') ||
        lower.contains('orçamento') ||
        lower.contains('orcamento')) {
      return 'Lazer sem culpa: separa um valor no orçamento pra comer '
          'fora ou cinema e gasta só esse valor, sem invadir a '
          'reserva.$fim';
    }
    if (lower.contains('consumo consciente') ||
        lower.contains('comprar por impulso') ||
        lower.contains('impulso')) {
      return 'Antes de comprar: preciso mesmo? Dura? Cabe sem apertar '
          'o essencial? Esperar um dia já corta muita compra por '
          'impulso.$fim';
    }
    return null;
  }
}

class PaginaSeuDinheiro extends StatelessWidget {
  const PaginaSeuDinheiro({super.key, this.aoAbrirCofrinho});
  final VoidCallback? aoAbrirCofrinho;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: CoresGalaxy.fundoEscuro,
        appBar: AppBar(
          backgroundColor: CoresGalaxy.fundoEscuro,
          foregroundColor: CoresGalaxy.texto,
          title: const Text('Seu dinheiro'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const Icon(Icons.savings_outlined,
                  color: CoresGalaxy.dourado, size: 52),
              const SizedBox(height: 12),
              const Text('Seu dinheiro',
                  style: TextStyle(
                      fontFamily: fonteTitulo,
                      fontFamilyFallback: fontesFallback,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: CoresGalaxy.texto)),
              const SizedBox(height: 8),
              const Text(
                  'Comportamento financeiro em português simples: '
                  'reserva, metas, hábitos e bem-estar, ligados ao teu '
                  'cofrinho.',
                  style:
                      TextStyle(color: CoresGalaxy.suave, height: 1.45)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: CoresGalaxy.superficie,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: CoresGalaxy.dourado)),
                child: const Text(SeuDinheiro.aviso,
                    style: TextStyle(
                        color: CoresGalaxy.texto, height: 1.5)),
              ),
              const SizedBox(height: 20),
              for (final (titulo, textoDica, ligacao) in SeuDinheiro.dicas)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: CoresGalaxy.superficie,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoresGalaxy.borda)),
                  child: ExpansionTile(
                    iconColor: CoresGalaxy.dourado,
                    collapsedIconColor: CoresGalaxy.ciano,
                    leading: const Icon(Icons.lightbulb_outline,
                        color: CoresGalaxy.ciano),
                    title: Text(titulo,
                        style: const TextStyle(
                            color: CoresGalaxy.texto,
                            fontWeight: FontWeight.w600)),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('$textoDica\n\nNo app: $ligacao',
                              style: const TextStyle(
                                  color: CoresGalaxy.suave, height: 1.5)),
                        ),
                      ),
                    ],
                  ),
                ),
              if (aoAbrirCofrinho != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      aoAbrirCofrinho!();
                    },
                    icon: const Icon(Icons.savings_outlined),
                    label: const Text('Abrir meu cofrinho (simulado)'),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Text('Teu dinheiro, tua órbita. 🚀',
                  style: TextStyle(
                      color: CoresGalaxy.dourado,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
}

void abrirSeuDinheiro(BuildContext context, {VoidCallback? aoAbrirCofrinho}) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PaginaSeuDinheiro(aoAbrirCofrinho: aoAbrirCofrinho),
  ));
}
