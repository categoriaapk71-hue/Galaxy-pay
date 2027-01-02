// Desenha as seções SDUI da home (JSON local simulado hoje,
// servidor amanhã). Só conhece 'banner' e 'atalhos' e só chama
// ação que a casca ligou no mapa `aoTocarAcao` — o resto é
// ignorado antes, na leitura (core/sdui.dart).
import 'package:flutter/material.dart';

import '../core/design_tokens.dart';
import '../core/sdui.dart';
import '../data/cache_local.dart';
import '../data/conta.dart' show reais;
import '../model/modelos_home.dart';
import 'animacao_3d.dart';
import 'tema.dart';

class SecoesSduiHome extends StatelessWidget {
  const SecoesSduiHome({super.key, required this.aoTocarAcao});

  /// id da ação SDUI -> função da casca.
  final Map<String, VoidCallback> aoTocarAcao;

  @override
  Widget build(BuildContext context) {
    // Offline-first: último JSON do servidor guardado cifrado no
    // aparelho; sem cache (primeira vez) usa o local simulado.
    final emCache = CacheLocal.instancia.homeSduiJsonCache;
    var secoes = emCache.isEmpty ? const <SduiSecao>[] : lerSduiHome(emCache);
    if (secoes.isEmpty) secoes = lerSduiHome(sduiHomeLocalJson);
    if (secoes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final secao in secoes) ...[
          _Secao(secao: secao, aoTocarAcao: aoTocarAcao),
          const SizedBox(height: EspacoGalaxy.md),
        ],
      ],
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao({required this.secao, required this.aoTocarAcao});
  final SduiSecao secao;
  final Map<String, VoidCallback> aoTocarAcao;

  @override
  Widget build(BuildContext context) {
    final botoes = [
      for (final acao in secao.acoes)
        if (aoTocarAcao[acao.id] != null)
          PressGalaxy(
            raio: RaioGalaxy.pilula,
            child: OutlinedButton(
              onPressed: aoTocarAcao[acao.id],
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(RaioGalaxy.pilula)),
              ),
              child: Text(acao.rotulo),
            ),
          ),
    ];
    if (secao.tipo == 'atalhos') {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(secao.titulo,
            style: const TextStyle(
                fontSize: TipoGalaxy.tituloSecao,
                fontWeight: FontWeight.bold,
                color: CoresGalaxy.texto)),
        const SizedBox(height: EspacoGalaxy.sm),
        Wrap(
            spacing: EspacoGalaxy.sm,
            runSpacing: EspacoGalaxy.sm,
            children: botoes),
      ]);
    }
    // banner
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(EspacoGalaxy.md + 4),
      decoration: BoxDecoration(
        color: CoresGalaxy.superficie,
        borderRadius: BorderRadius.circular(RaioGalaxy.card),
        border: Border.all(color: CoresGalaxy.borda),
        boxShadow: const [
          BoxShadow(
              color: Color(0x55000000), blurRadius: 12, offset: Offset(0, 5)),
          BoxShadow(
              color: Color(0x1A22D3EE), blurRadius: 24, offset: Offset(0, 12)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(secao.titulo.toUpperCase(),
            style: const TextStyle(
                color: CoresGalaxy.dourado,
                fontSize: TipoGalaxy.legenda,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8)),
        if (secao.texto.isNotEmpty) ...[
          const SizedBox(height: EspacoGalaxy.sm),
          Text(secao.texto,
              style: const TextStyle(
                  color: CoresGalaxy.suave,
                  fontSize: TipoGalaxy.corpo - 1,
                  height: TipoGalaxy.alturaLinha)),
        ],
        if (botoes.isNotEmpty) ...[
          const SizedBox(height: EspacoGalaxy.md - 2),
          Wrap(
              spacing: EspacoGalaxy.sm,
              runSpacing: EspacoGalaxy.sm,
              children: botoes),
        ],
      ]),
    );
  }
}

// Componentes reutilizáveis da tela inicial.

// Componentes reutilizáveis da home Galaxy Pay (equivalente
// Flutter dos blocos Compose): cabeçalho, conta/saldo, carrossel
// de ações, Meus cartões e cartão pré-pago. Coluna rolável monta
// os blocos; cada bloco recebe dado e callback, sem regra escondida.

/// Cabeçalho espacial: avatar, olho, ajuda, convidar e saudação.
class TopHeaderGalaxy extends StatelessWidget {
  const TopHeaderGalaxy({
    super.key,
    required this.nome,
    required this.saldoVisivel,
    required this.aoAlternarSaldo,
    required this.aoAjuda,
    required this.aoConvidar,
    this.aoAvisos,
    this.aoOpcoes,
    this.aoPerfil,
  });

  final String nome;
  final bool saldoVisivel;
  final VoidCallback aoAlternarSaldo;
  final VoidCallback aoAjuda;
  final VoidCallback aoConvidar;
  final VoidCallback? aoAvisos;
  final VoidCallback? aoOpcoes;
  final VoidCallback? aoPerfil;

  @override
  Widget build(BuildContext context) {
    final primeiro = nome.isEmpty ? 'viajante' : nome.split(' ').first;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(RaioGalaxy.hero),
        gradient: GalaxyTheme.gradienteCabecalho,
        border: Border.all(color: GalaxyTheme.borda),
        boxShadow: const [
          BoxShadow(
              color: Color(0x66000000), blurRadius: 14, offset: Offset(0, 6)),
          BoxShadow(
              color: Color(0x2A22D3EE), blurRadius: 34, offset: Offset(0, 16)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Semantics(
            button: aoPerfil != null,
            label: 'Perfil de $primeiro',
            child: InkWell(
              onTap: aoPerfil,
              customBorder: const CircleBorder(),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [
                    GalaxyTheme.cianoPrincipal,
                    GalaxyTheme.douradoPrincipal,
                  ]),
                ),
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: GalaxyTheme.cianoPrincipal,
                  child: Text(
                      primeiro.isEmpty ? 'G' : primeiro[0].toUpperCase(),
                      style: const TextStyle(
                          color: CoresGalaxy.tinta,
                          fontWeight: FontWeight.bold,
                          fontSize: 20)),
                ),
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: saldoVisivel ? 'Ocultar saldo' : 'Mostrar saldo',
            icon: Icon(
                saldoVisivel
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: GalaxyTheme.texto,
                size: 26),
            onPressed: aoAlternarSaldo,
          ),
          IconButton(
            tooltip: 'Ajuda',
            icon: const Icon(Icons.help_outline,
                color: GalaxyTheme.texto, size: 26),
            onPressed: aoAjuda,
          ),
          IconButton(
            tooltip: 'Convidar',
            icon: const Icon(Icons.mail_outline,
                color: GalaxyTheme.texto, size: 26),
            onPressed: aoConvidar,
          ),
          if (aoAvisos != null)
            IconButton(
              tooltip: 'Avisos',
              icon: const Icon(Icons.notifications_outlined,
                  color: GalaxyTheme.texto, size: 26),
              onPressed: aoAvisos,
            ),
          if (aoOpcoes != null)
            IconButton(
              tooltip: 'Opções',
              icon: const Icon(Icons.more_vert,
                  color: GalaxyTheme.texto, size: 26),
              onPressed: aoOpcoes,
            ),
        ]),
        const SizedBox(height: EspacoGalaxy.md),
        Text('Olá, $primeiro',
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: GalaxyTheme.texto)),
        const Text('Teu dinheiro, tua órbita. 🚀 • Valores de demonstração',
            style: TextStyle(color: GalaxyTheme.textoSuave)),
      ]),
    );
  }
}

/// Seção Conta: título com seta e saldo que vira bolinhas oculto.
class AccountSectionGalaxy extends StatelessWidget {
  const AccountSectionGalaxy({
    super.key,
    required this.saldo,
    required this.saldoVisivel,
    required this.aoAbrirExtrato,
  });

  final double saldo;
  final bool saldoVisivel;
  final VoidCallback aoAbrirExtrato;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      InkWell(
        onTap: aoAbrirExtrato,
        borderRadius: BorderRadius.circular(RaioGalaxy.chip),
        child: const Row(children: [
          Expanded(
              child: Text('Conta',
                  style: TextStyle(
                      fontSize: TipoGalaxy.tituloSecao,
                      fontWeight: FontWeight.bold,
                      color: GalaxyTheme.texto))),
          Icon(Icons.chevron_right, color: GalaxyTheme.textoSuave),
        ]),
      ),
      const SizedBox(height: EspacoGalaxy.sm),
      const Text('Saldo fictício de demonstração',
          style: TextStyle(
              color: CoresGalaxy.dourado,
              fontSize: 12,
              fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      SaldoContagemGalaxy(
        valor: saldo,
        visivel: saldoVisivel,
        formatar: reais,
        estilo: const TextStyle(
            fontSize: TipoGalaxy.saldo,
            height: 1.1,
            fontWeight: FontWeight.bold,
            color: GalaxyTheme.texto),
      ),
    ]);
  }
}

/// Carrossel horizontal de ações circulares com rótulo abaixo.
class ActionCarouselGalaxy extends StatelessWidget {
  const ActionCarouselGalaxy({
    super.key,
    required this.atalhos,
    required this.aoTocar,
  });

  final List<ShortcutAction> atalhos;
  final ValueChanged<ShortcutAction> aoTocar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: atalhos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final a = atalhos[i];
          return PressGalaxy(
            raio: 36,
            rotuloSemantico: a.rotulo,
            onTap: () => aoTocar(a),
            child: Semantics(
              button: true,
              label: a.rotulo,
              child: InkWell(
                onTap: () => aoTocar(a),
                borderRadius: BorderRadius.circular(36),
                child: SizedBox(
                  width: 72,
                  child: Column(children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF16265A), Color(0xFF0B1533)],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: GalaxyTheme.borda),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x55000000),
                                blurRadius: 8,
                                offset: Offset(0, 4)),
                            BoxShadow(
                                color: Color(0x2222D3EE),
                                blurRadius: 16,
                                offset: Offset(0, 8)),
                          ]),
                      child: Icon(a.icone,
                          color: GalaxyTheme.cianoPrincipal, size: 28),
                    ),
                    const SizedBox(height: EspacoGalaxy.sm),
                    SizedBox(
                      height: 34,
                      child: Text(a.rotulo,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: GalaxyTheme.texto,
                              fontSize: 12.5,
                              height: 1.25)),
                    ),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Banner arredondado Meus cartões.
class MyCardsBannerGalaxy extends StatelessWidget {
  const MyCardsBannerGalaxy({super.key, required this.aoTocar});
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: PressGalaxy(
        child: OutlinedButton.icon(
          onPressed: aoTocar,
          icon: const Icon(Icons.credit_card_outlined,
              color: GalaxyTheme.cianoPrincipal),
          label: const Align(
              alignment: Alignment.centerLeft, child: Text('Meus cartões')),
          style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              alignment: Alignment.centerLeft,
              shape: GalaxyTheme.formaCard()),
        ),
      ),
    );
  }
}

/// Bloco do cartão pré-pago Galaxy: sem fatura, saldo pra gastar
/// e limite diário (nunca fatura de crédito).
class PrepaidCardSectionGalaxy extends StatelessWidget {
  const PrepaidCardSectionGalaxy({
    super.key,
    required this.saldo,
    required this.limiteDiario,
    required this.bloqueado,
    required this.aoBloquear,
    this.saldoVisivel = true,
  });

  final double saldo;
  final double limiteDiario;
  final bool bloqueado;
  final ValueChanged<bool> aoBloquear;
  final bool saldoVisivel;

  Widget _linha(String rotulo, String valor) => Row(children: [
        Expanded(
            child: Text(rotulo,
                style: const TextStyle(
                    color: GalaxyTheme.textoSuave, fontSize: 15))),
        Flexible(
            child: Text(valor,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: GalaxyTheme.texto, fontWeight: FontWeight.w600))),
      ]);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Divider(color: GalaxyTheme.borda),
      const SizedBox(height: EspacoGalaxy.md),
      const Text('Cartão pré-pago Galaxy',
          style: TextStyle(
              fontSize: TipoGalaxy.tituloSecao,
              fontWeight: FontWeight.bold,
              color: GalaxyTheme.texto)),
      const SizedBox(height: EspacoGalaxy.md),
      Container(
        padding: const EdgeInsets.all(EspacoGalaxy.md),
        decoration: GalaxyTheme.decoracaoCard(),
        child: Column(children: [
          _linha('Fatura', 'Sem fatura — é pré-pago'),
          const SizedBox(height: 10),
          Row(children: [
            const Expanded(
                child: Text('Saldo pra gastar',
                    style: TextStyle(
                        color: GalaxyTheme.textoSuave, fontSize: 15))),
            SaldoContagemGalaxy(
              valor: saldo,
              visivel: saldoVisivel,
              formatar: reais,
              estilo: const TextStyle(
                  color: GalaxyTheme.texto, fontWeight: FontWeight.w600),
            ),
          ]),
          const SizedBox(height: 10),
          _linha('Limite diário',
              saldoVisivel ? 'até ${reais(limiteDiario)}' : 'R\$ ••••••'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Bloquear na hora',
                style: TextStyle(color: GalaxyTheme.texto)),
            subtitle: Text(bloqueado ? 'Bloqueado na hora.' : 'Desbloqueado.',
                style: const TextStyle(color: GalaxyTheme.textoSuave)),
            value: bloqueado,
            onChanged: aoBloquear,
          ),
        ]),
      ),
    ]);
  }
}
