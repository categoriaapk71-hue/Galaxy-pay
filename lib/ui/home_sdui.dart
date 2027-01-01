// Desenha as seções SDUI da home (JSON local simulado hoje,
// servidor amanhã). Só conhece 'banner' e 'atalhos' e só chama
// ação que a casca ligou no mapa `aoTocarAcao` — o resto é
// ignorado antes, na leitura (core/sdui.dart).
import 'package:flutter/material.dart';

import '../core/design_tokens.dart';
import '../core/sdui.dart';
import 'tema.dart';

class SecoesSduiHome extends StatelessWidget {
  const SecoesSduiHome({super.key, required this.aoTocarAcao});

  /// id da ação SDUI -> função da casca.
  final Map<String, VoidCallback> aoTocarAcao;

  @override
  Widget build(BuildContext context) {
    final secoes = lerSduiHome(sduiHomeLocalJson);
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
          OutlinedButton(
            onPressed: aoTocarAcao[acao.id],
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(RaioGalaxy.pilula)),
            ),
            child: Text(acao.rotulo),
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
