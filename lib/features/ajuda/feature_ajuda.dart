// Feature Ajuda: FAQ, robozinho com passagem pra pessoa, Órbita
// Segura e central antigolpe. Telas em ui/seguranca_digital.dart,
// ui/central_protecao.dart e ui/privacidade_seguranca.dart.
import '../feature_galaxy.dart';

const featureAjuda = FeatureGalaxy(
  id: 'ajuda',
  titulo: 'Ajuda',
  descricao: 'Perguntas frequentes, robozinho e segurança da conta.',
  aba: 3,
  acoesSdui: ['abrir_ajuda', 'abrir_seguranca'],
);
