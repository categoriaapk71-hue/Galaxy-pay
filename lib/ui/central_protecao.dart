import 'package:flutter/material.dart';

import '../data/conta.dart';
import 'seguranca_digital.dart';
import 'sobre_galaxy.dart';
import 'tema.dart';
import 'tudo_num_lugar.dart';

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
