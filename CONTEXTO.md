# Contexto do repo — Galaxy Pay (protótipo)

Convenções: português simples na UI; código Dart simples, um arquivo por tela quando crescer; sem pacotes pesados; sem animação contínua; cores: fundo #050914, ciano #22D3EE, dourado #F5B544, texto #E8F2FF.
Comandos: export JAVA_HOME=~/workspace/tools/jdk17 ANDROID_HOME=~/workspace/tools/android-sdk PATH=$JAVA_HOME/bin:~/workspace/tools/flutter/bin:$PATH; flutter analyze; flutter test; flutter build apk --release (assinado com chave debug p/ teste).
No-go: cobrança/pagamento/QR de cobrança/plano pago; CPF/senha reais; segredos; enviar dados a servidor; prometer banco real; animações pesadas (Moto E13 2GB).

## Estrutura (2027-01-01, v0.5.0)
- `lib/main.dart` — UI (login, cadastro 5 etapas, abas Início/Cartão/Ajuda/Perfil).
- `lib/core/validacao.dart` — validação pura (senha, CEP, CPF de teste, hash).
- `lib/data/conta.dart` — modelo da conta simulada (memória).
- `lib/data/cache_local.dart` — cache leve offline: CEP + estilo do cartão, com despejo; nunca senha/CPF.
- `lib/ui/animacao.dart` — transições fade/slide leves, respeita reduced motion.
Skills aplicadas: flutter-architecting-apps, flutter-animating-apps, flutter-building-forms, flutter-building-layouts, flutter-caching-data, flutter-expert.
Skills seguintes no mesmo APK v0.5.0: flutter-improving-accessibility, flutter-managing-state (EstadoApp ChangeNotifier), flutter-reducing-app-size (sem assets/fontes/deps, release tree-shake ícones, universal arm+arm64), flutter-testing-apps (analyze + 8 testes), flutter-theming-apps (lib/ui/tema.dart, Sora/fallback), onboarding (checklist primeiros passos), open-banking (Open Finance simulado revogável, sem senha). API real do Galaxy Pay não existe: camada HTTP pronta, ligação espera parceira autorizada.
