// Componentes reutilizáveis da home Galaxy Pay (equivalente
// Flutter dos blocos Compose): cabeçalho, conta/saldo, carrossel
// de ações, Meus cartões e cartão pré-pago. Coluna rolável monta
// os blocos; cada bloco recebe dado e callback, sem regra escondida.
import 'package:flutter/material.dart';

import '../../../data/conta.dart' show reais;
import '../../../model/modelos_home.dart';
import '../../theme/galaxy_theme.dart';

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
  });

  final String nome;
  final bool saldoVisivel;
  final VoidCallback aoAlternarSaldo;
  final VoidCallback aoAjuda;
  final VoidCallback aoConvidar;
  final VoidCallback? aoAvisos;
  final VoidCallback? aoOpcoes;

  @override
  Widget build(BuildContext context) {
    final primeiro = nome.isEmpty ? 'viajante' : nome.split(' ').first;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(RaioGalaxy.hero),
        gradient: GalaxyTheme.gradienteCabecalho,
        border: Border.all(color: GalaxyTheme.borda),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: GalaxyTheme.cianoPrincipal,
            child: Text(primeiro.isEmpty ? 'G' : primeiro[0].toUpperCase(),
                style: const TextStyle(
                    color: CoresGalaxy.tinta,
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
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
        const Text('Teu dinheiro, tua órbita. 🚀',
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
      Semantics(
        label: saldoVisivel ? 'Saldo da conta' : 'Saldo oculto',
        child: Text(saldoVisivel ? reais(saldo) : 'R\$ ••••••',
            style: const TextStyle(
                fontSize: TipoGalaxy.saldo,
                height: 1.1,
                fontWeight: FontWeight.bold,
                color: GalaxyTheme.texto)),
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
          return Semantics(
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
                        color: GalaxyTheme.superficieAtalho,
                        shape: BoxShape.circle,
                        border: Border.all(color: GalaxyTheme.borda)),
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
  });

  final double saldo;
  final double limiteDiario;
  final bool bloqueado;
  final ValueChanged<bool> aoBloquear;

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
          _linha('Saldo pra gastar', reais(saldo)),
          const SizedBox(height: 10),
          _linha('Limite diário', 'até ${reais(limiteDiario)}'),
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
