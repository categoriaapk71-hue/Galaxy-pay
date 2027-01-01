import 'package:flutter/material.dart';

import 'tema.dart';

/// Central "Segurança digital Galaxy": guias de golpe em português
/// simples (o que é, sinal de alerta, o que fazer). Estrutura genérica
/// de educação antifraude, textos e marca próprios do Galaxy Pay.
/// Protótipo simulado, sem dinheiro real e sem promessa de proteção
/// absoluta: segurança é trabalho dos dois lados.
abstract final class SegurancaDigital {
  static const contato = 'categoriaapk71@gmail.com';

  static const destaque =
      'O Galaxy Pay NUNCA liga, manda mensagem ou pede tua senha, código '
      'de confirmação, CPF completo ou número de cartão. Nem o robozinho. '
      'Se alguém disser que é da "central", do "suporte" ou do "setor de '
      'segurança" pedindo isso — mesmo com nosso nome, logo ou um número '
      'parecido com o oficial — é golpe. Desliga, não clica em link '
      'nenhum e confere dentro do app ou no canal oficial $contato.';

  static const caiuEmGolpe =
      'Caiu em golpe? Faz em 3 passos, rápido: 1) bloqueia cartão e conta '
      '(aqui é na aba Cartão) e avisa todas as instituições onde tu tem '
      'dinheiro ou cartão; 2) guarda provas (prints, comprovantes, '
      'número de quem te chamou) sem apagar a conversa; 3) faz boletim '
      'de ocorrência. Aqui no Galaxy Pay, chama o robozinho na aba '
      'Ajuda: ele te passa pra uma pessoa real com número de protocolo. '
      'Nunca passa senha ou código nesse processo.';

  static const dicasOficiais =
      'Dicas oficiais de fora do Galaxy Pay, de graça: o BC Protege+, do '
      'Banco Central, deixa tu bloquear teu CPF pra abertura de conta em '
      'teu nome sem tu saber — ativa pelo gov.br. O Celular Seguro, do '
      'Ministério da Justiça, ajuda a bloquear aparelho, linha e '
      'aplicativos de banco quando o celular é roubado — baixa só da '
      'loja oficial do teu aparelho. São serviços do governo, não do '
      'Galaxy Pay, e nenhum deles pede tua senha de banco.';

  /// (título, o que é, sinal de alerta, o que fazer)
  static const golpes = <(String, String, String, String)>[
    (
      'Falsa central de atendimento',
      'Golpista liga ou manda mensagem fingindo ser a central do banco, '
          'diz que houve compra estranha e pede senha, código ou Pix pra '
          '"conta segura".',
      'Pressa, medo e pedido de senha/código. Banco de verdade nunca '
          'pede isso, e não existe conta segura de terceiro.',
      'Desliga na hora. Liga tu mesmo pro número oficial do verso do '
          'cartão ou abre o app oficial. Nunca faz Pix a pedido de '
          'quem te ligou.',
    ),
    (
      'Engenharia social',
      'O golpe não ataca o sistema, ataca a pessoa: o golpista usa '
          'informação tua (nome, banco, compra recente) pra parecer '
          'confiável e te convencer a entregar código ou dinheiro.',
      'A pessoa sabe coisas de ti, mas pede segredo e urgência: "não '
          'conta pra ninguém", "resolve agora".',
      'Para, respira e confere por outro canal oficial antes de '
          'qualquer pagamento. Informação tua na boca de estranho não '
          'prova nada.',
    ),
    (
      'Phishing: e-mail e site falso',
      'Mensagem com link pra site igualzinho ao do banco, pedindo login '
          'e senha. Ao digitar, tu entrega teus dados pro golpista.',
      'Link estranho, erro de português, ameaça de bloquear a conta e '
          'pedido pra "confirmar dados".',
      'Não clica. Abre o aplicativo oficial direto, sem link. Confere '
          'o endereço do site letra por letra.',
    ),
    (
      'Vishing: ligação falsa',
      'É o phishing por voz: ligação de "banco", "operadora" ou '
          '"polícia" pedindo código que chegou por SMS ou instalando '
          'aplicativo de acesso remoto.',
      'Pedem o código do SMS, tua senha ou pra instalar aplicativo '
          'que eles indicam.',
      'Nunca passa código de SMS pra ninguém e não instala aplicativo '
          'a pedido de quem ligou. Desliga e confere no canal oficial.',
    ),
    (
      'Smishing, SMS e 0800 falso',
      'SMS ou WhatsApp avisando compra ou bloqueio, com número 0800 ou '
          'link pra tu "cancelar". O número é do golpista.',
      'Mensagem inesperada com link ou telefone pra ligar correndo.',
      'Não liga pro número da mensagem e não clica no link. Usa o '
          'número oficial do cartão ou o app.',
    ),
    (
      'Loja falsa e compra online',
      'Site ou perfil com preço bom demais, que só aceita Pix e some '
          'depois do pagamento.',
      'Preço muito abaixo do normal, pressa, só Pix, sem CNPJ, sem '
          'endereço e comentários desligados.',
      'Pesquisa a loja antes, confere CNPJ e reputação, desconfia de '
          'oferta milagrosa e prefere pagar dentro de plataforma '
          'conhecida.',
    ),
    (
      'Comprovante de Pix falso',
      'Comprador mostra imagem de comprovante editada e leva o produto '
          'sem o dinheiro cair.',
      'A pessoa tem pressa de sair e só mostra a foto do comprovante.',
      'Comprovante não é pagamento: confere o saldo e o extrato dentro '
          'do teu app antes de entregar qualquer coisa. Imagem se '
          'edita em minutos.',
    ),
    (
      'Pix em dobro, tabela e vídeo milagroso',
      'Prometem devolver o dobro do Pix que tu enviar, com tabela de '
          'valores ou vídeo em rede social mostrando "prova".',
      'Ganho garantido e rápido só por enviar dinheiro primeiro.',
      'Não envia. Nenhum banco multiplica Pix. Se parece bom demais, '
          'é golpe — denuncia o vídeo e o perfil.',
    ),
    (
      'Chave Pix compartilhada sem cuidado',
      'Chave Pix é dado teu: CPF e celular como chave expõem informação '
          'que golpista usa pra montar outros golpes.',
      'Estranho pedindo tua chave junto com nome completo, banco e '
          'outros dados.',
      'Compartilha a chave só com quem vai te pagar e prefere chave '
          'aleatória quando der. Nunca manda senha ou código junto.',
    ),
    (
      'Golpe da maquininha',
      'Na entrega ou na rua, a maquininha mostra valor maior, visor '
          'quebrado/escondido ou trocam teu cartão na hora de devolver.',
      'Visor não dá pra ler, pressa do entregador e valor diferente do '
          'combinado.',
      'Confere o valor no visor antes de digitar a senha, cobre o '
          'teclado e confere se o cartão devolvido é o teu, com teu nome.',
    ),
    (
      'Taxa pra liberar cartão ou empréstimo',
      'Pedem Pix de "taxa", "seguro" ou "depósito de garantia" pra '
          'liberar cartão, limite ou empréstimo aprovado.',
      'Crédito aprovado fácil demais, mas só depois de tu pagar algo.',
      'Não paga. Instituição séria desconta custo do próprio contrato, '
          'nunca pede Pix adiantado pra liberar. Aqui no Galaxy Pay, '
          'empréstimo e cartão nunca têm taxa de liberação.',
    ),
    (
      'Falsa empresa, órgão ou conta PJ',
      'Mensagem em nome de empresa, prefeitura, banco ou órgão público '
          'pedindo pagamento ou dado pra "regularizar" algo.',
      'Cobrança inesperada, link de pagamento e ameaça de multa ou '
          'bloqueio imediato.',
      'Confere no site ou aplicativo oficial do órgão, digitando o '
          'endereço tu mesmo. Não paga pelo link da mensagem.',
    ),
    (
      'Fiscalização do Pix e da Receita',
      'Ameaçam bloquear teu CPF ou cobrar multa porque o Pix seria '
          '"fiscalizado" e tu teria imposto atrasado.',
      'Medo e urgência, com boleto ou Pix pra "regularizar" na hora.',
      'Receita Federal não cobra por mensagem nem bloqueia Pix assim. '
          'Confere tua situação só no gov.br ou no site oficial.',
    ),
    (
      'Saque, resgate ou benefício falso',
      'Avisam que tu tem dinheiro esquecido, benefício ou resgate pra '
          'sacar, pedindo dado ou taxa pra liberar.',
      'Dinheiro caindo do céu, link estranho e pedido de senha.',
      'Consulta valores a receber só nos canais oficiais do governo e '
          'do Banco Central, sem pagar taxa pra ninguém.',
    ),
    (
      'Restituição do INSS falsa',
      'Mensagem promete restituição ou revisão de benefício do INSS '
          'mediante pagamento ou envio de documentos por link.',
      'Promessa de valor alto, pressa e pedido de dado bancário.',
      'INSS só atende pelo Meu INSS e canais oficiais, de graça. Não '
          'manda documento nem senha por link de mensagem.',
    ),
    (
      'Renegociação de dívida falsa',
      'Usam nome de programa de renegociação de dívidas pra oferecer '
          'desconto enorme com pagamento por Pix pra pessoa física.',
      'Desconto bom demais e boleto/Pix em nome de estranho.',
      'Renegocia só no canal oficial do programa ou direto com quem tu '
          'deve, conferindo o nome de quem recebe antes de pagar.',
    ),
    (
      'Celular clonado',
      'Golpista assume teu número ou tuas contas e pede dinheiro pros '
          'teus contatos fingindo ser tu.',
      'Contato pedindo Pix urgente de número novo, ou teu chip para de '
          'funcionar do nada.',
      'Avisa família e amigos por outro canal, troca senhas, liga pra '
          'operadora e faz boletim. Combina uma palavra-código com a '
          'família pra pedido de dinheiro.',
    ),
    (
      'Aparelho, pastas e reconhecimento facial',
      'Celular sem trava, foto de documento na galeria e aplicativo de '
          'banco aberto facilitam o estrago se o aparelho for roubado.',
      'Aparelho desbloqueado na mão de estranho e senha anotada em '
          'foto ou bloco de notas.',
      'Usa trava de tela e biometria/reconhecimento facial, pasta '
          'segura pros aplicativos de banco, não guarda foto de cartão '
          'nem senha no aparelho e mantém o limite baixo fora de casa '
          'com a Órbita Segura.',
    ),
    (
      'Carteira digital',
      'Carteira digital no celular é prática, mas com aparelho '
          'desbloqueado o pagamento sai sem senha.',
      'Celular emprestado desbloqueado e compra por aproximação sem '
          'confirmar valor.',
      'Mantém trava de tela forte, confere o valor antes de aproximar '
          'e bloqueia a carteira no app se perder o aparelho.',
    ),
    (
      'Festa, rua e Carnaval',
      'Multidão facilita furto de celular e golpe da maquininha com '
          'valor trocado.',
      'Vendedor com pressa, visor escondido e celular solto no bolso '
          'de trás.',
      'Leva só o necessário, limite baixo, celular bem guardado e '
          'confere o valor na maquininha antes de pagar.',
    ),
    (
      'Caiu em golpe: 3 passos',
      'Mesmo com cuidado, golpe acontece. O que importa é agir rápido '
          'pra limitar o prejuízo.',
      'Dinheiro saiu, código foi passado ou dado foi entregue.',
      caiuEmGolpe,
    ),
  ];

  /// Resposta curta do bot por palavra-chave; null se não reconhecer.
  /// Nunca pede dado sensível e sempre aponta a central.
  static String? respostaBot(String lower) {
    const fim = ' Guia completo em Ajuda > Segurança digital Galaxy. '
        'Nunca me manda senha, código ou CPF, tá?';
    if (lower.contains('falsa central') ||
        lower.contains('central de atendimento') ||
        lower.contains('conta segura')) {
      return '$destaque$fim';
    }
    if (lower.contains('comprovante')) {
      return 'Comprovante de Pix pode ser imagem editada. Não entrega '
          'nada só pela foto: confere saldo e extrato dentro do teu app '
          'antes.$fim';
    }
    if (lower.contains('pix em dobro') ||
        lower.contains('tabela do pix') ||
        lower.contains('dobrar') ||
        lower.contains('youtube')) {
      return 'Pix em dobro não existe: quem pede pra tu enviar primeiro '
          'prometendo o dobro é golpe, mesmo com vídeo "provando". Não '
          'envia e denuncia.$fim';
    }
    if (lower.contains('maquininha')) {
      return 'Golpe da maquininha: confere o valor no visor antes de '
          'digitar a senha, cobre o teclado e confere se o cartão '
          'devolvido é o teu. Visor escondido ou pressa = para.$fim';
    }
    if (lower.contains('loja falsa') ||
        lower.contains('loja') ||
        lower.contains('compra online') ||
        lower.contains('site falso')) {
      return 'Loja falsa: preço bom demais, só Pix e pressa são sinal '
          'de golpe. Confere CNPJ e reputação antes e prefere '
          'plataforma conhecida.$fim';
    }
    if (lower.contains('phishing')) {
      return 'Phishing é mensagem com link pra site falso igual ao do '
          'banco. Não clica: abre o aplicativo oficial direto.$fim';
    }
    if (lower.contains('vishing')) {
      return 'Vishing é golpe por ligação: pedem código do SMS ou pra '
          'instalar aplicativo. Nunca passa código e desliga.$fim';
    }
    if (lower.contains('smishing') ||
        lower.contains('sms') ||
        lower.contains('0800')) {
      return 'SMS ou WhatsApp com link ou 0800 pra "cancelar compra" '
          'costuma ser golpe. Não liga pro número da mensagem: usa o '
          'app ou o número oficial do cartão.$fim';
    }
    if (lower.contains('engenharia social')) {
      return 'Engenharia social ataca a pessoa, não o sistema: usam '
          'informação tua pra parecer confiável e pedem segredo e '
          'pressa. Para e confere no canal oficial.$fim';
    }
    if (lower.contains('taxa') &&
        (lower.contains('emprést') ||
            lower.contains('emprest') ||
            lower.contains('cartão') ||
            lower.contains('cartao') ||
            lower.contains('liberar'))) {
      return 'Taxa pra liberar cartão ou empréstimo é golpe: ninguém '
          'sério pede Pix adiantado pra liberar crédito. Não paga.$fim';
    }
    if (lower.contains('clonado') || lower.contains('clonaram')) {
      return 'Celular clonado: avisa família por outro canal, troca '
          'senhas, liga pra operadora e faz boletim. Combina palavra-'
          'código com a família pra pedido de dinheiro.$fim';
    }
    if (lower.contains('protege') || lower.contains('bloquear cpf') ||
        lower.contains('bloquear o cpf')) {
      return 'BC Protege+ é do Banco Central: pelo gov.br tu bloqueia '
          'teu CPF pra abertura de conta em teu nome sem tu saber. É '
          'grátis e não pede senha de banco.$fim';
    }
    if (lower.contains('celular seguro')) {
      return 'Celular Seguro é do Ministério da Justiça e ajuda a '
          'bloquear aparelho, linha e apps de banco no roubo. Baixa só '
          'da loja oficial.$fim';
    }
    if (lower.contains('receita') || lower.contains('fiscaliza')) {
      return 'Fiscalização do Pix por mensagem é golpe: a Receita não '
          'cobra nem bloqueia assim. Confere só no gov.br.$fim';
    }
    if (lower.contains('inss') || lower.contains('restitui')) {
      return 'Restituição do INSS por link é golpe: o INSS atende de '
          'graça pelo Meu INSS e canais oficiais. Não manda documento '
          'nem senha.$fim';
    }
    if (lower.contains('desenrola') || lower.contains('renegocia')) {
      return 'Renegociação falsa usa nome de programa oficial e pede '
          'Pix pra estranho. Renegocia só no canal oficial, conferindo '
          'quem recebe.$fim';
    }
    if (lower.contains('chave pix')) {
      return 'Chave Pix compartilha só com quem vai te pagar, de '
          'preferência chave aleatória. CPF e celular como chave expõem '
          'dado teu. Nunca manda senha junto.$fim';
    }
    if (lower.contains('carteira digital')) {
      return 'Carteira digital com celular desbloqueado paga sem senha: '
          'mantém trava forte, confere o valor e bloqueia no app se '
          'perder o aparelho.$fim';
    }
    if (lower.contains('carnaval') || lower.contains('festa')) {
      return 'Na festa e na rua: limite baixo, celular bem guardado e '
          'olho no valor da maquininha antes de pagar.$fim';
    }
    if (lower.contains('caí') ||
        lower.contains('cai num') ||
        lower.contains('caiu em golpe') ||
        lower.contains('fui enganado') ||
        lower.contains('fui roubado')) {
      return '$caiuEmGolpe$fim';
    }
    return null;
  }
}

class PaginaSegurancaDigital extends StatefulWidget {
  const PaginaSegurancaDigital({super.key});
  @override
  State<PaginaSegurancaDigital> createState() =>
      _PaginaSegurancaDigitalState();
}

class _PaginaSegurancaDigitalState extends State<PaginaSegurancaDigital> {
  String busca = '';

  @override
  Widget build(BuildContext context) {
    final termo = busca.trim().toLowerCase();
    final lista = SegurancaDigital.golpes
        .where((g) =>
            termo.isEmpty ||
            '${g.$1} ${g.$2} ${g.$3} ${g.$4}'.toLowerCase().contains(termo))
        .toList();
    return Scaffold(
      backgroundColor: CoresGalaxy.fundoEscuro,
      appBar: AppBar(
        backgroundColor: CoresGalaxy.fundoEscuro,
        foregroundColor: CoresGalaxy.texto,
        title: const Text('Segurança digital Galaxy'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            const Text('Segurança digital Galaxy',
                style: TextStyle(
                    fontFamily: fonteTitulo,
                    fontFamilyFallback: fontesFallback,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: CoresGalaxy.texto)),
            const SizedBox(height: 8),
            const Text(
                'Guia de golpes em português simples: o que é, sinal de '
                'alerta e o que fazer. Sem promessa de proteção absoluta '
                '— segurança é trabalho dos dois lados.',
                style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: CoresGalaxy.superficie,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CoresGalaxy.dourado)),
              child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.warning_amber_outlined,
                          color: CoresGalaxy.dourado, size: 26),
                      SizedBox(width: 12),
                      Expanded(
                          child: Text('Falsa central: a regra número um',
                              style: TextStyle(
                                  color: CoresGalaxy.texto,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17))),
                    ]),
                    SizedBox(height: 10),
                    Text(SegurancaDigital.destaque,
                        style: TextStyle(
                            color: CoresGalaxy.texto, height: 1.5)),
                  ]),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => busca = v),
              style: const TextStyle(color: CoresGalaxy.texto),
              decoration: const InputDecoration(
                labelText: 'Buscar golpe (ex.: maquininha, SMS, Pix)',
                labelStyle: TextStyle(color: CoresGalaxy.suave),
                prefixIcon: Icon(Icons.search, color: CoresGalaxy.ciano),
              ),
            ),
            const SizedBox(height: 16),
            if (lista.isEmpty)
              const Text(
                  'Nada com esse nome por aqui. Tenta outra palavra ou '
                  'chama o robozinho na aba Ajuda.',
                  style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
            for (final (titulo, oQueE, sinal, fazer) in lista)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                    color: CoresGalaxy.superficie,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CoresGalaxy.borda)),
                child: ExpansionTile(
                  iconColor: CoresGalaxy.dourado,
                  collapsedIconColor: CoresGalaxy.ciano,
                  leading: const Icon(Icons.shield_outlined,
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
                        child: Text(
                            'O que é: $oQueE\n\n'
                            'Sinal de alerta: $sinal\n\n'
                            'O que fazer: $fazer',
                            style: const TextStyle(
                                color: CoresGalaxy.suave, height: 1.5)),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: CoresGalaxy.superficie,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CoresGalaxy.borda)),
              child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dicas oficiais: BC Protege+ e Celular Seguro',
                        style: TextStyle(
                            color: CoresGalaxy.texto,
                            fontWeight: FontWeight.bold,
                            fontSize: 17)),
                    SizedBox(height: 10),
                    Text(SegurancaDigital.dicasOficiais,
                        style: TextStyle(
                            color: CoresGalaxy.texto, height: 1.5)),
                    SizedBox(height: 16),
                    Text('Caiu em golpe?',
                        style: TextStyle(
                            color: CoresGalaxy.texto,
                            fontWeight: FontWeight.bold,
                            fontSize: 17)),
                    SizedBox(height: 10),
                    Text(SegurancaDigital.caiuEmGolpe,
                        style: TextStyle(
                            color: CoresGalaxy.texto, height: 1.5)),
                  ]),
            ),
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
}

void abrirSegurancaDigital(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaSegurancaDigital(),
  ));
}
