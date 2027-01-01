// Arquitetura por feature (equivalente Flutter dos feature modules):
// cada área do banco (Pix, cartão, cofrinho, ajuda) se descreve num
// módulo próprio em lib/features/<area>/, com id estável, aba e as
// ações que o SDUI pode chamar. A casca (main.dart) só monta a
// navegação e liga ação -> função; regra de negócio continua em
// lib/data e tela em lib/ui, sem uma feature invadir a outra.
class FeatureGalaxy {
  const FeatureGalaxy({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.aba,
    required this.acoesSdui,
  });

  /// Id estável (nunca muda: SDUI e analytics dependem dele).
  final String id;
  final String titulo;
  final String descricao;

  /// Aba da casca onde a feature mora (0 início, 1 extrato,
  /// 2 cartão, 3 ajuda).
  final int aba;

  /// Ações que o servidor (SDUI) tem permissão de disparar aqui.
  /// Fora desta lista, o app ignora — servidor não injeta código.
  final List<String> acoesSdui;
}
