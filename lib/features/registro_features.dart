// Registro central das features: a casca e o SDUI consultam aqui.
// Feature nova = pasta própria + uma linha nesta lista.
import 'ajuda/feature_ajuda.dart';
import 'cartao/feature_cartao.dart';
import 'cofrinho/feature_cofrinho.dart';
import 'feature_galaxy.dart';
import 'pix/feature_pix.dart';

const featuresGalaxy = <FeatureGalaxy>[
  featurePix,
  featureCartao,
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
