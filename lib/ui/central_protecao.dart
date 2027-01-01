import 'package:flutter/material.dart';

import '../data/cache_local.dart';
import '../data/conta.dart';
import 'tema.dart';

/// Central de Proteção Galaxy + Roubaram meu celular + Denunciar
/// golpe + Ajuda e Segurança. Textos próprios, protótipo simulado,
/// sem dinheiro real. Compromisso antifraude SEM reivindicar selo:
/// é meta futura, não certificação atual.
abstract final class CentralProtecao {
  static const contato = 'categoriaapk71@gmail.com';

  static const compromisso =
      'Nosso compromisso antifraude: educação clara, bloqueio rápido, '
      'limite do teu jeito e atendimento com protocolo e pessoa real. '
      'Isso é compromisso nosso, não é selo nem certificação de '
      'ninguém — buscar reconhecimento formal é meta futura, quando '
      'houver parceiro autorizado e operação real. Hoje, protótipo '
      'simulado, sem dinheiro real.';

  static const ajudaSeguranca = <(String, String)>[
    (
      'Órbita Segura de dia e de noite',
      'Fora do Wi-Fi de confiança, teu limite fica menor — de dia e, '
          'principalmente, de noite e na rua. Regra pensada pro '
          'lançamento: aumentar limite fora de casa leva de 24 a 48 '
          'horas pra valer (tempo de tu perceber se foi outro que '
          'pediu); diminuir é imediato, na hora. Neste protótipo, a '
          'regra é simulada na Órbita Segura.',
    ),
    (
      'Nunca instala aplicativo a pedido de alguém',
      'Banco nenhum pede pra instalar aplicativo de acesso remoto, '
          'antivírus milagroso ou "atualização de segurança" por '
          'ligação ou mensagem. Pediu pra instalar, é golpe: desliga '
          'e confere no canal oficial.',
    ),
    (
      'Sequestro e abordagem: não reage',
      'Em abordagem ou sequestro, tua vida vale mais que qualquer '
          'dinheiro: não reage, não discute, entrega o aparelho. '
          'Limite baixo fora de casa e Órbita Segura existem pra '
          'limitar o prejuízo. Depois, em segurança, bloqueia tudo e '
          'procura a polícia.',
    ),
    (
      'Compra negada, e agora?',
      'Compra pode negar por limite, cartão bloqueado, saldo '
          'insuficiente ou suspeita de fraude. Confere na aba Cartão '
          'se está desbloqueado e qual é teu limite, e no extrato se '
          'há saldo. Não reconhece a tentativa? Bloqueia o cartão e '
          'chama a gente.',
    ),
    (
      'Permissões e chamadas',
      'O Galaxy Pay não pede permissão de chamadas nem grava ligação. '
          'Se algum aplicativo pedir acesso estranho (acessibilidade, '
          'ler SMS, ver tua tela) em nosso nome, não concede e '
          'denuncia aqui na central.',
    ),
    (
      'Senhas e acessos',
      'Senha só tua, nunca compartilhada. Usa biometria ou senha do '
          'aparelho, não repete a senha de outros aplicativos e sai da '
          'conta em aparelho que não é teu. A gente nunca pede senha '
          'ou código no chat, ligação ou e-mail.',
    ),
    (
      'Lista de confiança',
      'Lista de confiança é quem tu marca como destino conhecido pra '
          'Pix e transferência, pra conferir nome com calma antes de '
          'pagar pra estranho. Neste protótipo é conceito simulado: '
          'na conta real, destino novo fora da lista pede confirmação '
          'extra.',
    ),
  ];

  static String? respostaBot(String lower) {
    const fim = ' Abre pela barra Galaxy no canto inferior direito da '
        'tela inicial.';
    if (lower.contains('central de proteção') ||
        lower.contains('central de protecao')) {
      return 'Central de Proteção Galaxy: cartão virtual, alerta de '
          'golpe, limites, lista de confiança, senhas e emergência, '
          'tudo num lugar.$fim';
    }
    if (lower.contains('roubaram') ||
        lower.contains('sair de tudo') ||
        lower.contains('bloquear tudo')) {
      return 'Roubaram teu celular: em segurança, bloqueia cartões e '
          'conta, apaga o aparelho à distância, avisa bancos e '
          'operadora e faz boletim. Botão de emergência em Roubaram '
          'meu celular.$fim';
    }
    if (lower.contains('denunciar') ||
        lower.contains('denúncia') ||
        lower.contains('denuncia')) {
      return 'Denunciar golpe aqui é simulado e gera protocolo local, '
          'sem pedir senha, CPF ou cartão. Conta só o tipo de golpe e '
          'o que aconteceu, sem dado sensível.$fim';
    }
    if (lower.contains('compra negada') || lower.contains('compra recusada')) {
      return 'Compra negada pode ser limite, cartão bloqueado, saldo '
          'ou suspeita de fraude. Confere aba Cartão e extrato; não '
          'reconhece, bloqueia e chama a gente.$fim';
    }
    if (lower.contains('sequestro') || lower.contains('abordagem')) {
      return 'Em abordagem, não reage: tua vida vale mais que '
          'dinheiro. Entrega o aparelho, e depois, em segurança, '
          'bloqueia tudo e procura a polícia.$fim';
    }
    if (lower.contains('instalar aplicativo') ||
        lower.contains('instalar app') ||
        lower.contains('acesso remoto')) {
      return 'Nunca instala aplicativo a pedido de quem ligou ou '
          'mandou mensagem — banco nenhum pede isso. É golpe: desliga '
          'e confere no canal oficial.$fim';
    }
    if (lower.contains('lista de confiança') ||
        lower.contains('lista de confianca')) {
      return 'Lista de confiança marca destino conhecido pra Pix; '
          'destino novo pede confirmação extra. Aqui é conceito '
          'simulado.$fim';
    }
    if (lower.contains('antifraude') || lower.contains('selo')) {
      return compromisso;
    }
    return null;
  }
}

Widget _scaffold(String titulo, List<Widget> filhos) => Scaffold(
      backgroundColor: CoresGalaxy.fundoEscuro,
      appBar: AppBar(
        backgroundColor: CoresGalaxy.fundoEscuro,
        foregroundColor: CoresGalaxy.texto,
        title: Text(titulo),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: filhos,
        ),
      ),
    );

Widget _titulo(String texto) => Text(texto,
    style: const TextStyle(
        fontFamily: fonteTitulo,
        fontFamilyFallback: fontesFallback,
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: CoresGalaxy.texto));

Widget _item(BuildContext context, IconData icone, String titulo,
        String subtitulo, VoidCallback onTap) =>
    Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: CoresGalaxy.superficie,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CoresGalaxy.borda)),
      child: ListTile(
        leading: Icon(icone, color: CoresGalaxy.ciano),
        title: Text(titulo,
            style: const TextStyle(
                color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitulo,
            style: const TextStyle(color: CoresGalaxy.suave, height: 1.4)),
        trailing: const Icon(Icons.chevron_right, color: CoresGalaxy.suave),
        minTileHeight: 64,
        onTap: onTap,
      ),
    );

class PaginaCentralProtecao extends StatelessWidget {
  const PaginaCentralProtecao({super.key, this.aoIrCartao});
  final VoidCallback? aoIrCartao;

  @override
  Widget build(BuildContext context) =>
      _scaffold('Central de Proteção Galaxy', [
        const Icon(Icons.shield_outlined, color: CoresGalaxy.dourado, size: 52),
        const SizedBox(height: 12),
        _titulo('Central de Proteção Galaxy'),
        const SizedBox(height: 8),
        const Text(
            'Tua segurança num lugar só: cartão, limites, alertas e '
            'emergência. Protótipo simulado, sem dinheiro real.',
            style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        const SizedBox(height: 20),
        _item(context, Icons.phone_iphone_outlined, 'Cartão virtual',
            'Criar, ativar e bloquear na hora pra compra online.', () {
          if (aoIrCartao != null) {
            Navigator.pop(context);
            aoIrCartao!();
          }
        }),
        _item(
            context,
            Icons.warning_amber_outlined,
            'Alerta de golpe',
            'Guia de golpes: falsa central, phishing, maquininha e mais.',
            () => abrirSegurancaDigital(context)),
        _item(
            context,
            Icons.radar_outlined,
            'Limites e Órbita Segura',
            'Limite menor fora do Wi-Fi de confiança, dia e noite.',
            () => abrirOrbitaSegura(context)),
        _item(
            context,
            Icons.verified_user_outlined,
            'Lista de confiança',
            'Destino conhecido pra Pix; estranho pede confirmação extra.',
            () => abrirAjudaSeguranca(context)),
        _item(
            context,
            Icons.key_outlined,
            'Senhas e acessos',
            'Biometria, senha do aparelho e sair de sessão estranha.',
            () => abrirAjudaSeguranca(context)),
        _item(
            context,
            Icons.phonelink_erase_outlined,
            'Roubaram meu celular',
            'Bloquear tudo, apagar à distância e boletim.',
            () => abrirRoubaramCelular(context)),
        _item(
            context,
            Icons.report_outlined,
            'Denunciar golpe',
            'Registra com protocolo local, sem dado sensível.',
            () => abrirDenunciarGolpe(context)),
        _item(
            context,
            Icons.help_outline,
            'Ajuda e Segurança',
            'Compra negada, permissões, abordagem e compromisso antifraude.',
            () => abrirAjudaSeguranca(context)),
        _item(
            context,
            Icons.info_outline,
            'Sobre a Galaxy Pay',
            'Missão, quem somos e fase atual.',
            () => abrirSobreGalaxy(context)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: CoresGalaxy.superficie,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CoresGalaxy.dourado)),
          child: const Text(CentralProtecao.compromisso,
              style: TextStyle(color: CoresGalaxy.texto, height: 1.5)),
        ),
      ]);
}

void abrirCentralProtecao(BuildContext context, {VoidCallback? aoIrCartao}) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PaginaCentralProtecao(aoIrCartao: aoIrCartao),
  ));
}

class PaginaRoubaramCelular extends StatelessWidget {
  const PaginaRoubaramCelular({super.key});

  @override
  Widget build(BuildContext context) => _scaffold('Roubaram meu celular', [
        const Icon(Icons.phonelink_erase_outlined,
            color: CoresGalaxy.dourado, size: 52),
        const SizedBox(height: 12),
        _titulo('Roubaram meu celular'),
        const SizedBox(height: 8),
        const Text(
            'Primeiro tua segurança: não reage em abordagem. Depois, de '
            'um aparelho seguro, faz nesta ordem.',
            style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              conta.cartaoBloqueado = true;
              conta.virtualBloqueado = true;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Sessões encerradas e cartões bloqueados neste '
                      'protótipo.')));
            },
            icon: const Icon(Icons.lock_outline),
            label: const Text('Sair de tudo e bloquear'),
          ),
        ),
        const SizedBox(height: 16),
        _item(
            context,
            Icons.list_alt_outlined,
            'Guia passo a passo',
            'Apagar à distância, bloquear conta, trocar senhas.',
            () => abrirCelularRoubado(context, aoBloquearCartoes: () {
                  conta.cartaoBloqueado = true;
                  conta.virtualBloqueado = true;
                })),
        _item(
            context,
            Icons.description_outlined,
            'Boletim de ocorrência',
            'Registra na delegacia ou pela internet, com o IMEI se tiver.',
            () => abrirCelularRoubado(context)),
        _item(
            context,
            Icons.mail_outline,
            'Canal oficial',
            '${CentralProtecao.contato} ou robozinho na Ajuda, com '
                'protocolo e pessoa real.',
            () => abrirDenunciarGolpe(context)),
      ]);
}

void abrirRoubaramCelular(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaRoubaramCelular(),
  ));
}

class PaginaDenunciarGolpe extends StatefulWidget {
  const PaginaDenunciarGolpe({super.key});
  @override
  State<PaginaDenunciarGolpe> createState() => _PaginaDenunciarGolpeState();
}

class _PaginaDenunciarGolpeState extends State<PaginaDenunciarGolpe> {
  String tipo = 'Falsa central';
  final descricao = TextEditingController();
  String protocolo = '';

  @override
  void dispose() {
    descricao.dispose();
    super.dispose();
  }

  void _enviar() {
    // Guardrail: segredo nunca entra no registro.
    final texto = descricao.text;
    final temSegredo = RegExp(r'\d{3}\.\d{3}\.\d{3}-\d{2}').hasMatch(texto) ||
        RegExp(r'\d{4}[\s.-]?\d{4}').hasMatch(texto) ||
        texto.toLowerCase().contains('senha');
    if (temSegredo) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Apaga senha, CPF ou número de cartão da descrição: '
              'a gente nunca pede isso.')));
      return;
    }
    setState(() => protocolo =
        'GALAXY-DEN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}');
  }

  @override
  Widget build(BuildContext context) => _scaffold('Denunciar golpe', [
        _titulo('Denunciar golpe'),
        const SizedBox(height: 8),
        const Text(
            'Registro simulado, só neste aparelho, com protocolo local. '
            'Nunca escreve senha, código, CPF ou número de cartão aqui.',
            style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        const SizedBox(height: 20),
        const Text('Tipo de golpe',
            style: TextStyle(
                color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final t in const [
            'Falsa central',
            'Link ou site falso',
            'Comprovante falso',
            'Maquininha',
            'Loja falsa',
            'Outro'
          ])
            ChoiceChip(
              label: Text(t),
              selected: tipo == t,
              selectedColor: CoresGalaxy.dourado,
              backgroundColor: CoresGalaxy.superficie,
              side: const BorderSide(color: CoresGalaxy.borda),
              labelStyle: TextStyle(
                  color:
                      tipo == t ? CoresGalaxy.fundoEscuro : CoresGalaxy.texto,
                  fontWeight: FontWeight.w600),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onSelected: (_) => setState(() => tipo = t),
            ),
        ]),
        const SizedBox(height: 20),
        TextField(
          controller: descricao,
          maxLines: 4,
          style: const TextStyle(color: CoresGalaxy.texto),
          decoration: const InputDecoration(
            labelText: 'O que aconteceu? (sem dado sensível)',
            labelStyle: TextStyle(color: CoresGalaxy.suave),
            hintText: 'Ex.: ligaram fingindo ser do banco e pediram código',
            hintStyle: TextStyle(color: CoresGalaxy.suave),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _enviar,
            icon: const Icon(Icons.report_outlined),
            label: const Text('Registrar denúncia'),
          ),
        ),
        if (protocolo.isNotEmpty) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: CoresGalaxy.superficie,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: CoresGalaxy.dourado)),
            child: Text(
                'Denúncia registrada nesta simulação.\n'
                'Tipo: $tipo\nProtocolo local: $protocolo\n\n'
                'Guarda esse número. Na conta real, a denúncia vai pra '
                'pessoa de verdade pelo canal oficial '
                '${CentralProtecao.contato}, e golpe com prejuízo '
                'também merece boletim de ocorrência.',
                style: const TextStyle(color: CoresGalaxy.texto, height: 1.5)),
          ),
        ],
      ]);
}

void abrirDenunciarGolpe(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaDenunciarGolpe(),
  ));
}

class PaginaAjudaSeguranca extends StatelessWidget {
  const PaginaAjudaSeguranca({super.key});

  @override
  Widget build(BuildContext context) => _scaffold('Ajuda e Segurança', [
        _titulo('Ajuda e Segurança'),
        const SizedBox(height: 8),
        const Text(
            'Regras claras pra te proteger, em português simples. '
            'Protótipo simulado, sem dinheiro real.',
            style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        const SizedBox(height: 20),
        for (final (titulo, texto) in CentralProtecao.ajudaSeguranca)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
                color: CoresGalaxy.superficie,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: CoresGalaxy.borda)),
            child: ExpansionTile(
              iconColor: CoresGalaxy.dourado,
              collapsedIconColor: CoresGalaxy.ciano,
              leading:
                  const Icon(Icons.shield_outlined, color: CoresGalaxy.ciano),
              title: Text(titulo,
                  style: const TextStyle(
                      color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(texto,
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
              border: Border.all(color: CoresGalaxy.dourado)),
          child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Compromisso antifraude Galaxy',
                    style: TextStyle(
                        color: CoresGalaxy.texto,
                        fontWeight: FontWeight.bold,
                        fontSize: 17)),
                SizedBox(height: 10),
                Text(CentralProtecao.compromisso,
                    style: TextStyle(color: CoresGalaxy.texto, height: 1.5)),
              ]),
        ),
      ]);
}

void abrirAjudaSeguranca(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaAjudaSeguranca(),
  ));
}

/// Barra lateral Galaxy fixa no canto inferior direito: expande suave
/// (órbita/ciano/dourado), leve pro Moto E13 e respeita reduced-motion.
class BarraLateralGalaxy extends StatefulWidget {
  const BarraLateralGalaxy({super.key, this.aoIrCartao});
  final VoidCallback? aoIrCartao;
  @override
  State<BarraLateralGalaxy> createState() => _BarraLateralGalaxyState();
}

class _BarraLateralGalaxyState extends State<BarraLateralGalaxy> {
  bool aberta = false;

  @override
  Widget build(BuildContext context) {
    final semAnimacao = MediaQuery.of(context).disableAnimations;
    final duracao =
        semAnimacao ? Duration.zero : const Duration(milliseconds: 280);
    final itens = <(IconData, String, VoidCallback)>[
      (Icons.info_outline, 'Sobre', () => abrirSobreGalaxy(context)),
      (
        Icons.shield_outlined,
        'Central de Proteção',
        () => abrirCentralProtecao(context, aoIrCartao: widget.aoIrCartao)
      ),
      (
        Icons.phonelink_erase_outlined,
        'Roubaram meu celular',
        () => abrirRoubaramCelular(context)
      ),
      (
        Icons.report_outlined,
        'Denunciar golpe',
        () => abrirDenunciarGolpe(context)
      ),
      (
        Icons.help_outline,
        'Ajuda e Segurança',
        () => abrirAjudaSeguranca(context)
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSize(
          duration: duracao,
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomRight,
          child: aberta
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (icone, rotulo, onTap) in itens)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Semantics(
                          button: true,
                          label: rotulo,
                          child: FilledButton.tonalIcon(
                            onPressed: () {
                              setState(() => aberta = false);
                              onTap();
                            },
                            icon: Icon(icone, size: 20),
                            label: Text(rotulo),
                            style: FilledButton.styleFrom(
                                minimumSize: const Size(56, 48),
                                backgroundColor: CoresGalaxy.superficie2,
                                foregroundColor: CoresGalaxy.texto,
                                side:
                                    const BorderSide(color: CoresGalaxy.ciano)),
                          ),
                        ),
                      ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        Semantics(
          button: true,
          label: aberta
              ? 'Fechar barra Galaxy de segurança'
              : 'Abrir barra Galaxy: Sobre, Central de Proteção, '
                  'Roubaram meu celular, Denunciar golpe, Ajuda e Segurança',
          child: FilledButton.icon(
            onPressed: () => setState(() => aberta = !aberta),
            icon: AnimatedRotation(
              turns: aberta ? 0.125 : 0,
              duration: duracao,
              child: const Icon(Icons.radar_outlined, size: 22),
            ),
            label: Text(aberta ? 'Fechar' : 'Galaxy'),
            style: FilledButton.styleFrom(
                minimumSize: const Size(56, 52),
                backgroundColor: CoresGalaxy.dourado,
                foregroundColor: CoresGalaxy.fundoEscuro,
                textStyle: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// Segurança, privacidade, sobre e ajuda num lugar só.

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

/// Privacidade e segurança do Galaxy Pay — fase atual (01/01/2027).
/// Português simples, sem juridiquês e sem promessa que não dá pra cumprir:
/// protótipo simulado, não é banco licenciado, sem dinheiro real hoje.
/// Revisão jurídica entra antes do lançamento real com parceiro autorizado.
abstract final class PrivacidadeSeguranca {
  static const vigencia = '01/01/2027';
  static const contato = 'categoriaapk71@gmail.com';
  static const avisoDesenvolvimento =
      'Galaxy Pay em desenvolvimento com parceiro autorizado em preparação; nesta versão de teste nenhum dinheiro real se move e não uses CPF/senha real';

  static const privacidadeTitulo = 'Política de privacidade';
  static const segurancaTitulo = 'Termos de segurança';

  static const privacidadeSecoes = <(String, String)>[
    (
      'Primeiro, a verdade sobre hoje',
      'O Galaxy Pay está em protótipo simulado. Ainda não é banco licenciado, '
          'não abre conta de verdade e não movimenta dinheiro real. '
          'Teu dinheiro, tua órbita — mas hoje é só teste, tá?',
    ),
    (
      'O que o aplicativo NÃO coleta',
      'No APK de teste a gente não coleta CPF de verdade, senha de verdade, '
          'número de cartão nem dado bancário real. Usa só dados fictícios: '
          'tem botão pra gerar CPF de teste. Os dados fictícios do cadastro '
          'ficam só no teu aparelho, na memória do app; fechou o app, a conta '
          'de teste some. Só ficam guardadas no aparelho preferências simples, '
          'como o estilo do cartão e o tipo de desbloqueio — sem senha e sem CPF.',
    ),
    (
      'A única consulta que sai do aparelho',
      'Quando você digita um CEP no cadastro, o app consulta só esse CEP num '
          'serviço público de endereços (ViaCEP) pra preencher rua, bairro e '
          'cidade. Não vai nome, CPF, senha nem nenhum outro dado teu nessa consulta.',
    ),
    (
      'Lista de espera',
      'Se você entrar na lista de espera no site/base do Galaxy Pay, a gente '
          'guarda só: nome, WhatsApp ou e-mail, profissão e, se você quiser, '
          'quem te indicou. Nada de CPF, senha ou dado bancário. '
          'A finalidade é só te avisar quando o Galaxy Pay abrir de verdade e '
          'entender quem tem interesse. Essa lista fica na área do fundador, '
          'cliente e visitante não veem os dados de ninguém.',
    ),
    (
      'Cookies e telemetria',
      'O aplicativo de teste não usa cookies, não tem rastreador de '
          'publicidade e não manda telemetria do teu uso. Se um dia isso mudar, '
          'a gente avisa aqui antes, em português simples.',
    ),
    (
      'Compartilhamento no futuro',
      'Hoje a gente não compartilha teus dados com parceiro nenhum pra abrir '
          'conta, porque a conta real ainda não existe. No futuro, a conta de '
          'verdade só abre com instituição parceira autorizada pelo Banco '
          'Central (parceiro BaaS) e com contrato assinado. Operações próprias '
          'do Galaxy Pay podem usar serviços como a Asaas, sempre pelo servidor, '
          'nunca com chave dentro do aplicativo. Antes de coletar qualquer dado '
          'real, esta política vai ser atualizada, o parceiro vai aparecer '
          'claramente no app e você vai saber o que é compartilhado e pra quê.',
    ),
    (
      'Teus direitos (LGPD)',
      'Você pode pedir, a qualquer hora: ver quais dados teus a gente tem, '
          'corrigir dado errado, apagar teus dados da lista de espera e revogar '
          'um consentimento que você deu. É só chamar no contato oficial aqui '
          'embaixo. A gente responde sem burocracia e sem juridiquês.',
    ),
    (
      'Como a gente protege',
      'Chave secreta de parceiro fica só no cofre do servidor — nunca no '
          'código, nunca dentro do APK, nunca na tela e nunca em registro (log). '
          'Log de erro não guarda CPF, senha nem chave. O painel do fundador é '
          'fechado: visitante e cliente não veem dado de cadastro de ninguém. '
          'Nenhum sistema é 100% à prova de tudo, então a gente não promete '
          'proteção absoluta — promete cuidado, transparência e aviso rápido '
          'se algo der errado.',
    ),
    (
      'Contato oficial',
      'Dúvida sobre privacidade ou teus dados: $contato. '
          'É o canal oficial nesta fase. Desconfia de qualquer outro endereço '
          'pedindo dado teu em nome do Galaxy Pay.',
    ),
    (
      'Vigência e mudanças',
      'Esta política vale a partir de $vigencia, pra fase de protótipo. '
          'Antes do lançamento real, ela passa por revisão jurídica e é '
          'atualizada com as regras do parceiro autorizado. Mudança importante '
          'é avisada no app antes de valer.',
    ),
  ];

  static const segurancaSecoes = <(String, String)>[
    (
      'A regra número um',
      'O Galaxy Pay NUNCA pede tua senha, código de confirmação, CPF completo '
          'ou número de cartão no chat, no WhatsApp, por telefone ou por e-mail. '
          'Nem o robozinho pede. Se alguém pedir — mesmo usando nosso nome, '
          'logo ou foto — é golpe. Não passa, bloqueia e avisa a gente.',
    ),
    (
      'Hoje é protótipo, sem dinheiro real',
      'Nesta fase tudo é simulado: saldo, Pix, boleto, recarga e cartão são '
          'de mentirinha, pra testar. Não deposita dinheiro em conta nenhuma '
          'em nome do Galaxy Pay e não paga taxa pra “liberar” conta, limite '
          'ou cartão. Quem cobrar isso está te enganando.',
    ),
    (
      'Antes de confirmar qualquer pagamento',
      'Confere sempre nome de quem recebe e valor, com calma, antes de '
          'confirmar — no Pix simulado de hoje e, principalmente, no Pix real '
          'do futuro. Golpista adora pressa: “paga agora que acaba”, “não conta '
          'pra ninguém”, “troquei de número”. Pressa e segredo são sinal de golpe.',
    ),
    (
      'Cartão, limite e bloqueio',
      'Perdeu o cartão ou viu compra estranha? Bloqueia na hora na aba Cartão '
          '— virtual e físico bloqueiam separados. Mantém teu limite num valor '
          'que você aguenta e só aumenta quando precisar. No protótipo tudo isso '
          'é simulado; na conta real, bloqueio e limite valem de verdade.',
    ),
    (
      'Teu aparelho e tua senha',
      'Guarda teu celular e tua senha: eles são tua responsabilidade. Usa '
          'biometria ou senha do aparelho no desbloqueio (Início > Desbloqueio '
          'do aparelho) — a gente nunca coleta tua digital nem tua senha. '
          'Não usa a mesma senha de outros aplicativos e não empresta o aparelho '
          'desbloqueado pra desconhecido.',
    ),
    (
      'Sessões e acessos',
      'Saiu da conta num aparelho que não é teu? Fecha o app e usa “Sair da '
          'conta”. Na conta real, sessões abertas vão poder ser vistas e '
          'encerradas, e acesso estranho vai gerar aviso. Se receber aviso que '
          'não reconhece, troca a senha e chama a gente pelo canal oficial.',
    ),
    (
      'Antifraude e MED no futuro',
      'Quando a conta real abrir com parceiro autorizado pelo Banco Central, '
          'entram as proteções oficiais do Pix: análise antifraude e o MED '
          '(Mecanismo Especial de Devolução), que pode bloquear e devolver '
          'dinheiro em caso de golpe comprovado, seguindo as regras do Banco '
          'Central. Hoje, sem Pix real, isso ainda não está ativo — e a gente '
          'não promete devolução garantida em nenhum caso.',
    ),
    (
      'Golpe e engenharia social',
      'Golpista se passa por banco, suporte, entregador, parente ou até por '
          'mim, o robozinho. Ele tenta te assustar ou te apressar pra você '
          'passar código, instalar aplicativo estranho ou fazer Pix pra “conta '
          'segura”. Não existe conta segura de terceiro. Desliga, respira e '
          'confere pelo canal oficial dentro do app.',
    ),
    (
      'Canal oficial, protocolo e pessoa real',
      'Ajuda de verdade é aqui dentro: aba Ajuda, perguntas frequentes e o '
          'robozinho, que passa pra uma pessoa real com número de protocolo '
          'quando não resolve. Contato oficial nesta fase: $contato. '
          'Guarda teu protocolo pra acompanhar o caso sem repetir tudo.',
    ),
    (
      'Órbita Segura fora de casa',
      'A Órbita Segura é nossa camada extra fora de casa: fora do teu '
          'Wi-Fi de confiança, o limite de Pix e transferência fica menor '
          'e o boleto tem um teto, pra limitar o estrago se pegarem teu '
          'celular na rua. Neste protótipo é simulação e o app não lê o '
          'nome real da tua rede — tu só marca a preferência no aparelho. '
          'Liga ou desliga em Início > Tudo num lugar só > Segurança.',
    ),
    (
      'Wi-Fi público e cartão salvo',
      'Evita conta de banco e Pix em Wi-Fi público; prefere dados móveis '
          'ou o Wi-Fi de casa e confere o nome exato da rede. Nunca salva '
          'número de cartão em site, bloco de notas ou foto. Usa o cartão '
          'virtual dentro do app, que bloqueia na hora na aba Cartão.',
    ),
    (
      'Celular roubado ou perdido',
      'Apaga o aparelho à distância (Android: Encontre Meu Dispositivo; '
          'iPhone: app Buscar), bloqueia cartão e conta, avisa teus '
          'outros bancos e a operadora, troca as senhas importantes e faz '
          'boletim de ocorrência. Guia passo a passo em Ajuda > Celular '
          'roubado ou perdido, com canal oficial, protocolo e pessoa real.',
    ),
    (
      'Baixa só o aplicativo oficial',
      'Baixa o Galaxy Pay só da loja oficial do teu aparelho, conferindo '
          'o desenvolvedor. Nesta fase de teste, o APK só vem pelo canal '
          'oficial do Kleyson. APK fora da loja é risco: aplicativo falso '
          'com nossa marca pode roubar tua senha. Na dúvida, pergunta em '
          '$contato antes de instalar.',
    ),
    (
      'Avisos do teu jeito',
      'Tu escolhe ser avisado no app, no WhatsApp ou por e-mail, e de '
          'quê: transações, compras no cartão e segurança. Neste '
          'protótipo a escolha fica só no teu aparelho e nenhum aviso '
          'real é enviado. Ajusta em Ajuda > Notificações.',
    ),
    (
      'Sem promessa milagrosa',
      'A gente não promete proteção absoluta nem rendimento, ganho fácil ou '
          'limite garantido. Segurança é trabalho dos dois lados: a gente cuida '
          'do sistema e você cuida da tua senha, do teu aparelho e da conferência '
          'antes de pagar. Estes termos valem a partir de $vigencia e serão '
          'revisados, com revisão jurídica, antes do lançamento real.',
    ),
  ];

  /// Resposta curta do bot: aponta a política, nunca pede dado sensível.
  static const respostaBotPrivacidade =
      'Privacidade em resumo: hoje é protótipo simulado, sem banco licenciado '
      'e sem dinheiro real. O app não coleta CPF, senha nem dado bancário de '
      'verdade — dado fictício fica só no teu aparelho. Lista de espera guarda '
      'só nome, WhatsApp ou e-mail, profissão e indicação opcional. '
      'Lê completo em Ajuda > Política de privacidade. Pra ver, corrigir ou '
      'apagar teus dados, chama $contato. Nunca me manda senha, código ou CPF, tá?';

  static const respostaBotSeguranca =
      'Segurança em resumo: o Galaxy Pay nunca pede senha, código, CPF completo '
      'ou número de cartão no chat — se pedirem, é golpe. Confere nome e valor '
      'antes de qualquer Pix, bloqueia o cartão na aba Cartão se der problema '
      'e usa biometria ou senha do aparelho. Hoje tudo é simulado, sem dinheiro '
      'real. Lê completo em Ajuda > Termos de segurança. Não resolveu? Te passo '
      'pra uma pessoa real com protocolo.';
}

void abrirPrivacidade(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaPrivacidadeSeguranca(privacidade: true),
  ));
}

void abrirSeguranca(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaPrivacidadeSeguranca(privacidade: false),
  ));
}

class PaginaPrivacidadeSeguranca extends StatelessWidget {
  const PaginaPrivacidadeSeguranca({super.key, required this.privacidade});
  final bool privacidade;

  @override
  Widget build(BuildContext context) {
    final titulo = privacidade
        ? PrivacidadeSeguranca.privacidadeTitulo
        : PrivacidadeSeguranca.segurancaTitulo;
    final secoes = privacidade
        ? PrivacidadeSeguranca.privacidadeSecoes
        : PrivacidadeSeguranca.segurancaSecoes;
    return Scaffold(
      backgroundColor: CoresGalaxy.fundoEscuro,
      appBar: AppBar(
        backgroundColor: CoresGalaxy.fundoEscuro,
        foregroundColor: CoresGalaxy.texto,
        title: Text(titulo),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Text(titulo,
                style: const TextStyle(
                    fontFamily: fonteTitulo,
                    fontFamilyFallback: fontesFallback,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: CoresGalaxy.texto)),
            const SizedBox(height: 8),
            const Text(
              'Em português simples, sem juridiquês. '
              'Vale a partir de ${PrivacidadeSeguranca.vigencia}.',
              style: TextStyle(color: CoresGalaxy.suave, height: 1.45),
            ),
            const SizedBox(height: 8),
            const Text(
              '${PrivacidadeSeguranca.avisoDesenvolvimento}. '
              'Ainda não é banco licenciado.',
              style: TextStyle(
                  color: CoresGalaxy.suave, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 20),
            for (final (cabecalho, corpo) in secoes) ...[
              Text(cabecalho,
                  style: const TextStyle(
                      color: CoresGalaxy.ciano,
                      fontWeight: FontWeight.bold,
                      fontSize: 17)),
              const SizedBox(height: 6),
              Text(corpo,
                  style: const TextStyle(
                      color: CoresGalaxy.texto, fontSize: 15, height: 1.5)),
              const SizedBox(height: 18),
            ],
            const Text(
              'Teu dinheiro, tua órbita. 🚀',
              style: TextStyle(
                  color: CoresGalaxy.dourado, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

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

/// Tudo num lugar só + Órbita Segura + notificações + celular roubado.
///
/// Estrutura genérica de aplicativo de conta (conta, cartão, Pix,
/// pagamentos, compras, segurança, metas, seguros, investimentos,
/// empréstimo, suporte), com identidade própria Galaxy Pay: espaço
/// profundo, ciano e dourado, órbita/TON 618. Protótipo simulado:
/// não é banco licenciado, sem dinheiro real, sem coletar dado real.
/// Seguros, investimentos e empréstimo são só "em breve com parceiro
/// autorizado", sem promessa de rendimento nem de aprovação.
abstract final class ConteudoGalaxy {
  static const contato = 'categoriaapk71@gmail.com';

  static const emBreveSeguros =
      'Seguros no Galaxy Pay: em breve, só com parceiro autorizado e '
      'contrato assinado. Ainda não está ativo — nenhum seguro está '
      'ativo, nada é cobrado e a gente não promete cobertura nenhuma '
      'antes de existir parceiro de verdade. Quando abrir, condições, '
      'preço e quem é o parceiro vão estar escritos aqui, em português '
      'simples, antes de tu aceitar qualquer coisa.';

  static const emBreveInvestimentos =
      'Investimentos no Galaxy Pay: em breve, só com parceiro autorizado '
      'e contrato assinado. Ainda não está ativo e não tem rendimento '
      'e sem rendimento nenhum. A gente não promete ganho: investimento '
      'de verdade tem risco e pode perder valor. Enquanto isso, o '
      'Cofrinho Galaxy guarda tua meta, sem rendimento, só pra '
      'tu treinar o hábito.';

  static const emBreveEmprestimo =
      'Empréstimo no Galaxy Pay: em breve, só com parceiro autorizado e '
      'contrato assinado. Ainda não está disponível: nenhum empréstimo '
      'está disponível, nada é aprovado e ninguém pode te cobrar taxa '
      'pra "liberar" crédito em nome do Galaxy Pay — isso é golpe. '
      'Quando abrir, taxa, prazo e custo total vão estar escritos aqui '
      'antes de tu aceitar, e aprovação nunca é garantida.';

  static const orbitaSeguraExplicacao =
      'Órbita Segura é a camada extra do Galaxy Pay fora de casa: com ela '
      'ligada, fora do teu Wi-Fi de confiança o limite de Pix e '
      'transferência fica menor e o boleto tem um teto. Assim, se alguém '
      'pegar teu celular na rua, o estrago fica limitado. Nesta versão '
      'o app NÃO lê o nome da tua rede Wi-Fi de '
      'verdade (nada de coletar SSID) — tu marca aqui se o Wi-Fi de casa '
      'é de confiança e se agora tu está nele. '
      'Com parceiro autorizado, isso vai valer de verdade.';

  static const wifiSeguro =
      'Wi-Fi público (shopping, ônibus, praça) pode ser falso ou '
      'grampeado. Evita abrir conta de banco e fazer Pix nele; prefere '
      'os dados móveis ou o Wi-Fi da tua casa. Confere o nome exato da '
      'rede com o lugar antes de conectar e desliga a conexão automática '
      'em rede aberta. E nunca salva número de cartão em site, bloco de '
      'notas ou foto — se o celular cair na mão de outro, o cartão vai '
      'junto. Usa o cartão virtual dentro do app, que bloqueia na hora.';

  static const celularRoubadoResumo =
      'Celular roubado ou perdido, respira e faz nesta ordem: 1) de outro '
      'aparelho, apaga o celular à distância (Android: Encontre Meu '
      'Dispositivo; iPhone: app Buscar); 2) bloqueia cartão e conta — '
      'aqui no Galaxy Pay é na aba Cartão, e avisa teus outros bancos e '
      'a operadora pra bloquear o chip; 3) troca as senhas importantes; '
      '4) faz boletim de ocorrência. Precisa de ajuda? Canal oficial '
      '$contato ou o robozinho na aba Ajuda, que te passa pra uma pessoa '
      'real com número de protocolo. Nunca passa senha ou código pra '
      'ninguém nesse processo. Guia completo em Ajuda > Celular roubado '
      'ou perdido.';

  static const notificacoesExplicacao =
      'Tu escolhe como quer ser avisado: no app, no WhatsApp ou por '
      'e-mail — e de quê: transações (Pix e boleto), compras no cartão '
      'e segurança (bloqueio, acesso estranho). Aviso de segurança a '
      'gente recomenda deixar ligado sempre. Nesta versão a escolha '
      'fica guardada só no teu aparelho e nenhum aviso de verdade é '
      'enviado. Ajusta em Início > Tudo num lugar só > Avisos, ou na '
      'aba Ajuda > Notificações.';

  static const baixarOficial =
      'Baixa o Galaxy Pay só da loja oficial do teu aparelho (Play Store '
      'no Android, App Store no iPhone), conferindo o nome do '
      'desenvolvedor antes de instalar — quando a gente estiver na loja, '
      'o desenvolvedor oficial vai estar anunciado aqui e no canal '
      'oficial. Hoje, nesta fase de teste, o APK do Galaxy Pay só vem '
      'pelo canal oficial do Kleyson. APK fora da loja é risco: se '
      'alguém te mandar um "Galaxy Pay" por link estranho, grupo ou '
      'site que tu não conhece, não instala — pode ser aplicativo falso '
      'usando nossa marca pra roubar senha. Na dúvida, pergunta no canal '
      'oficial $contato antes de instalar qualquer coisa.';

  static const pixAproximacao =
      'Pix por aproximação é pagar encostando o celular na maquininha, '
      'sem ler QR: usa NFC (a tecnologia de aproximação), precisa de '
      'internet no aparelho e de maquininha habilitada pra isso. Toda '
      'transação pede autenticação — senha ou biometria — pra ninguém '
      'pagar com teu celular desbloqueado na multidão. Nem todo celular '
      'tem NFC: confere em Configurações > Conexões se o teu tem; se não '
      'tiver, o Pix por QR continua funcionando normal. No Galaxy Pay '
      'isso está em preparação: depende de parceiro autorizado e de '
      'maquininha habilitada pra valer de verdade. Pagamento no saldo, '
      'quando existir, segue as condições do parceiro; crédito '
      'parcelado, se um dia existir, é futuro com parceiro e tem juros '
      '— nada disso está liberado hoje.';

  static const guiaRouboPassos = <(String, String)>[
    (
      '1. Apaga o celular à distância',
      'De outro aparelho ou computador: Android, entra em "Encontre Meu '
          'Dispositivo" com tua conta Google e toca em apagar; iPhone, '
          'abre o app "Buscar" (ou iCloud.com/find) e apaga o aparelho. '
          'Isso limpa teus dados pra ninguém usar tuas contas.',
    ),
    (
      '2. Bloqueia cartão e conta',
      'Aqui no Galaxy Pay, aba Cartão: bloqueia o virtual e o físico '
          '(ou usa o botão aqui embaixo). Avisa também teus outros '
          'bancos pra bloquear conta e cartões, e a operadora pra '
          'bloquear o chip. A Febraban, federação dos bancos, orienta '
          'avisar o banco o quanto antes — quanto mais rápido, menor o '
          'prejuízo.',
    ),
    (
      '3. Fala com o canal oficial',
      'Chama $contato ou o robozinho na aba Ajuda: ele te passa pra uma '
          'pessoa real e gera um número de protocolo. Guarda esse '
          'protocolo pra acompanhar o caso sem repetir tudo. O Galaxy '
          'Pay nunca pede tua senha ou código nesse atendimento — se '
          'pedirem, é golpe.',
    ),
    (
      '4. Troca as senhas importantes',
      'E-mail, bancos e redes sociais: troca a senha de um aparelho '
          'seguro e liga a verificação em duas etapas onde der. Sai das '
          'sessões abertas que tu não reconhecer.',
    ),
    (
      '5. Faz boletim de ocorrência',
      'Registra o roubo ou furto na delegacia ou pela internet, com o '
          'IMEI do aparelho se tu tiver. O boletim ajuda a bloquear o '
          'aparelho e comprova o que aconteceu.',
    ),
    (
      'Cuidados pra não repetir o susto',
      '$wifiSeguro\n\n$baixarOficial',
    ),
  ];
}


Widget _corpo(String texto) => Text(texto,
    style:
        const TextStyle(color: CoresGalaxy.texto, fontSize: 15, height: 1.5));

Widget _cartao(List<Widget> filhos) => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: CoresGalaxy.superficie,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CoresGalaxy.borda)),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: filhos),
    );

/// Página honesta de item futuro: seguros, investimentos, empréstimo.
class PaginaEmBreve extends StatelessWidget {
  const PaginaEmBreve(
      {super.key,
      required this.titulo,
      required this.icone,
      required this.texto});
  final String titulo;
  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) => _scaffold(titulo, [
        Icon(icone, color: CoresGalaxy.dourado, size: 52),
        const SizedBox(height: 12),
        _titulo(titulo),
        const SizedBox(height: 8),
        const Text('Em breve, com parceiro autorizado.',
            style: TextStyle(
                color: CoresGalaxy.ciano,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        const SizedBox(height: 16),
        _cartao([_corpo(texto)]),
        const SizedBox(height: 20),
        const Text('Teu dinheiro, tua órbita. 🚀',
            style: TextStyle(
                color: CoresGalaxy.dourado, fontWeight: FontWeight.bold)),
      ]);
}

void abrirEmBreve(
    BuildContext context, String titulo, IconData icone, String texto) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PaginaEmBreve(titulo: titulo, icone: icone, texto: texto),
  ));
}

/// Órbita Segura: limite menor fora do Wi-Fi de confiança.
class PaginaOrbitaSegura extends StatefulWidget {
  const PaginaOrbitaSegura({super.key});
  @override
  State<PaginaOrbitaSegura> createState() => _PaginaOrbitaSeguraState();
}

class _PaginaOrbitaSeguraState extends State<PaginaOrbitaSegura> {
  CacheLocal get cache => CacheLocal.instancia;

  Future<bool> _confirmar(String titulo, String texto) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CoresGalaxy.superficie,
        title: Text(titulo, style: const TextStyle(color: CoresGalaxy.texto)),
        content: Text(texto,
            style: const TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar')),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _alternar(bool ligar) async {
    final ok = await _confirmar(
      ligar ? 'Ligar a Órbita Segura?' : 'Desligar a Órbita Segura?',
      ligar
          ? 'Fora do Wi-Fi de confiança, Pix e transferência ficam com '
              'limite menor e boleto tem teto.'
          : 'Sem a Órbita Segura, fora de casa valem os limites normais. '
              'Tu pode ligar de novo quando quiser.',
    );
    if (!ok || !mounted) return;
    setState(() => cache.orbitaSeguraAtiva = ligar);
    await cache.salvar();
  }

  Widget _escolha(String rotulo, List<double> valores, double atual,
      ValueChanged<double> aoEscolher) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(rotulo,
          style: const TextStyle(
              color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final v in valores)
          ChoiceChip(
            label: Text(reais(v)),
            selected: atual == v,
            selectedColor: CoresGalaxy.dourado,
            backgroundColor: CoresGalaxy.superficie,
            side: const BorderSide(color: CoresGalaxy.borda),
            labelStyle: TextStyle(
                color: atual == v ? CoresGalaxy.fundoEscuro : CoresGalaxy.texto,
                fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onSelected: (_) async {
              setState(() => aoEscolher(v));
              await cache.salvar();
            },
          ),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final foraDeCasa = cache.orbitaSeguraAtiva && !cache.agoraNoWifiConfiavel;
    return _scaffold('Órbita Segura', [
      const Icon(Icons.radar_outlined, color: CoresGalaxy.dourado, size: 52),
      const SizedBox(height: 12),
      _titulo('Órbita Segura'),
      const SizedBox(height: 12),
      _corpo(ConteudoGalaxy.orbitaSeguraExplicacao),
      const SizedBox(height: 20),
      _cartao([
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeColor: CoresGalaxy.dourado,
          value: cache.orbitaSeguraAtiva,
          title: const Text('Órbita Segura ligada',
              style: TextStyle(
                  color: CoresGalaxy.texto, fontWeight: FontWeight.bold)),
          subtitle: Text(
              cache.orbitaSeguraAtiva
                  ? 'Limite menor fora do Wi-Fi de confiança.'
                  : 'Desligada: limites normais em qualquer rede.',
              style: const TextStyle(color: CoresGalaxy.suave, height: 1.4)),
          onChanged: _alternar,
        ),
        const Divider(color: CoresGalaxy.borda),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeColor: CoresGalaxy.ciano,
          value: cache.wifiCasaConfiavel,
          title: const Text('Wi-Fi de casa é de confiança',
              style: TextStyle(color: CoresGalaxy.texto)),
          subtitle: const Text(
              'A gente não lê nem guarda o nome real '
              'da tua rede.',
              style: TextStyle(color: CoresGalaxy.suave, height: 1.4)),
          onChanged: (v) async {
            final ok = await _confirmar(
              v
                  ? 'Marcar Wi-Fi de casa como de confiança?'
                  : 'Tirar o Wi-Fi de casa da confiança?',
              'É só uma preferência guardada neste aparelho, pra testar a '
              'regra. Nenhum nome de rede de verdade é coletado.',
            );
            if (!ok || !mounted) return;
            setState(() => cache.wifiCasaConfiavel = v);
            await cache.salvar();
          },
        ),
        const Divider(color: CoresGalaxy.borda),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeColor: CoresGalaxy.ciano,
          value: cache.agoraNoWifiConfiavel,
          title: const Text('Agora estou no Wi-Fi de confiança',
              style: TextStyle(color: CoresGalaxy.texto)),
          subtitle: const Text(
              'Desliga pra testar como fica na rua: limite menor valendo.',
              style: TextStyle(color: CoresGalaxy.suave, height: 1.4)),
          onChanged: (v) async {
            setState(() => cache.agoraNoWifiConfiavel = v);
            await cache.salvar();
          },
        ),
      ]),
      const SizedBox(height: 16),
      _cartao([
        _escolha(
            'Limite de Pix/transferência fora de casa',
            const [50, 100, 200, 500],
            cache.limitePixForaDeCasa,
            (v) => cache.limitePixForaDeCasa = v),
        const SizedBox(height: 20),
        _escolha('Teto de boleto fora de casa', const [100, 250, 500, 1000],
            cache.tetoBoletoForaDeCasa, (v) => cache.tetoBoletoForaDeCasa = v),
        const SizedBox(height: 16),
        Text(
          foraDeCasa
              ? 'Agora tu está fora do Wi-Fi de '
                  'confiança: Pix até ${reais(cache.limitePixForaDeCasa)} '
                  'e boleto até ${reais(cache.tetoBoletoForaDeCasa)}.'
              : 'Agora valem os limites normais.',
          style: const TextStyle(
              color: CoresGalaxy.ciano,
              height: 1.45,
              fontWeight: FontWeight.w600),
        ),
      ]),
      const SizedBox(height: 20),
      _corpo(ConteudoGalaxy.wifiSeguro),
    ]);
  }
}

void abrirOrbitaSegura(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaOrbitaSegura(),
  ));
}

/// Preferências de notificação por canal e tipo, só no aparelho.
class PaginaNotificacoes extends StatefulWidget {
  const PaginaNotificacoes({super.key});
  @override
  State<PaginaNotificacoes> createState() => _PaginaNotificacoesState();
}

class _PaginaNotificacoesState extends State<PaginaNotificacoes> {
  CacheLocal get cache => CacheLocal.instancia;

  static const canais = [
    ('app', 'No aplicativo', Icons.phone_iphone_outlined),
    ('whatsapp', 'WhatsApp', Icons.chat_outlined),
    ('email', 'E-mail', Icons.mail_outline),
  ];
  static const tipos = [
    ('transacao', 'Transações (Pix e boleto)'),
    ('compra_cartao', 'Compras no cartão'),
    ('seguranca', 'Segurança (bloqueio, acesso estranho)'),
  ];

  @override
  Widget build(BuildContext context) => _scaffold('Notificações', [
        _titulo('Notificações'),
        const SizedBox(height: 12),
        _corpo(ConteudoGalaxy.notificacoesExplicacao),
        const SizedBox(height: 20),
        for (final (canal, rotuloCanal, icone) in canais) ...[
          _cartao([
            Row(children: [
              Icon(icone, color: CoresGalaxy.dourado, size: 26),
              const SizedBox(width: 12),
              Text(rotuloCanal,
                  style: const TextStyle(
                      color: CoresGalaxy.texto,
                      fontWeight: FontWeight.bold,
                      fontSize: 17)),
            ]),
            for (final (tipo, rotuloTipo) in tipos)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: CoresGalaxy.dourado,
                value: cache.notificacao(canal, tipo),
                title: Text(rotuloTipo,
                    style: const TextStyle(color: CoresGalaxy.texto)),
                onChanged: (v) async {
                  setState(() => cache.definirNotificacao(canal, tipo, v));
                  await cache.salvar();
                },
              ),
          ]),
          const SizedBox(height: 16),
        ],
        const Text(
          'Guardado só neste aparelho. Nesta versão nenhum aviso de '
          'verdade é enviado por app, WhatsApp ou e-mail.',
          style: TextStyle(color: CoresGalaxy.suave, height: 1.45),
        ),
      ]);
}

void abrirNotificacoes(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaNotificacoes(),
  ));
}

/// Guia passo a passo de celular roubado/perdido + Wi-Fi + app oficial.
class PaginaCelularRoubado extends StatelessWidget {
  const PaginaCelularRoubado({super.key, this.aoBloquearCartoes});
  final VoidCallback? aoBloquearCartoes;

  @override
  Widget build(BuildContext context) =>
      _scaffold('Celular roubado ou perdido', [
        const Icon(Icons.phonelink_erase_outlined,
            color: CoresGalaxy.dourado, size: 52),
        const SizedBox(height: 12),
        _titulo('Celular roubado ou perdido'),
        const SizedBox(height: 8),
        const Text(
            'Respira. Faz nesta ordem, de um aparelho seguro. '
            'Suporte de emergência: canal oficial '
            '${ConteudoGalaxy.contato} ou robozinho na aba Ajuda, com '
            'protocolo e pessoa real.',
            style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        const SizedBox(height: 20),
        for (final (cabecalho, corpo) in ConteudoGalaxy.guiaRouboPassos) ...[
          Text(cabecalho,
              style: const TextStyle(
                  color: CoresGalaxy.ciano,
                  fontWeight: FontWeight.bold,
                  fontSize: 17)),
          const SizedBox(height: 6),
          _corpo(corpo),
          const SizedBox(height: 18),
        ],
        if (aoBloquearCartoes != null)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                aoBloquearCartoes!();
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cartões bloqueados.')));
              },
              icon: const Icon(Icons.lock_outline),
              label: const Text('Bloquear meus cartões agora'),
            ),
          ),
        const SizedBox(height: 16),
        const Text('Teu dinheiro, tua órbita. 🚀',
            style: TextStyle(
                color: CoresGalaxy.dourado, fontWeight: FontWeight.bold)),
      ]);
}

void abrirCelularRoubado(BuildContext context,
    {VoidCallback? aoBloquearCartoes}) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PaginaCelularRoubado(aoBloquearCartoes: aoBloquearCartoes),
  ));
}

/// Aviso de baixar só do canal oficial / loja oficial.
class PaginaBaixarOficial extends StatelessWidget {
  const PaginaBaixarOficial({super.key});

  @override
  Widget build(BuildContext context) => _scaffold('Baixar o app oficial', [
        const Icon(Icons.verified_outlined,
            color: CoresGalaxy.dourado, size: 52),
        const SizedBox(height: 12),
        _titulo('Baixar o app oficial'),
        const SizedBox(height: 16),
        _cartao([_corpo(ConteudoGalaxy.baixarOficial)]),
        const SizedBox(height: 16),
        _cartao([_corpo(ConteudoGalaxy.wifiSeguro)]),
      ]);
}

void abrirBaixarOficial(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaBaixarOficial(),
  ));
}

/// Pix por aproximação SIMULADO: NFC + internet + maquininha
/// habilitada, autenticação em toda transação, limite configurável
/// ligado à Órbita Segura. Sem dinheiro real.
class PaginaPixAproximacao extends StatefulWidget {
  const PaginaPixAproximacao({super.key});
  @override
  State<PaginaPixAproximacao> createState() => _PaginaPixAproximacaoState();
}

class _PaginaPixAproximacaoState extends State<PaginaPixAproximacao> {
  double valor = 25;
  CacheLocal get cache => CacheLocal.instancia;

  double get limiteEfetivo => cache.foraDoWifiConfiavel
      ? (cache.limitePixAproximacao < cache.limitePixForaDeCasa
          ? cache.limitePixAproximacao
          : cache.limitePixForaDeCasa)
      : cache.limitePixAproximacao;

  Future<void> _simular() async {
    if (valor > limiteEfetivo) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Acima do teu limite de aproximação '
              '(${reais(limiteEfetivo)}).')));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CoresGalaxy.superficie,
        title: const Text('Confirmar com autenticação',
            style: TextStyle(color: CoresGalaxy.texto)),
        content: Text(
            'Toda aproximação pede senha ou biometria. '
            'Confirmar ${reais(valor)} encostando o celular '
            'na maquininha?',
            style: const TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Autenticar e pagar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final pagou = conta.pixSimulado(valor,
        chaveIdempotencia: 'aprox-${DateTime.now().microsecondsSinceEpoch}');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(pagou
            ? 'Pix por aproximação de ${reais(valor)} feito! '
                'Tá no extrato.'
            : 'Não deu: confere o saldo.')));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => _scaffold('Pix por aproximação', [
        const Icon(Icons.contactless_outlined,
            color: CoresGalaxy.dourado, size: 52),
        const SizedBox(height: 12),
        _titulo('Pix por aproximação'),
        const SizedBox(height: 12),
        _corpo(ConteudoGalaxy.pixAproximacao),
        const SizedBox(height: 20),
        _cartao([
          const Text('Como funciona',
              style: TextStyle(
                  color: CoresGalaxy.texto,
                  fontWeight: FontWeight.bold,
                  fontSize: 17)),
          const SizedBox(height: 10),
          _corpo('1. NFC ligado no celular e internet funcionando.\n'
              '2. Maquininha habilitada pra Pix por aproximação.\n'
              '3. Encosta o celular, confere o valor no visor e '
              'autentica com senha ou biometria — toda vez.\n'
              '4. Em evento e multidão, celular travado no bolso: '
              'aproximação só com autenticação tua.'),
        ]),
        const SizedBox(height: 16),
        _cartao([
          const Text('Teu limite por aproximação',
              style: TextStyle(
                  color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final v in const [50.0, 100.0, 200.0, 500.0])
              ChoiceChip(
                label: Text(reais(v)),
                selected: cache.limitePixAproximacao == v,
                selectedColor: CoresGalaxy.dourado,
                backgroundColor: CoresGalaxy.superficie,
                side: const BorderSide(color: CoresGalaxy.borda),
                labelStyle: TextStyle(
                    color: cache.limitePixAproximacao == v
                        ? CoresGalaxy.fundoEscuro
                        : CoresGalaxy.texto,
                    fontWeight: FontWeight.w600),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onSelected: (_) async {
                  setState(() => cache.limitePixAproximacao = v);
                  await cache.salvar();
                },
              ),
          ]),
          const SizedBox(height: 12),
          Text(
            cache.foraDoWifiConfiavel
                ? 'Órbita Segura ligada fora do Wi-Fi de confiança: '
                    'vale o menor limite, ${reais(limiteEfetivo)}.'
                : 'Limite valendo: '
                    '${reais(limiteEfetivo)} por transação.',
            style: const TextStyle(
                color: CoresGalaxy.ciano,
                height: 1.45,
                fontWeight: FontWeight.w600),
          ),
        ]),
        const SizedBox(height: 16),
        _cartao([
          const Text('Testar agora',
              style: TextStyle(
                  color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final v in const [10.0, 25.0, 50.0])
              ChoiceChip(
                label: Text(reais(v)),
                selected: valor == v,
                selectedColor: CoresGalaxy.dourado,
                backgroundColor: CoresGalaxy.superficie,
                side: const BorderSide(color: CoresGalaxy.borda),
                labelStyle: TextStyle(
                    color: valor == v
                        ? CoresGalaxy.fundoEscuro
                        : CoresGalaxy.texto,
                    fontWeight: FontWeight.w600),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onSelected: (_) => setState(() => valor = v),
              ),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _simular,
              icon: const Icon(Icons.contactless_outlined),
              label: const Text('Testar aproximação na maquininha'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
              'Atalho: este botão fica na tela inicial, em Tudo num '
              'lugar só > Pix aproximação. Atalho na tela inicial do '
              'celular só quando a conta real existir.',
              style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        ]),
      ]);
}

void abrirPixAproximacao(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaPixAproximacao(),
  ));
}
