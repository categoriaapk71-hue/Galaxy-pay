// Registro central das features: a casca e o SDUI consultam aqui.
// Feature nova = definição em feature_galaxy.dart + uma linha nesta lista.
import 'feature_galaxy.dart';

const featuresGalaxy = <FeatureGalaxy>[
  featureAutenticacao,
  featureHome,
  featurePix,
  featurePagamentos,
  featureCartao,
  featureExtrato,
  featurePerfil,
  featureNotificacoes,
  featureCofrinho,
  featureAjuda,
];

/// Ações que o SDUI pode disparar, derivadas das features.
/// Qualquer ação fora daqui é ignorada pelo app (whitelist).
Set<String> get acoesSduiPermitidas =>
    {for (final f in featuresGalaxy) ...f.acoesSdui};

FeatureGalaxy? featurePorAcao(String acao) {
  for (final f in featuresGalaxy) {
    if (f.acoesSdui.contains(acao)) return f;
  }
  return null;
}
