// Capacidade do aparelho: o Galaxy Pay roda do Moto E13 (2 GB,
// 60 Hz) ao topo de linha (120 Hz, tela grande) sem trocar de app.
//
// Como funciona: lê sinais públicos do sistema (taxa de atualização
// da tela, tamanho, densidade, "reduzir animações", contraste e
// tamanho da fonte) e escolhe um nível de qualidade visual.
// Aparelho fraco ou com animações reduzidas fica no nível essencial
// (o visual leve de sempre); aparelho moderno ganha mais estrelas,
// parallax e resposta mais rápida. Nada aqui coleta dado do
// cliente: é só leitura de configuração da tela.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Nível visual escolhido pro aparelho.
enum QualidadeGalaxy {
  /// Fraco/antigo ou animações reduzidas: leve, sem exagero.
  essencial,

  /// Celular atual comum (60 Hz, tela boa): um pouco mais de vida.
  equilibrada,

  /// Tela 90/120 Hz: animações no talo, tudo mais fluido.
  alta,
}

/// Faixa de largura da tela (celular, celular grande/tablet pequeno,
/// tablet/fold aberto/desktop).
enum FaixaTelaGalaxy { compacta, media, ampla }

class CapacidadeGalaxy {
  const CapacidadeGalaxy({
    required this.qualidade,
    required this.faixa,
    required this.taxaAtualizacao,
    required this.largura,
    required this.altura,
    required this.densidade,
    required this.semAnimacao,
    required this.altoContraste,
    required this.escalaFonte,
  });

  final QualidadeGalaxy qualidade;
  final FaixaTelaGalaxy faixa;

  /// Hz da tela (60, 90, 120...). 0 = sistema não informou.
  final double taxaAtualizacao;
  final double largura;
  final double altura;
  final double densidade;
  final bool semAnimacao;
  final bool altoContraste;

  /// Tamanho da fonte do sistema (1 = padrão, >1 = fonte grande).
  final double escalaFonte;

  bool get telaAltaTaxa => taxaAtualizacao >= 90;
  bool get fonteGrande => escalaFonte >= 1.3;
  bool get paisagem => largura > altura;

  /// Largura máxima do conteúdo: em tablet/fold o app não estica
  /// de ponta a ponta (texto longo cansa e botão gigante é feio);
  /// centraliza numa coluna confortável, igual banco grande.
  double get larguraMaximaConteudo => switch (faixa) {
        FaixaTelaGalaxy.compacta => 560,
        FaixaTelaGalaxy.media => 720,
        FaixaTelaGalaxy.ampla => 880,
      };

  /// Respiro lateral conforme a tela.
  double get respiroLateral => switch (faixa) {
        FaixaTelaGalaxy.compacta => 0,
        FaixaTelaGalaxy.media => 24,
        FaixaTelaGalaxy.ampla => 40,
      };

  /// Colunas sugeridas pra grades de atalhos/cards.
  int get colunasGrade => switch (faixa) {
        FaixaTelaGalaxy.compacta => 4,
        FaixaTelaGalaxy.media => 6,
        FaixaTelaGalaxy.ampla => 8,
      };

  /// Alvo de toque mínimo (acessibilidade): 48, maior com fonte
  /// grande pra ninguém errar o dedo.
  double get alvoToqueMinimo => fonteGrande ? 56 : 48;

  // --- Qualidade visual por nível ---

  /// Estrelas do fundo espacial (longe, perto).
  (int, int) get estrelasFundo => switch (qualidade) {
        QualidadeGalaxy.essencial => (46, 22),
        QualidadeGalaxy.equilibrada => (80, 36),
        QualidadeGalaxy.alta => (120, 54),
      };

  /// Força do parallax do fundo ao rolar.
  double get forcaParallax => switch (qualidade) {
        QualidadeGalaxy.essencial => 1,
        QualidadeGalaxy.equilibrada => 1.15,
        QualidadeGalaxy.alta => 1.3,
      };

  /// Escada entre blocos da entrada 3D da home.
  Duration get escadaEntrada => switch (qualidade) {
        QualidadeGalaxy.essencial => const Duration(milliseconds: 60),
        QualidadeGalaxy.equilibrada => const Duration(milliseconds: 50),
        QualidadeGalaxy.alta => const Duration(milliseconds: 40),
      };

  /// Duração das transições de tela. Em 120 Hz a mesma duração
  /// rende o dobro de quadros: parece mais suave sem acelerar.
  Duration get duracaoTransicao => semAnimacao
      ? Duration.zero
      : switch (qualidade) {
          QualidadeGalaxy.essencial => const Duration(milliseconds: 260),
          QualidadeGalaxy.equilibrada => const Duration(milliseconds: 240),
          QualidadeGalaxy.alta => const Duration(milliseconds: 220),
        };

  /// Limite de inclinação do cartão com o dedo (radianos).
  double get inclinacaoMaximaCartao => switch (qualidade) {
        QualidadeGalaxy.essencial => 0.14,
        QualidadeGalaxy.equilibrada => 0.17,
        QualidadeGalaxy.alta => 0.20,
      };

  /// Cache de imagens: pequeno no fraco, folgado no moderno.
  (int, int) get cacheImagens => switch (qualidade) {
        QualidadeGalaxy.essencial => (50, 10 << 20),
        QualidadeGalaxy.equilibrada => (100, 24 << 20),
        QualidadeGalaxy.alta => (160, 48 << 20),
      };

  /// Quanto a lista guarda fora da tela ao rolar (px).
  double get cacheRolagem => switch (qualidade) {
        QualidadeGalaxy.essencial => 250,
        QualidadeGalaxy.equilibrada => 450,
        QualidadeGalaxy.alta => 700,
      };

  /// Decide o nível a partir dos sinais da tela. Regra pura,
  /// testável sem aparelho.
  static QualidadeGalaxy decidirQualidade({
    required double taxaAtualizacao,
    required double menorLado,
    required double densidade,
    required bool semAnimacao,
  }) {
    if (semAnimacao) return QualidadeGalaxy.essencial;
    if (taxaAtualizacao >= 90) return QualidadeGalaxy.alta;
    // Celular atual comum: tela com largura confortável e boa
    // densidade. Moto E13 (720p, ~360dp) fica no essencial leve.
    if (taxaAtualizacao >= 55 && menorLado >= 385 && densidade >= 2) {
      return QualidadeGalaxy.equilibrada;
    }
    return QualidadeGalaxy.essencial;
  }

  static FaixaTelaGalaxy decidirFaixa(double largura) {
    if (largura >= 840) return FaixaTelaGalaxy.ampla;
    if (largura >= 600) return FaixaTelaGalaxy.media;
    return FaixaTelaGalaxy.compacta;
  }

  /// Lê a capacidade da tela atual (MediaQuery + display).
  factory CapacidadeGalaxy.de(BuildContext context) {
    final mq = MediaQuery.of(context);
    return CapacidadeGalaxy.deDados(mq,
        taxaAtualizacao: _taxaDoDisplay(context));
  }

  factory CapacidadeGalaxy.deDados(MediaQueryData mq,
      {double taxaAtualizacao = 0}) {
    final menorLado =
        mq.size.width < mq.size.height ? mq.size.width : mq.size.height;
    return CapacidadeGalaxy(
      qualidade: decidirQualidade(
        taxaAtualizacao: taxaAtualizacao,
        menorLado: menorLado,
        densidade: mq.devicePixelRatio,
        semAnimacao: mq.disableAnimations,
      ),
      faixa: decidirFaixa(mq.size.width),
      taxaAtualizacao: taxaAtualizacao,
      largura: mq.size.width,
      altura: mq.size.height,
      densidade: mq.devicePixelRatio,
      semAnimacao: mq.disableAnimations,
      altoContraste: mq.highContrast,
      escalaFonte: mq.textScaler.scale(10) / 10,
    );
  }

  /// Antes do primeiro frame (cache de imagem no main): lê direto
  /// do display do sistema, sem MediaQuery.
  static CapacidadeGalaxy inicial() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) {
      return const CapacidadeGalaxy(
        qualidade: QualidadeGalaxy.essencial,
        faixa: FaixaTelaGalaxy.compacta,
        taxaAtualizacao: 0,
        largura: 360,
        altura: 640,
        densidade: 2,
        semAnimacao: false,
        altoContraste: false,
        escalaFonte: 1,
      );
    }
    final view = views.first;
    final tamanho = view.physicalSize / view.devicePixelRatio;
    final mq = MediaQueryData(
      size: tamanho,
      devicePixelRatio: view.devicePixelRatio,
    );
    return CapacidadeGalaxy.deDados(mq,
        taxaAtualizacao: view.display.refreshRate);
  }

  static double _taxaDoDisplay(BuildContext context) {
    try {
      return View.of(context).display.refreshRate;
    } catch (_) {
      return 0;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CapacidadeGalaxy &&
      other.qualidade == qualidade &&
      other.faixa == faixa &&
      other.taxaAtualizacao == taxaAtualizacao &&
      other.largura == largura &&
      other.altura == altura &&
      other.semAnimacao == semAnimacao &&
      other.altoContraste == altoContraste &&
      other.escalaFonte == escalaFonte;

  @override
  int get hashCode => Object.hash(qualidade, faixa, taxaAtualizacao, largura,
      altura, semAnimacao, altoContraste, escalaFonte);
}

/// Fonte do sistema respeitada, com teto de segurança: fonte
/// gigante do aparelho não pode quebrar botão nem esconder valor.
/// 0.85–1.8 cobre fonte grande de acessibilidade com folga.
TextScaler escalaFonteSegura(TextScaler original) =>
    original.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.8);

/// Disponibiliza a capacidade pra árvore inteira.
class CapacidadeGalaxyScope extends InheritedWidget {
  const CapacidadeGalaxyScope({
    super.key,
    required this.capacidade,
    required super.child,
  });

  final CapacidadeGalaxy capacidade;

  static CapacidadeGalaxy? talvezDe(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<CapacidadeGalaxyScope>()
      ?.capacidade;

  @override
  bool updateShouldNotify(CapacidadeGalaxyScope old) =>
      old.capacidade != capacidade;
}

extension CapacidadeContexto on BuildContext {
  /// Capacidade do aparelho (scope do app ou leitura direta).
  CapacidadeGalaxy get capacidade =>
      CapacidadeGalaxyScope.talvezDe(this) ?? CapacidadeGalaxy.de(this);
}

/// Casca responsiva do app inteiro: centraliza e limita a largura
/// em tela grande, aplica fonte segura e publica a capacidade.
/// No celular comum não muda nada visualmente.
class CascaResponsivaGalaxy extends StatelessWidget {
  const CascaResponsivaGalaxy({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final capacidade = CapacidadeGalaxy.de(context);
    return MediaQuery(
      data: mq.copyWith(textScaler: escalaFonteSegura(mq.textScaler)),
      child: CapacidadeGalaxyScope(
        capacidade: capacidade,
        child: ColoredBox(
          // Fora da coluna central continua espaço profundo,
          // nunca faixa branca em tablet/fold.
          color: const Color(0xFF04081A),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: capacidade.larguraMaximaConteudo),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Rolagem com gesto de todo mundo: dedo, mouse, trackpad e
/// caneta (tablet, fold, desktop e web), sem perder o toque.
class RolagemGalaxy extends MaterialScrollBehavior {
  const RolagemGalaxy();

  @override
  Set<ui.PointerDeviceKind> get dragDevices => {
        ui.PointerDeviceKind.touch,
        ui.PointerDeviceKind.mouse,
        ui.PointerDeviceKind.trackpad,
        ui.PointerDeviceKind.stylus,
        ui.PointerDeviceKind.invertedStylus,
      };
}
