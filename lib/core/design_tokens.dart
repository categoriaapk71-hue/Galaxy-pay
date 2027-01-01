// Design system Galaxy Pay: tokens únicos de espaçamento, raio e
// tipografia (grade 8pt). Cor fica em ui/tema.dart (CoresGalaxy).
// Tela nova usa estes tokens em vez de número solto, pra home, Pix,
// cartão e ajuda parecerem o mesmo produto — leve pro Moto E13.
abstract final class EspacoGalaxy {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const margemTela = 24.0;
}

abstract final class RaioGalaxy {
  static const chip = 12.0;
  static const campo = 18.0;
  static const card = 20.0;
  static const hero = 28.0;
  static const pilula = 999.0;
}

abstract final class TipoGalaxy {
  static const legenda = 12.0;
  static const corpo = 16.0;
  static const tituloCard = 17.0;
  static const tituloSecao = 18.0;
  static const tituloTela = 30.0;
  static const saldo = 34.0;
  static const alturaLinha = 1.4;
}
