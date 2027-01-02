import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/core/capacidade_aparelho.dart';
import 'package:galaxy_pay/core/capacidades_nativas.dart';
import 'package:galaxy_pay/ui/tema.dart';

void main() {
  group('qualidade por aparelho', () {
    test('120 Hz vira alta, 90 Hz também', () {
      expect(
          CapacidadeGalaxy.decidirQualidade(
              taxaAtualizacao: 120,
              menorLado: 393,
              densidade: 3,
              semAnimacao: false),
          QualidadeGalaxy.alta);
      expect(
          CapacidadeGalaxy.decidirQualidade(
              taxaAtualizacao: 90,
              menorLado: 360,
              densidade: 2.6,
              semAnimacao: false),
          QualidadeGalaxy.alta);
    });

    test('celular atual 60 Hz vira equilibrada', () {
      expect(
          CapacidadeGalaxy.decidirQualidade(
              taxaAtualizacao: 60,
              menorLado: 393,
              densidade: 2.75,
              semAnimacao: false),
          QualidadeGalaxy.equilibrada);
    });

    test('Moto E13 (720p, 60 Hz) fica no essencial leve', () {
      expect(
          CapacidadeGalaxy.decidirQualidade(
              taxaAtualizacao: 60,
              menorLado: 360,
              densidade: 2,
              semAnimacao: false),
          QualidadeGalaxy.essencial);
    });

    test('reduzir animações sempre essencial, mesmo 120 Hz', () {
      expect(
          CapacidadeGalaxy.decidirQualidade(
              taxaAtualizacao: 120,
              menorLado: 430,
              densidade: 3,
              semAnimacao: true),
          QualidadeGalaxy.essencial);
    });

    test('qualidade maior = mais estrelas e cache, sem exagero', () {
      CapacidadeGalaxy cap(QualidadeGalaxy q) => CapacidadeGalaxy(
            qualidade: q,
            faixa: FaixaTelaGalaxy.compacta,
            taxaAtualizacao: 60,
            largura: 393,
            altura: 852,
            densidade: 3,
            semAnimacao: false,
            altoContraste: false,
            escalaFonte: 1,
          );
      final fraca = cap(QualidadeGalaxy.essencial);
      final forte = cap(QualidadeGalaxy.alta);
      expect(forte.estrelasFundo.$1, greaterThan(fraca.estrelasFundo.$1));
      expect(forte.cacheImagens.$2, greaterThan(fraca.cacheImagens.$2));
      expect(fraca.cacheImagens, (50, 10 << 20));
    });
  });

  group('responsivo', () {
    test('faixas por largura', () {
      expect(CapacidadeGalaxy.decidirFaixa(360), FaixaTelaGalaxy.compacta);
      expect(CapacidadeGalaxy.decidirFaixa(700), FaixaTelaGalaxy.media);
      expect(CapacidadeGalaxy.decidirFaixa(1024), FaixaTelaGalaxy.ampla);
    });

    testWidgets('tela grande centraliza e limita a largura', (tester) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(
        home: CascaResponsivaGalaxy(
          child: Scaffold(body: SizedBox.expand(key: Key('conteudo'))),
        ),
      ));
      final tamanho = tester.getSize(find.byKey(const Key('conteudo')));
      expect(tamanho.width, lessThanOrEqualTo(880));
      expect(tester.takeException(), isNull);
    });

    testWidgets('celular comum usa a largura toda', (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(
        home: CascaResponsivaGalaxy(
          child: Scaffold(body: SizedBox.expand(key: Key('conteudo'))),
        ),
      ));
      expect(tester.getSize(find.byKey(const Key('conteudo'))).width, 360);
    });
  });

  group('acessibilidade', () {
    test('fonte grande respeitada com teto seguro', () {
      expect(escalaFonteSegura(const TextScaler.linear(1.4)).scale(10), 14);
      expect(escalaFonteSegura(const TextScaler.linear(3)).scale(10), 18);
      expect(escalaFonteSegura(const TextScaler.linear(0.5)).scale(10), 8.5);
    });

    test('temas claro e alto contraste existem com identidade Galaxy', () {
      final claro = temaGalaxyClaro();
      expect(claro.brightness, Brightness.light);
      expect(claro.scaffoldBackgroundColor, const Color(0xFFEEF4FF));
      final contraste = temaGalaxyAltoContraste();
      expect(contraste.scaffoldBackgroundColor, Colors.black);
      expect(contraste.colorScheme.onSurface, Colors.white);
      expect(contraste.colorScheme.primary, CoresGalaxy.ciano);
    });
  });

  group('capacidades nativas (textos honestos)', () {
    test('sem NFC avisa sem prometer aproximação', () {
      const cap = CapacidadesNativas(detectado: true);
      expect(cap.nfcPronto, isFalse);
      expect(cap.resumoNfc, contains('não tem NFC'));
      expect(cap.resumoBiometria, contains('não tem biometria'));
    });

    test('com NFC ligado e biometria cadastrada reconhece', () {
      const cap = CapacidadesNativas(
        biometriaHardware: true,
        biometriaCadastrada: true,
        nfcHardware: true,
        nfcLigado: true,
        detectado: true,
      );
      expect(cap.nfcPronto, isTrue);
      expect(cap.biometriaPronta, isTrue);
      expect(cap.resumoNfc, contains('NFC ligado'));
    });

    test('sem detecção não afirma que não tem', () {
      const cap = CapacidadesNativas();
      expect(cap.resumoNfc, contains('em preparação'));
    });
  });
}
