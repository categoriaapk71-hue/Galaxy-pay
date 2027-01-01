import 'package:flutter/material.dart';

import 'tema.dart';

/// Privacidade e segurança do Galaxy Pay — fase atual (01/01/2027).
/// Português simples, sem juridiquês e sem promessa que não dá pra cumprir:
/// protótipo simulado, não é banco licenciado, sem dinheiro real hoje.
/// Revisão jurídica entra antes do lançamento real com parceiro autorizado.
abstract final class PrivacidadeSeguranca {
  static const vigencia = '01/01/2027';
  static const contato = 'categoriaapk71@gmail.com';
  static const avisoDesenvolvimento =
      'Galaxy Pay em desenvolvimento com parceiro autorizado em preparação; nesta versão de teste nenhum dinheiro real se move e não uses CPF/senha real';

  static const privacidadeTitulo = 'Política de privacidade';
  static const segurancaTitulo = 'Termos de segurança';

  static const privacidadeSecoes = <(String, String)>[
    (
      'Primeiro, a verdade sobre hoje',
      'O Galaxy Pay está em protótipo simulado. Ainda não é banco licenciado, '
          'não abre conta de verdade e não movimenta dinheiro real. '
          'Teu dinheiro, tua órbita — mas hoje é só teste, tá?',
    ),
    (
      'O que o aplicativo NÃO coleta',
      'No APK de teste a gente não coleta CPF de verdade, senha de verdade, '
          'número de cartão nem dado bancário real. Usa só dados fictícios: '
          'tem botão pra gerar CPF de teste. Os dados fictícios do cadastro '
          'ficam só no teu aparelho, na memória do app; fechou o app, a conta '
          'de teste some. Só ficam guardadas no aparelho preferências simples, '
          'como o estilo do cartão e o tipo de desbloqueio — sem senha e sem CPF.',
    ),
    (
      'A única consulta que sai do aparelho',
      'Quando você digita um CEP no cadastro, o app consulta só esse CEP num '
          'serviço público de endereços (ViaCEP) pra preencher rua, bairro e '
          'cidade. Não vai nome, CPF, senha nem nenhum outro dado teu nessa consulta.',
    ),
    (
      'Lista de espera',
      'Se você entrar na lista de espera no site/base do Galaxy Pay, a gente '
          'guarda só: nome, WhatsApp ou e-mail, profissão e, se você quiser, '
          'quem te indicou. Nada de CPF, senha ou dado bancário. '
          'A finalidade é só te avisar quando o Galaxy Pay abrir de verdade e '
          'entender quem tem interesse. Essa lista fica na área do fundador, '
          'cliente e visitante não veem os dados de ninguém.',
    ),
    (
      'Cookies e telemetria',
      'O aplicativo de teste não usa cookies, não tem rastreador de '
          'publicidade e não manda telemetria do teu uso. Se um dia isso mudar, '
          'a gente avisa aqui antes, em português simples.',
    ),
    (
      'Compartilhamento no futuro',
      'Hoje a gente não compartilha teus dados com parceiro nenhum pra abrir '
          'conta, porque a conta real ainda não existe. No futuro, a conta de '
          'verdade só abre com instituição parceira autorizada pelo Banco '
          'Central (parceiro BaaS) e com contrato assinado. Operações próprias '
          'do Galaxy Pay podem usar serviços como a Asaas, sempre pelo servidor, '
          'nunca com chave dentro do aplicativo. Antes de coletar qualquer dado '
          'real, esta política vai ser atualizada, o parceiro vai aparecer '
          'claramente no app e você vai saber o que é compartilhado e pra quê.',
    ),
    (
      'Teus direitos (LGPD)',
      'Você pode pedir, a qualquer hora: ver quais dados teus a gente tem, '
          'corrigir dado errado, apagar teus dados da lista de espera e revogar '
          'um consentimento que você deu. É só chamar no contato oficial aqui '
          'embaixo. A gente responde sem burocracia e sem juridiquês.',
    ),
    (
      'Como a gente protege',
      'Chave secreta de parceiro fica só no cofre do servidor — nunca no '
          'código, nunca dentro do APK, nunca na tela e nunca em registro (log). '
          'Log de erro não guarda CPF, senha nem chave. O painel do fundador é '
          'fechado: visitante e cliente não veem dado de cadastro de ninguém. '
          'Nenhum sistema é 100% à prova de tudo, então a gente não promete '
          'proteção absoluta — promete cuidado, transparência e aviso rápido '
          'se algo der errado.',
    ),
    (
      'Contato oficial',
      'Dúvida sobre privacidade ou teus dados: $contato. '
          'É o canal oficial nesta fase. Desconfia de qualquer outro endereço '
          'pedindo dado teu em nome do Galaxy Pay.',
    ),
    (
      'Vigência e mudanças',
      'Esta política vale a partir de $vigencia, pra fase de protótipo. '
          'Antes do lançamento real, ela passa por revisão jurídica e é '
          'atualizada com as regras do parceiro autorizado. Mudança importante '
          'é avisada no app antes de valer.',
    ),
  ];

  static const segurancaSecoes = <(String, String)>[
    (
      'A regra número um',
      'O Galaxy Pay NUNCA pede tua senha, código de confirmação, CPF completo '
          'ou número de cartão no chat, no WhatsApp, por telefone ou por e-mail. '
          'Nem o robozinho pede. Se alguém pedir — mesmo usando nosso nome, '
          'logo ou foto — é golpe. Não passa, bloqueia e avisa a gente.',
    ),
    (
      'Hoje é protótipo, sem dinheiro real',
      'Nesta fase tudo é simulado: saldo, Pix, boleto, recarga e cartão são '
          'de mentirinha, pra testar. Não deposita dinheiro em conta nenhuma '
          'em nome do Galaxy Pay e não paga taxa pra “liberar” conta, limite '
          'ou cartão. Quem cobrar isso está te enganando.',
    ),
    (
      'Antes de confirmar qualquer pagamento',
      'Confere sempre nome de quem recebe e valor, com calma, antes de '
          'confirmar — no Pix simulado de hoje e, principalmente, no Pix real '
          'do futuro. Golpista adora pressa: “paga agora que acaba”, “não conta '
          'pra ninguém”, “troquei de número”. Pressa e segredo são sinal de golpe.',
    ),
    (
      'Cartão, limite e bloqueio',
      'Perdeu o cartão ou viu compra estranha? Bloqueia na hora na aba Cartão '
          '— virtual e físico bloqueiam separados. Mantém teu limite num valor '
          'que você aguenta e só aumenta quando precisar. No protótipo tudo isso '
          'é simulado; na conta real, bloqueio e limite valem de verdade.',
    ),
    (
      'Teu aparelho e tua senha',
      'Guarda teu celular e tua senha: eles são tua responsabilidade. Usa '
          'biometria ou senha do aparelho no desbloqueio (Início > Desbloqueio '
          'do aparelho) — a gente nunca coleta tua digital nem tua senha. '
          'Não usa a mesma senha de outros aplicativos e não empresta o aparelho '
          'desbloqueado pra desconhecido.',
    ),
    (
      'Sessões e acessos',
      'Saiu da conta num aparelho que não é teu? Fecha o app e usa “Sair da '
          'conta”. Na conta real, sessões abertas vão poder ser vistas e '
          'encerradas, e acesso estranho vai gerar aviso. Se receber aviso que '
          'não reconhece, troca a senha e chama a gente pelo canal oficial.',
    ),
    (
      'Antifraude e MED no futuro',
      'Quando a conta real abrir com parceiro autorizado pelo Banco Central, '
          'entram as proteções oficiais do Pix: análise antifraude e o MED '
          '(Mecanismo Especial de Devolução), que pode bloquear e devolver '
          'dinheiro em caso de golpe comprovado, seguindo as regras do Banco '
          'Central. Hoje, sem Pix real, isso ainda não está ativo — e a gente '
          'não promete devolução garantida em nenhum caso.',
    ),
    (
      'Golpe e engenharia social',
      'Golpista se passa por banco, suporte, entregador, parente ou até por '
          'mim, o robozinho. Ele tenta te assustar ou te apressar pra você '
          'passar código, instalar aplicativo estranho ou fazer Pix pra “conta '
          'segura”. Não existe conta segura de terceiro. Desliga, respira e '
          'confere pelo canal oficial dentro do app.',
    ),
    (
      'Canal oficial, protocolo e pessoa real',
      'Ajuda de verdade é aqui dentro: aba Ajuda, perguntas frequentes e o '
          'robozinho, que passa pra uma pessoa real com número de protocolo '
          'quando não resolve. Contato oficial nesta fase: $contato. '
          'Guarda teu protocolo pra acompanhar o caso sem repetir tudo.',
    ),
    (
      'Órbita Segura fora de casa',
      'A Órbita Segura é nossa camada extra fora de casa: fora do teu '
          'Wi-Fi de confiança, o limite de Pix e transferência fica menor '
          'e o boleto tem um teto, pra limitar o estrago se pegarem teu '
          'celular na rua. Neste protótipo é simulação e o app não lê o '
          'nome real da tua rede — tu só marca a preferência no aparelho. '
          'Liga ou desliga em Início > Tudo num lugar só > Segurança.',
    ),
    (
      'Wi-Fi público e cartão salvo',
      'Evita conta de banco e Pix em Wi-Fi público; prefere dados móveis '
          'ou o Wi-Fi de casa e confere o nome exato da rede. Nunca salva '
          'número de cartão em site, bloco de notas ou foto. Usa o cartão '
          'virtual dentro do app, que bloqueia na hora na aba Cartão.',
    ),
    (
      'Celular roubado ou perdido',
      'Apaga o aparelho à distância (Android: Encontre Meu Dispositivo; '
          'iPhone: app Buscar), bloqueia cartão e conta, avisa teus '
          'outros bancos e a operadora, troca as senhas importantes e faz '
          'boletim de ocorrência. Guia passo a passo em Ajuda > Celular '
          'roubado ou perdido, com canal oficial, protocolo e pessoa real.',
    ),
    (
      'Baixa só o aplicativo oficial',
      'Baixa o Galaxy Pay só da loja oficial do teu aparelho, conferindo '
          'o desenvolvedor. Nesta fase de teste, o APK só vem pelo canal '
          'oficial do Kleyson. APK fora da loja é risco: aplicativo falso '
          'com nossa marca pode roubar tua senha. Na dúvida, pergunta em '
          '$contato antes de instalar.',
    ),
    (
      'Avisos do teu jeito',
      'Tu escolhe ser avisado no app, no WhatsApp ou por e-mail, e de '
          'quê: transações, compras no cartão e segurança. Neste '
          'protótipo a escolha fica só no teu aparelho e nenhum aviso '
          'real é enviado. Ajusta em Ajuda > Notificações.',
    ),
    (
      'Sem promessa milagrosa',
      'A gente não promete proteção absoluta nem rendimento, ganho fácil ou '
          'limite garantido. Segurança é trabalho dos dois lados: a gente cuida '
          'do sistema e você cuida da tua senha, do teu aparelho e da conferência '
          'antes de pagar. Estes termos valem a partir de $vigencia e serão '
          'revisados, com revisão jurídica, antes do lançamento real.',
    ),
  ];

  /// Resposta curta do bot: aponta a política, nunca pede dado sensível.
  static const respostaBotPrivacidade =
      'Privacidade em resumo: hoje é protótipo simulado, sem banco licenciado '
      'e sem dinheiro real. O app não coleta CPF, senha nem dado bancário de '
      'verdade — dado fictício fica só no teu aparelho. Lista de espera guarda '
      'só nome, WhatsApp ou e-mail, profissão e indicação opcional. '
      'Lê completo em Ajuda > Política de privacidade. Pra ver, corrigir ou '
      'apagar teus dados, chama $contato. Nunca me manda senha, código ou CPF, tá?';

  static const respostaBotSeguranca =
      'Segurança em resumo: o Galaxy Pay nunca pede senha, código, CPF completo '
      'ou número de cartão no chat — se pedirem, é golpe. Confere nome e valor '
      'antes de qualquer Pix, bloqueia o cartão na aba Cartão se der problema '
      'e usa biometria ou senha do aparelho. Hoje tudo é simulado, sem dinheiro '
      'real. Lê completo em Ajuda > Termos de segurança. Não resolveu? Te passo '
      'pra uma pessoa real com protocolo.';
}

void abrirPrivacidade(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaPrivacidadeSeguranca(privacidade: true),
  ));
}

void abrirSeguranca(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaPrivacidadeSeguranca(privacidade: false),
  ));
}

class PaginaPrivacidadeSeguranca extends StatelessWidget {
  const PaginaPrivacidadeSeguranca({super.key, required this.privacidade});
  final bool privacidade;

  @override
  Widget build(BuildContext context) {
    final titulo = privacidade
        ? PrivacidadeSeguranca.privacidadeTitulo
        : PrivacidadeSeguranca.segurancaTitulo;
    final secoes = privacidade
        ? PrivacidadeSeguranca.privacidadeSecoes
        : PrivacidadeSeguranca.segurancaSecoes;
    return Scaffold(
      backgroundColor: CoresGalaxy.fundoEscuro,
      appBar: AppBar(
        backgroundColor: CoresGalaxy.fundoEscuro,
        foregroundColor: CoresGalaxy.texto,
        title: Text(titulo),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Text(titulo,
                style: const TextStyle(
                    fontFamily: fonteTitulo,
                    fontFamilyFallback: fontesFallback,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: CoresGalaxy.texto)),
            const SizedBox(height: 8),
            const Text(
              'Em português simples, sem juridiquês. '
              'Vale a partir de ${PrivacidadeSeguranca.vigencia}.',
              style: TextStyle(color: CoresGalaxy.suave, height: 1.45),
            ),
            const SizedBox(height: 8),
            const Text(
              '${PrivacidadeSeguranca.avisoDesenvolvimento}. '
              'Ainda não é banco licenciado.',
              style: TextStyle(
                  color: CoresGalaxy.suave, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 20),
            for (final (cabecalho, corpo) in secoes) ...[
              Text(cabecalho,
                  style: const TextStyle(
                      color: CoresGalaxy.ciano,
                      fontWeight: FontWeight.bold,
                      fontSize: 17)),
              const SizedBox(height: 6),
              Text(corpo,
                  style: const TextStyle(
                      color: CoresGalaxy.texto, fontSize: 15, height: 1.5)),
              const SizedBox(height: 18),
            ],
            const Text(
              'Teu dinheiro, tua órbita. 🚀',
              style: TextStyle(
                  color: CoresGalaxy.dourado, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
