// Feature Cartão: pré-pago Nebulosa/Eclipse/Órbita, virtual,
// bloqueio na hora e limite diário. Tela na aba Cartão da casca e
// detalhe em ui/cartao_detalhe.dart.
import '../feature_galaxy.dart';

const featureCartao = FeatureGalaxy(
  id: 'cartao',
  titulo: 'Cartão',
  descricao: 'Pré-pago sem anuidade e sem fatura, virtual e físico.',
  aba: 2,
  acoesSdui: ['abrir_cartao'],
);
