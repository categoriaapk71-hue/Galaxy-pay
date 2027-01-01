// Arquitetura por feature (equivalente Flutter dos feature modules):
// cada área do banco se descreve neste arquivo, com id estável, aba e as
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

// Features do banco (Pix, cartão, cofrinho, ajuda) num módulo só.

// Feature Pix: enviar (com autodetectação de chave), cobrar QR com
// gorjeta, transferir e depositar. Lógica em data/conta.dart +
// data/pix_chave.dart; modalidades em ui/pix_modalidades.dart.

const featurePix = FeatureGalaxy(
  id: 'pix',
  titulo: 'Pix',
  descricao: 'Enviar, cobrar QR com gorjeta, transferir e depositar.',
  aba: 0,
  acoesSdui: ['abrir_pix', 'abrir_cobrar_qr'],
);

// Feature Cartão: pré-pago Nebulosa/Eclipse/Órbita, virtual,
// bloqueio na hora e limite diário. Tela na aba Cartão da casca e
// detalhe em ui/cartao_detalhe.dart.

const featureCartao = FeatureGalaxy(
  id: 'cartao',
  titulo: 'Cartão',
  descricao: 'Pré-pago sem anuidade e sem fatura, virtual e físico.',
  aba: 2,
  acoesSdui: ['abrir_cartao'],
);

// Feature Cofrinho: guardar e retirar pra meta, sem promessa de
// rendimento. Lógica em data/conta.dart (guardar/retirarCofrinho).

const featureCofrinho = FeatureGalaxy(
  id: 'cofrinho',
  titulo: 'Cofrinho',
  descricao: 'Guarda pra tua meta, no teu ritmo, e tira quando quiser.',
  aba: 0,
  acoesSdui: ['abrir_cofrinho'],
);

// Feature Ajuda: FAQ, robozinho com passagem pra pessoa, Órbita
// Segura e central antigolpe. Telas em ui/central_protecao.dart.

const featureAjuda = FeatureGalaxy(
  id: 'ajuda',
  titulo: 'Ajuda',
  descricao: 'Perguntas frequentes, robozinho e segurança da conta.',
  aba: 3,
  acoesSdui: ['abrir_ajuda', 'abrir_seguranca'],
);

// Módulos clean architecture do Galaxy Pay, dentro da árvore pedida:
// autenticação, home, Pix, pagamentos, cartões, extrato, perfil e
// notificações (+ cofrinho e ajuda). Cada um aponta pra camada que
// executa: tela em lib/ui ou casca, estado em lib/viewmodel,
// regra/dado em lib/data, base em lib/core.

const featureAutenticacao = FeatureGalaxy(
  id: 'autenticacao',
  titulo: 'Autenticação',
  descricao: 'Criar conta em etapas, login, desbloqueio e sessão.',
  aba: 0,
  acoesSdui: [],
);

const featureHome = FeatureGalaxy(
  id: 'home',
  titulo: 'Home',
  descricao: 'Saldo, atalhos, cartões e novidades da tua órbita.',
  aba: 0,
  acoesSdui: ['abrir_home'],
);

const featurePagamentos = FeatureGalaxy(
  id: 'pagamentos',
  titulo: 'Pagamentos',
  descricao: 'Boleto, recarga de celular e pagar com QR.',
  aba: 0,
  acoesSdui: ['abrir_boleto', 'abrir_recarga'],
);

const featureExtrato = FeatureGalaxy(
  id: 'extrato',
  titulo: 'Extrato',
  descricao: 'Movimentações com filtro e comprovante ao tocar.',
  aba: 1,
  acoesSdui: ['abrir_extrato'],
);

const featurePerfil = FeatureGalaxy(
  id: 'perfil',
  titulo: 'Perfil',
  descricao: 'Teus dados, profissão, indicação e opções da conta.',
  aba: 0,
  acoesSdui: ['abrir_perfil'],
);

const featureNotificacoes = FeatureGalaxy(
  id: 'notificacoes',
  titulo: 'Notificações',
  descricao: 'Avisos de transação, cartão e segurança, do teu jeito.',
  aba: 0,
  acoesSdui: ['abrir_notificacoes'],
);
