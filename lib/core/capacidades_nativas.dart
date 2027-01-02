// Capacidades nativas do aparelho: biometria e NFC.
//
// Detecção DE VERDADE no Android (plugin local galaxy_cofre lê
// BiometricManager/NfcAdapter do sistema). O que ainda NÃO existe,
// dito sem fingir:
// - Prompt de biometria (digital/rosto) pra desbloquear: entra com
//   o lançamento, junto da conta de verdade. Hoje a detecção só
//   informa se o aparelho tem e se já cadastrou.
// - Pix por aproximação: precisa de parceiro autorizado + NFC.
//   A detecção mostra se este celular tem NFC e se está ligado;
//   sem NFC (ex.: Moto E13) o app avisa em vez de prometer.
// - iOS: Face ID/Touch ID e CoreNFC entram com a pasta ios/ e a
//   conta Apple; aqui devolve "não detectado" sem quebrar.
import 'package:flutter/services.dart';

class CapacidadesNativas {
  const CapacidadesNativas({
    this.biometriaHardware = false,
    this.biometriaCadastrada = false,
    this.nfcHardware = false,
    this.nfcLigado = false,
    this.detectado = false,
  });

  /// Aparelho tem leitor de digital/rosto.
  final bool biometriaHardware;

  /// Cliente já cadastrou digital/rosto no sistema.
  final bool biometriaCadastrada;

  /// Aparelho tem NFC.
  final bool nfcHardware;

  /// NFC ligado nas configurações.
  final bool nfcLigado;

  /// A leitura nativa respondeu (false = plataforma sem plugin,
  /// ex.: iOS/web/teste; trate como "não sei", nunca como "não tem"
  /// pra fins de bloquear alguém).
  final bool detectado;

  bool get biometriaPronta => biometriaHardware && biometriaCadastrada;
  bool get nfcPronto => nfcHardware && nfcLigado;

  /// Texto simples pro cliente, sem termo técnico solto.
  String get resumoBiometria {
    if (!detectado) return 'Biometria em preparação neste aparelho.';
    if (biometriaPronta) {
      return 'Teu celular tem biometria cadastrada. '
          'O desbloqueio por digital/rosto entra com a conta de verdade.';
    }
    if (biometriaHardware) {
      return 'Teu celular tem biometria, mas nada cadastrado ainda. '
          'Cadastra em Configurações > Segurança do aparelho.';
    }
    return 'Este celular não tem biometria. '
        'A senha continua valendo do mesmo jeito.';
  }

  String get resumoNfc {
    if (!detectado) return 'NFC em preparação neste aparelho.';
    if (nfcPronto) {
      return 'Teu celular tem NFC ligado: pronto pro Pix por '
          'aproximação quando o parceiro autorizado entrar.';
    }
    if (nfcHardware) {
      return 'Teu celular tem NFC, mas está desligado. '
          'Liga em Configurações > Conexões.';
    }
    return 'Este celular não tem NFC, então Pix por aproximação '
        'não funciona nele. Pix por chave e QR funcionam normal.';
  }
}

abstract final class DetectorCapacidades {
  static const _canal = MethodChannel('br.galaxypay/cofre');

  /// Lê biometria/NFC do sistema. Nunca lança: sem plugin ou sem
  /// permissão, devolve não-detectado e o app segue.
  static Future<CapacidadesNativas> detectar() async {
    try {
      final r = await _canal.invokeMapMethod<String, Object?>('capacidades');
      if (r == null) return const CapacidadesNativas();
      bool sim(String chave) => r[chave] == true;
      return CapacidadesNativas(
        biometriaHardware: sim('biometriaHardware'),
        biometriaCadastrada: sim('biometriaCadastrada'),
        nfcHardware: sim('nfcHardware'),
        nfcLigado: sim('nfcLigado'),
        detectado: true,
      );
    } on MissingPluginException {
      return const CapacidadesNativas();
    } on PlatformException {
      return const CapacidadesNativas();
    }
  }
}
