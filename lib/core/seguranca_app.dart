// Blindagem do cliente, preparada e honesta sobre o que está
// ligado ou não nesta versão de teste:
//
// - Assinatura APK v2/v3: ligada no build (android/app/build.gradle
//   + workflow). Alterar 1 bit invalida a assinatura; atualizar por
//   cima exige a mesma chave. A chave de release de verdade ainda
//   NÃO existe: hoje assina com a chave de teste (debug) e a chave
//   oficial entra como segredo do CI, nunca no repositório.
// - R8/ProGuard (minify + shrink) e ofuscação Dart (--obfuscate):
//   ligados no build de release pelo workflow. Dificulta ler o
//   código descompilado; não é segredo nem substitui servidor.
// - Certificate pinning: PREPARADO, desligado. Não há servidor
//   Galaxy Pay ainda, então não existe certificado pra fixar e
//   nenhum fingerprint foi inventado. Quando o servidor existir,
//   preenche `pinsPorHost` com o SHA-1 do certificado dele (valor
//   público) e o ApiClient passa a recusar qualquer outro.
// - Play Integrity: PREPARADO, desligado (playIntegrityAtivado =
//   false). Precisa de conta Play Console + servidor pra validar o
//   veredito; ligar sem isso não protege nada.
// - Root/emulador/instrumentação: a avaliação abaixo é a regra
//   pronta pra quando houver detecção real (plugin/servidor).
//   Nesta versão ela só avisa, nunca bloqueia o teste do Kleyson.
// - FLAG_SECURE (MainActivity): ligado — impede print/gravação
//   da tela e esconde o conteúdo nos aplicativos recentes.
// - Biometria: detecção REAL ligada (plugin lê BiometricManager:
//   tem hardware? já cadastrou?). Prompt de desbloqueio ainda
//   simulado/opcional; a chamada real entra com o lançamento.
//   Não coleta digital/rosto nem trava o teste.
// - NFC: detecção REAL ligada (NfcAdapter: tem? está ligado?),
//   permissão/feature opcionais no manifesto. Pix por aproximação
//   só com parceiro autorizado; sem NFC o app avisa, não promete.
// - iOS: código Dart é o mesmo (SafeArea, fonte, gestos); pasta
//   ios/ + Face ID/CoreNFC entram com conta Apple, sem fingir.
// - Banco local seguro (Passo 5): cache home/saldo/extrato
//   cifrado AES-256-GCM, chave gerada no aparelho e guardada no
//   Android Keystore (MainActivity), nunca no código. Offline
//   abre do cache; pendência sincroniza quando a rede voltar.
// - Segredo NUNCA no app: chave de parceiro, token e senha de
//   banco ficam só no servidor/cofre. O app só guarda dado de
//   teste no aparelho.

abstract final class ConfigSeguranca {
  /// Ligar só com Play Console + validação no servidor prontos.
  static const playIntegrityAtivado = false;

  /// Host -> fingerprints SHA-1 aceitos (hex, sem dois-pontos).
  /// Vazio = pinning desligado, validação TLS normal do sistema.
  static const pinsPorHost = <String, List<String>>{};

  static bool get pinningAtivado => pinsPorHost.isNotEmpty;
}

enum NivelAmbiente { ok, aviso, riscoAlto }

class AvaliacaoAmbiente {
  const AvaliacaoAmbiente(this.nivel, this.mensagem);
  final NivelAmbiente nivel;
  final String mensagem;
}

/// Regra pura de integridade do ambiente. Os sinais vêm da
/// detecção real quando ela existir; hoje ninguém chama com sinal
/// verdadeiro, então o resultado é sempre "ok" no teste.
AvaliacaoAmbiente avaliarAmbiente({
  bool rootDetectado = false,
  bool emuladorDetectado = false,
  bool instrumentacaoDetectada = false,
  bool instaladoForaDaLoja = false,
}) {
  if (instrumentacaoDetectada || rootDetectado) {
    return const AvaliacaoAmbiente(
      NivelAmbiente.riscoAlto,
      'Este aparelho parece modificado (root ou ferramenta de '
      'inspeção). Por segurança, transações de verdade ficariam '
      'bloqueadas aqui. Nesta versão de teste, nada muda.',
    );
  }
  if (emuladorDetectado || instaladoForaDaLoja) {
    return const AvaliacaoAmbiente(
      NivelAmbiente.aviso,
      'App fora da loja oficial ou em emulador: confere se baixou '
      'do canal oficial do Galaxy Pay.',
    );
  }
  return const AvaliacaoAmbiente(
      NivelAmbiente.ok, 'Ambiente sem sinal de risco.');
}

/// Confere o certificado apresentado pelo servidor contra os pins.
/// Sem pin configurado pro host, devolve true (TLS normal já
/// validou a cadeia) — pinning é camada extra, não substituto.
bool certificadoAceito(String host, String sha1Hex) {
  final pins = ConfigSeguranca.pinsPorHost[host];
  if (pins == null || pins.isEmpty) return true;
  final apresentado = sha1Hex.replaceAll(':', '').toLowerCase();
  return pins.any((p) => p.replaceAll(':', '').toLowerCase() == apresentado);
}
