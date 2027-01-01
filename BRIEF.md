# Brief — Galaxy Pay APK de teste (método Claude Code)

GOAL: APK Flutter instalável no Moto E13 (Android 13 Go, 2GB RAM) para Kleyson testar login, criação de conta e estabilidade. Protótipo fictício/simulado, custo zero, sem dinheiro real.
SCOPE: login simulado (usuário/CPF fictício + senha mín. 8 letra/número/especial), criação de conta em etapas com CEP automático ViaCEP (só número/complemento), home simples simulada (saldo fictício, cartão Nebulosa/Eclipse/Órbita, ajuda/bot simples). NÃO tocar: sem cobrança de nada — sem botão Cobrar, sem QR de cobrança, sem plano pago, sem pagamento, sem Pix real. Sem parceira, sem servidor.
PATTERN: telas simples Material, identidade espaço profundo + ciano + dourado TON 618, slogan "Teu dinheiro, tua órbita.", sem animações pesadas, leve para 2GB RAM.
TESTS: flutter analyze, flutter test (validações), build APK, conferir tamanho/pacote com aapt.
GUARDRAILS: nunca coletar/guardar CPF ou senha real — aviso na tela "protótipo: use dados fictícios"; guardar só localmente hash simples ou nada; nada enviado a servidor (exceto consulta pública de CEP); sem segredos em prompt/código.

## Plano (>5 arquivos, antes de editar)
1. Instalar JDK17 + Android cmdline-tools + Flutter em ~/workspace/tools, aceitar licenças.
2. flutter create projeto, ajustar pubspec/manifest (nome Galaxy Pay, internet só p/ ViaCEP).
3. lib/main.dart: tema + rotas; telas login, cadastro etapas, home, ajuda.
4. Validações puras testáveis + test/widget_test.dart.
5. analyze + test, corrigir em pedaços pequenos, ler diff.
6. build apk, copiar para ~/workspace/your_files/galaxy-pay-teste.apk, conferir aapt.
