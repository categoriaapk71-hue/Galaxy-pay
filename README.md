# Galaxy Pay — Kotlin / Jetpack Compose

Versão Kotlin do aplicativo Galaxy Pay, feita do zero com nossa marca:
espaço profundo, ciano e dourado. **Teu dinheiro, tua órbita.**

> **Simulação:** saldo fictício, nenhum dinheiro real se move, não usa
> CPF nem senha de verdade. Conta real só com parceiro autorizado pelo
> Banco Central. O app principal continua sendo o Flutter; este é o
> projeto Kotlin (estudo/alternativa nativa).

## O que tem

- **Home em blocos:** cabeçalho com avatar, olho (mostra/oculta saldo),
  ajuda e convidar; "Olá, Kleyson"; Conta com saldo; carrossel
  Área Pix/Pagar/Transferir/Depositar/Recarga/Cobrar; Meus cartões;
  cartão pré-pago **sem fatura**.
- **Área Pix com autodetecção:** colou a chave, detecta o tipo
  (CPF, CNPJ, e-mail, telefone, aleatória), valida e mostra quem vai
  receber antes de confirmar. Exemplos pra testar:
  `maria.exemplo@teste.com`, `(21) 99999-0000`, `111.444.777-35`.
  Chave desconhecida não inventa destinatário.
- **Comprovante:** valor, tipo, Destino e Origem com CPF/CNPJ
  mascarado, instituição, chave mascarada e ID da transação.
  Dá pra compartilhar. Extrato abre o comprovante ao tocar.
- **Cartão:** estilos Nebulosa, Eclipse e Órbita (TON 618),
  bloqueio instantâneo, limite diário de R$ 10.000.
- **Segurança:** tela de bloqueio espacial com `BiometricPrompt` real
  (`FragmentActivity`), rebloqueio ao ir pra segundo plano
  (`ON_STOP` via `DisposableEffect`), `FLAG_SECURE` (sem print, sem
  conteúdo nos recentes), `allowBackup=false`, sem tráfego HTTP puro,
  nenhum segredo dentro do app. Sem biometria no aparelho, a
  simulação não trava o teste.
- **Depositar / Receber Pix:** chave de teste pra copiar e simulação
  do dinheiro entrando; saldo sobe e grava no histórico.
- **Cartão virtual + limite:** liga/desliga o virtual e ajusta o
  limite diário com Slider (R$ 100 a R$ 10.000), salvo no Room.
- **Persistência local (Room):** histórico de transações e
  configurações do cartão ficam no aparelho; saldo fictício e olho
  em preferências simples. No produto real, saldo e extrato vivem
  no servidor do parceiro.
- **MVVM + Navigation Compose:** `HomeViewModel` com
  `StateFlow<HomeUiState>`; rotas `home`, `pix_transfer`,
  `depositar`, `extrato`, `cartao`, `ajuda` e `comprovante/{txId}`.
  O olho oculta saldo, cartão e valores das transações.

## Estrutura

```
app/src/main/java/br/galaxypay/app/
  MainActivity.kt          navegação + FLAG_SECURE
  ui/theme/Theme.kt        cores, tipografia e formas Galaxy
  ui/screens/              Home, PixTransfer, Depositar, Extrato/Comprovante, Cartão, Ajuda, Lock
  model/Models.kt          UserAccount, Transaction, ShortcutAction
  viewmodel/HomeViewModel.kt
  pix/PixDetector.kt       autodetecção de chave Pix
  data/GalaxyDatabase.kt   Room (transações + configurações)
  data/LocalStore.kt       preferências simples da simulação
  security/BiometricGate.kt
```

## Como gerar o APK

### Pelo GitHub Actions (sem instalar nada)

O workflow `.github/workflows/build-apk.yml` gera o APK debug:
aba **Actions** → **Build Galaxy Pay Kotlin APK (debug)** →
**Run workflow** → baixa o artefato `galaxy-pay-kotlin-debug`.

### No computador (Android Studio)

1. Abre esta pasta no Android Studio (template não precisa: já é projeto).
2. Espera o Gradle sincronizar (Java 17, compileSdk 34).
3. **Run** no aparelho/emulador, ou terminal:

```bash
gradle :app:assembleDebug
# APK em app/build/outputs/apk/debug/app-debug.apk
```

## Próximas camadas (quando virar sistema real)

1. Parceiro autorizado (BaaS) + contrato — conta, Pix e cartão reais.
2. Backend próprio (API REST) com saldo no servidor, nunca no aparelho.
3. Chave de assinatura oficial fora do repositório, R8/ofuscação,
   Play Integrity e certificate pinning com o servidor real.
4. Biometria obrigatória antes da home e recuperação de conta.

## Arquitetura multi-módulos

- `:app` — casca, navegação, Hilt (DI), variants simulacao/producao, R8/AAB
- `:core-ui` — tema Galaxy (ciano/dourado espacial) e componentes
- `:core-database` — Room, modelos, estado da home
- `:core-network` — Retrofit/OkHttp, CertificatePinner preparado (pins vazios, sem hash inventado), SDUI pull-to-refresh, logging só debug sem token
- `:feature-pix` — Pix, depositar/receber, comprovante texto+PNG
- `:feature-cards` — cartão pré-pago, compra sem fatura, limite Room
- `:feature-home` — home, extrato clicável, biometria, ViewModel StateFlow

## Offline-first e segurança local

- Room cifrado com SQLCipher; chave aleatória protegida pelo Android
  Keystore, sem senha hardcoded.
- SDUI offline-first: home lê o cache do Room, pull-to-refresh
  sincroniza via Retrofit e grava no cache; sem rede, usa o cache.
- Backend (desenho): `banco-ledger-postgres.sql` — ledger imutável,
  saldo = soma dos lançamentos, idempotência, sem CPF completo.
  Nada conectado a dinheiro real.

<!-- ci -->

<!-- ci rerun -->
