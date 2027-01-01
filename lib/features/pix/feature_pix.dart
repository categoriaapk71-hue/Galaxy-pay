// Feature Pix: enviar (com autodetectação de chave), cobrar QR com
// gorjeta, transferir e depositar. Lógica em data/conta.dart +
// data/pix_chave.dart; modalidades em ui/pix_modalidades.dart.
import '../feature_galaxy.dart';

const featurePix = FeatureGalaxy(
  id: 'pix',
  titulo: 'Pix',
  descricao: 'Enviar, cobrar QR com gorjeta, transferir e depositar.',
  aba: 0,
  acoesSdui: ['abrir_pix', 'abrir_cobrar_qr'],
);
