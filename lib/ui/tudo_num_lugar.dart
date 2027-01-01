import 'package:flutter/material.dart';

import '../data/cache_local.dart';
import '../data/conta.dart';
import 'tema.dart';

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
      'contrato assinado. Hoje é protótipo simulado — nenhum seguro está '
      'ativo, nada é cobrado e a gente não promete cobertura nenhuma '
      'antes de existir parceiro de verdade. Quando abrir, condições, '
      'preço e quem é o parceiro vão estar escritos aqui, em português '
      'simples, antes de tu aceitar qualquer coisa.';

  static const emBreveInvestimentos =
      'Investimentos no Galaxy Pay: em breve, só com parceiro autorizado '
      'e contrato assinado. Hoje é protótipo simulado, sem dinheiro real '
      'e sem rendimento nenhum. A gente não promete ganho: investimento '
      'de verdade tem risco e pode perder valor. Enquanto isso, o '
      'Cofrinho Galaxy guarda tua meta simulada, sem rendimento, só pra '
      'tu treinar o hábito.';

  static const emBreveEmprestimo =
      'Empréstimo no Galaxy Pay: em breve, só com parceiro autorizado e '
      'contrato assinado. Hoje é protótipo simulado: nenhum empréstimo '
      'está disponível, nada é aprovado e ninguém pode te cobrar taxa '
      'pra "liberar" crédito em nome do Galaxy Pay — isso é golpe. '
      'Quando abrir, taxa, prazo e custo total vão estar escritos aqui '
      'antes de tu aceitar, e aprovação nunca é garantida.';

  static const orbitaSeguraExplicacao =
      'Órbita Segura é a camada extra do Galaxy Pay fora de casa: com ela '
      'ligada, fora do teu Wi-Fi de confiança o limite de Pix e '
      'transferência fica menor e o boleto tem um teto. Assim, se alguém '
      'pegar teu celular na rua, o estrago fica limitado. Neste '
      'protótipo é simulação: o app NÃO lê o nome da tua rede Wi-Fi de '
      'verdade (nada de coletar SSID) — tu marca aqui se o Wi-Fi de casa '
      'é de confiança e se agora tu está nele, só pra testar a regra. '
      'Na conta real, com parceiro autorizado, isso vai valer de verdade.';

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
      'gente recomenda deixar ligado sempre. Neste protótipo a escolha '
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
      'isso ainda é simulação: depende de parceiro autorizado e de '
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

Widget _corpo(String texto) => Text(texto,
    style: const TextStyle(
        color: CoresGalaxy.texto, fontSize: 15, height: 1.5));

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

void abrirEmBreve(BuildContext context, String titulo, IconData icone,
    String texto) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PaginaEmBreve(titulo: titulo, icone: icone, texto: texto),
  ));
}

/// Órbita Segura: limite menor fora do Wi-Fi de confiança (simulado).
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
        title: Text(titulo,
            style: const TextStyle(color: CoresGalaxy.texto)),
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
              'limite menor e boleto tem teto. Neste protótipo é '
              'simulação, sem dinheiro real.'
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
                color: atual == v
                    ? CoresGalaxy.fundoEscuro
                    : CoresGalaxy.texto,
                fontWeight: FontWeight.w600),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                  ? 'Limite menor fora do Wi-Fi de confiança (simulado).'
                  : 'Desligada: limites normais em qualquer rede.',
              style: const TextStyle(color: CoresGalaxy.suave, height: 1.4)),
          onChanged: _alternar,
        ),
        const Divider(color: CoresGalaxy.borda),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeColor: CoresGalaxy.ciano,
          value: cache.wifiCasaConfiavel,
          title: const Text('Wi-Fi de casa é de confiança (simulado)',
              style: TextStyle(color: CoresGalaxy.texto)),
          subtitle: const Text(
              'Cadastro simulado: a gente não lê nem guarda o nome real '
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
          title: const Text('Agora estou no Wi-Fi de confiança (simulação)',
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
            cache.tetoBoletoForaDeCasa,
            (v) => cache.tetoBoletoForaDeCasa = v),
        const SizedBox(height: 16),
        Text(
          foraDeCasa
              ? 'Agora, nesta simulação, tu está fora do Wi-Fi de '
                  'confiança: Pix até ${reais(cache.limitePixForaDeCasa)} '
                  'e boleto até ${reais(cache.tetoBoletoForaDeCasa)}.'
              : 'Agora valem os limites normais nesta simulação.',
          style: const TextStyle(
              color: CoresGalaxy.ciano, height: 1.45, fontWeight: FontWeight.w600),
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
          'Guardado só neste aparelho. Neste protótipo nenhum aviso de '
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
  Widget build(BuildContext context) => _scaffold('Celular roubado ou perdido', [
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
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        'Cartões bloqueados neste protótipo (simulado).')));
              },
              icon: const Icon(Icons.lock_outline),
              label: const Text('Bloquear meus cartões agora (simulado)'),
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
    builder: (_) =>
        PaginaCelularRoubado(aoBloquearCartoes: aoBloquearCartoes),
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
              '(${reais(limiteEfetivo)} nesta simulação).')));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CoresGalaxy.superficie,
        title: const Text('Confirmar com autenticação (simulado)',
            style: TextStyle(color: CoresGalaxy.texto)),
        content: Text(
            'Na conta real, toda aproximação pede senha ou biometria. '
            'Aqui é só teste: pagar ${reais(valor)} encostando o celular '
            'na maquininha, sem dinheiro real?',
            style:
                const TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Autenticar e pagar (simulado)')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final pagou = conta.pixSimulado(valor,
        chaveIdempotencia:
            'aprox-${DateTime.now().microsecondsSinceEpoch}');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(pagou
            ? 'Pix por aproximação simulado de ${reais(valor)} feito! '
                'Tá no extrato, sem dinheiro real.'
            : 'Não deu: confere o saldo simulado.')));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) =>
      _scaffold('Pix por aproximação', [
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
          const Text('Teu limite por aproximação (simulado)',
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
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
                : 'Limite valendo nesta simulação: '
                    '${reais(limiteEfetivo)} por transação.',
            style: const TextStyle(
                color: CoresGalaxy.ciano,
                height: 1.45,
                fontWeight: FontWeight.w600),
          ),
        ]),
        const SizedBox(height: 16),
        _cartao([
          const Text('Testar agora (simulado)',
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                onSelected: (_) => setState(() => valor = v),
              ),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _simular,
              icon: const Icon(Icons.contactless_outlined),
              label: const Text('Simular aproximação na maquininha'),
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
