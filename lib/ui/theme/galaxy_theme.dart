// ui/theme Galaxy Pay: cores, tipografia e formas arredondadas
// num lugar só. Identidade própria: espaço profundo, ciano e
// dourado — nunca roxo nem marca de outro banco.
import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../tema.dart';

export '../../core/design_tokens.dart';
export '../tema.dart'
    show CoresGalaxy, fonteGalaxy, fonteTitulo, temaGalaxyEscuro;

abstract final class GalaxyTheme {
  static const cianoPrincipal = CoresGalaxy.ciano;
  static const douradoPrincipal = CoresGalaxy.dourado;
  static const fundoEspacial = CoresGalaxy.fundoEscuro;
  static const superficie = CoresGalaxy.superficie;
  static const superficieAtalho = CoresGalaxy.superficie2;
  static const texto = CoresGalaxy.texto;
  static const textoSuave = CoresGalaxy.suave;
  static const borda = CoresGalaxy.borda;

  static const gradienteCabecalho = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A2A5E), Color(0xFF071228), fundoEspacial],
  );

  static RoundedRectangleBorder formaCard([double raio = RaioGalaxy.card]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(raio));

  static BoxDecoration decoracaoCard(
          {Color? cor, double raio = RaioGalaxy.card}) =>
      BoxDecoration(
        color: cor ?? superficie,
        borderRadius: BorderRadius.circular(raio),
        border: Border.all(color: borda),
      );
}
