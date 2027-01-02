import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/capacidade_aparelho.dart';
import 'core/validacao.dart';
import 'data/api_client.dart';
import 'data/cache_local.dart';
import 'data/conta.dart';
import 'data/pix_chave.dart';
import 'ui/cartao_detalhe.dart';
import 'ui/central_protecao.dart';
import 'ui/animacao_3d.dart';
import 'ui/home_sdui.dart';
import 'viewmodel/home_view_model.dart';
import 'ui/pix_modalidades.dart';
import 'ui/recuperacao_dados.dart';
import 'ui/tema.dart';
import 'ui/seu_dinheiro.dart';

export 'core/validacao.dart';

// Tokens Galaxy Pay (visual-design-foundations: grade 8pt, escala tipográfica)
const fundo = CoresGalaxy.fundoEscuro;
const superficie = CoresGalaxy.superficie;
const superficie2 = CoresGalaxy.superficie2;
const ciano = CoresGalaxy.ciano;
const dourado = CoresGalaxy.dourado;
const texto = CoresGalaxy.texto;
const suave = CoresGalaxy.suave;
const erroCor = CoresGalaxy.erro;
const lilas = CoresGalaxy.lilas;
const tinta = CoresGalaxy.tinta;
const suaveClaro = CoresGalaxy.suaveClaro;
const azulBotao = CoresGalaxy.azul;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Cache de imagem pelo aparelho: pequeno no fraco (Moto E13,
  // 2 GB), folgado no moderno. Detecta pela tela/sistema.
  final (cacheQtd, cacheBytes) = CapacidadeGalaxy.inicial().cacheImagens;
  PaintingBinding.instance.imageCache.maximumSize = cacheQtd;
  PaintingBinding.instance.imageCache.maximumSizeBytes = cacheBytes;
  // Tela cheia moderna (edge-to-edge): fundo espacial atrás das
  // barras do sistema, ícones claros. SafeArea das telas protege
  // o conteúdo em qualquer aparelho (notch, furo, gestos).
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  ));
  // Cache leve (CEP + estilo do cartão), sem senha/CPF. Não trava a abertura.
  await CacheLocal.instancia.carregar();
  if (CacheLocal.instancia.estiloCartao.isNotEmpty) {
    conta.estiloCartao = CacheLocal.instancia.estiloCartao;
  }
  conta.desbloqueio = CacheLocal.instancia.desbloqueio;
  // Movimentações simuladas salvas neste aparelho voltam pra conta;
  // toda operação nova salva de novo (só dado mascarado, sem senha).
  CacheLocal.instancia.restaurarContaSimulada(conta);
  conta.addListener(() {
    CacheLocal.instancia.capturarContaSimulada(conta);
    CacheLocal.instancia.salvar();
  });
  runApp(const GalaxyPayApp());
}

/// Rotas nomeadas do app (flutter-implementing-navigation-and-routing).
abstract final class Rotas {
  static const login = '/login';
  static const cadastro = '/cadastro';
  static const home = '/home';
  static const ajuda = '/ajuda';
  static const openFinance = '/open-finance';
}

class GalaxyPayApp extends StatelessWidget {
  const GalaxyPayApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galaxy Pay',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      // Identidade oficial: espaço profundo escuro em todo
      // aparelho. Tema claro pronto em temaGalaxyClaro() pra
      // quando os tokens forem por tema (não ligar antes: tela
      // ficaria misturada). Alto contraste do sistema é respeitado.
      theme: temaGalaxyEscuro(),
      darkTheme: temaGalaxyEscuro(),
      highContrastTheme: temaGalaxyAltoContraste(),
      highContrastDarkTheme: temaGalaxyAltoContraste(),
      themeMode: ThemeMode.dark,
      // Rolagem com dedo, mouse, trackpad e caneta.
      scrollBehavior: const RolagemGalaxy(),
      // Responsivo global: tela grande centraliza/limita largura,
      // fonte grande respeitada com teto seguro, capacidade do
      // aparelho publicada pra animações adaptativas.
      builder: (context, child) =>
          CascaResponsivaGalaxy(child: child ?? const SizedBox.shrink()),
      initialRoute: Rotas.cadastro,
      onGenerateRoute: (settings) {
        final pagina = switch (settings.name) {
          Rotas.cadastro => const CadastroPage(),
          // Guarda: home/ajuda só com conta de teste criada/entrado.
          Rotas.home =>
            conta.usuario.isEmpty ? const LoginPage() : const ShellPage(),
          Rotas.ajuda => conta.usuario.isEmpty
              ? const LoginPage()
              : const ShellPage(abaInicial: 3),
          Rotas.openFinance =>
            conta.usuario.isEmpty ? const LoginPage() : const OpenFinancePage(),
          _ => const LoginPage(),
        };
        return rotaAnimada(pagina, settings: settings);
      },
    );
  }
}

// Logo do espaço galaxy-pay-app: G branco em quadrado gradiente azul-ciano-dourado + anel orbital.
class Orbita extends StatelessWidget {
  const Orbita({super.key, this.tamanho = 72});
  final double tamanho;
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Logo Galaxy Pay',
        child: SizedBox(
            width: tamanho,
            height: tamanho,
            child: Stack(alignment: Alignment.center, children: [
              Container(
                  width: tamanho * 0.82,
                  height: tamanho * 0.82,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(tamanho * 0.28),
                      gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF2F5CFF),
                            Color(0xFF0E9BC4),
                            Color(0xFFFFC24B)
                          ]),
                      boxShadow: [
                        BoxShadow(
                            color: ciano.withOpacity(0.45),
                            blurRadius: 22,
                            offset: const Offset(0, 8))
                      ]),
                  alignment: Alignment.center,
                  child: Text('G',
                      style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w900,
                          fontSize: tamanho * 0.42))),
              Transform.rotate(
                  angle: -0.31,
                  child: Container(
                      width: tamanho * 1.05,
                      height: tamanho * 0.42,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.elliptical(
                              tamanho * 0.55, tamanho * 0.22)),
                          border: Border.all(
                              color: const Color(0xFF67E8F9).withOpacity(0.55),
                              width: 1.5)))),
            ])),
      );
}

const avisoDesenvolvimento =
    'Galaxy Pay em desenvolvimento com parceiro autorizado em preparação; nesta versão de teste nenhum dinheiro real se move e não uses CPF/senha real';

/// Aviso honesto pequeno, só em Ajuda/Privacidade — sem banner nas
/// telas principais da versão cliente.
Widget aviso() =>
    const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.info_outline, color: suave, size: 18),
      SizedBox(width: 8),
      Expanded(
          child: Text(
        '$avisoDesenvolvimento.',
        style: TextStyle(color: suave, height: 1.4, fontSize: 13),
      )),
    ]);

Widget cabecalho(String titulo, {String? subtitulo}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(children: [
          Orbita(tamanho: 48),
          SizedBox(width: 12),
          Flexible(
              child: Text('GALAXY PAY',
                  style: TextStyle(
                      color: ciano,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                      fontSize: 15))),
        ]),
        const SizedBox(height: 24),
        Text(titulo,
            style: const TextStyle(
                fontSize: 30,
                height: 1.15,
                fontWeight: FontWeight.bold,
                color: texto)),
        const SizedBox(height: 8),
        Text(subtitulo ?? 'Teu dinheiro, tua órbita.',
            style: const TextStyle(color: suave, fontSize: 16, height: 1.4)),
      ],
    );

Widget erroBox(String? erro) => erro == null
    ? const SizedBox.shrink()
    : Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: const Color(0xFF3A1210),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: erroCor)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.error_outline, color: erroCor, size: 22),
            const SizedBox(width: 12),
            Expanded(
                child: Text(erro,
                    style: const TextStyle(color: erroCor, height: 1.4))),
          ]),
        ));

InputDecoration _decClaro(String label,
    {String? hint, String? helper, IconData? icon}) {
  OutlineInputBorder borda(Color cor, [double largura = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cor, width: largura),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    helperText: helper,
    filled: true,
    fillColor: Colors.white,
    labelStyle: const TextStyle(color: suaveClaro),
    floatingLabelStyle:
        const TextStyle(color: azulBotao, fontWeight: FontWeight.w600),
    hintStyle: const TextStyle(color: Color(0xFF6B7699)),
    helperStyle: const TextStyle(color: suaveClaro),
    errorStyle: const TextStyle(color: Color(0xFFB3261E), fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    prefixIcon: icon == null ? null : Icon(icon, color: azulBotao),
    border: borda(const Color(0xFFC9D2F2)),
    enabledBorder: borda(const Color(0xFFC9D2F2)),
    focusedBorder: borda(azulBotao, 2),
    errorBorder: borda(const Color(0xFFB3261E)),
    focusedErrorBorder: borda(const Color(0xFFB3261E), 2),
  );
}

class CampoSenha extends StatefulWidget {
  const CampoSenha(
      {super.key,
      required this.controller,
      required this.label,
      this.helper,
      this.autofill,
      this.onChanged,
      this.claro = false,
      this.validator});
  final TextEditingController controller;
  final String label;
  final String? helper;
  final List<String>? autofill;
  final ValueChanged<String>? onChanged;
  final bool claro;
  final FormFieldValidator<String>? validator;
  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool mostrar = false;
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        obscureText: !mostrar,
        style:
            widget.claro ? const TextStyle(color: tinta, fontSize: 16) : null,
        autofillHints: widget.autofill,
        textInputAction: TextInputAction.done,
        onChanged: widget.onChanged,
        decoration: (widget.claro
                ? _decClaro(widget.label,
                    helper: widget.helper, icon: Icons.lock_outline)
                : InputDecoration(
                    labelText: widget.label,
                    helperText: widget.helper,
                    prefixIcon: const Icon(Icons.lock_outline, color: suave),
                  ))
            .copyWith(
          suffixIcon: IconButton(
            tooltip: mostrar ? 'Ocultar senha' : 'Mostrar senha',
            icon: Icon(mostrar ? Icons.visibility_off : Icons.visibility,
                color: widget.claro ? azulBotao : ciano),
            onPressed: () => setState(() => mostrar = !mostrar),
          ),
        ),
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final cpf = TextEditingController();
  final senha = TextEditingController();
  String? erro;
  bool entrando = false;

  @override
  void dispose() {
    cpf.dispose();
    senha.dispose();
    super.dispose();
  }

  Future<void> entrar() async {
    FocusScope.of(context).unfocus();
    if (!cpfValido(cpf.text)) {
      setState(() => erro =
          'CPF inválido. Usa o CPF de teste gerado na abertura da conta — não digita teu CPF real.');
      return;
    }
    if (!senhaValida(senha.text)) {
      setState(() => erro = regraSenhaTexto);
      return;
    }
    final digitos = cpf.text.replaceAll(RegExp(r'\D'), '');
    if (conta.cpfTeste.isNotEmpty &&
        (conta.cpfTeste != digitos ||
            conta.senhaHash != hashSimples(senha.text))) {
      setState(
          () => erro = 'CPF ou senha não conferem. Confere e tenta de novo.');
      return;
    }
    setState(() {
      entrando = true;
      erro = null;
    });
    // Desbloqueio do aparelho: biometria ou senha do telefone.
    if (conta.desbloqueio == 'biometria' ||
        conta.desbloqueio == 'senha_aparelho') {
      final ok = await _confirmarDesbloqueio(context);
      if (!mounted) return;
      if (!ok) {
        setState(() {
          entrando = false;
          erro = 'Desbloqueio cancelado. Tenta de novo quando quiser.';
        });
        return;
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    if (conta.usuario.isEmpty) {
      conta.cpfTeste = digitos;
      estadoApp.entrarTeste(
          usuario: 'cliente${digitos.substring(9)}',
          senhaHash: hashSimples(senha.text));
    }
    Navigator.of(context).pushReplacementNamed(Rotas.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            const SizedBox(height: 16),
            cabecalho('Que bom te ver de volta',
                subtitulo:
                    'Entra com teu CPF e tua senha. Teu dinheiro, tua órbita.'),
            const SizedBox(height: 32),
            TextField(
              controller: cpf,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [_CpfFormatter()],
              decoration: const InputDecoration(
                labelText: 'CPF',
                hintText: '000.000.000-00',
                helperText:
                    'Usa o CPF de teste gerado aqui — não digita um CPF real.',
                prefixIcon: Icon(Icons.badge_outlined, color: suave),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() {
                  cpf.text = gerarCpfTeste();
                  erro = null;
                }),
                icon: const Icon(Icons.casino_outlined, size: 19),
                label: const Text('Gerar CPF de teste'),
                style: TextButton.styleFrom(
                    foregroundColor: ciano, minimumSize: const Size(48, 48)),
              ),
            ),
            const SizedBox(height: 8),
            CampoSenha(
                controller: senha,
                label: 'Senha',
                helper: 'Usa uma senha só pra esta versão.',
                autofill: null),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const RecuperacaoAcessoPage())),
                style: TextButton.styleFrom(
                    foregroundColor: ciano, minimumSize: const Size(48, 48)),
                child: const Text('Esqueci minha senha / perdi o acesso'),
              ),
            ),
            if (conta.desbloqueio == 'biometria' ||
                conta.desbloqueio == 'senha_aparelho') ...[
              const SizedBox(height: 16),
              Row(children: [
                Icon(
                    conta.desbloqueio == 'biometria'
                        ? Icons.fingerprint
                        : Icons.phone_iphone_outlined,
                    color: ciano),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                        conta.desbloqueio == 'biometria'
                            ? 'Desbloqueio por biometria ligado.'
                            : 'Desbloqueio pela senha do telefone ligado.',
                        style: const TextStyle(color: suave))),
              ]),
            ],
            if (erro != null) ...[const SizedBox(height: 16), erroBox(erro)],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: entrando ? null : entrar,
              child: entrando
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 3, color: fundo))
                  : const Text('Entrar'),
            ),
            const SizedBox(height: 16),
            const Center(
                child: Text('Ainda não tem conta?',
                    style: TextStyle(color: suave))),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pushReplacementNamed(Rotas.cadastro),
              child: const Text('Abrir minha conta grátis'),
            ),
            const SizedBox(height: 24),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.shield_outlined, color: suave, size: 18),
              SizedBox(width: 8),
              Flexible(
                  child: Text('Nunca pedimos senha ou código fora do app.',
                      style: TextStyle(color: suave, fontSize: 13))),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Confirmação simulada de desbloqueio do aparelho.
/// Não coleta biometria nem senha do telefone: só registra a escolha.
Future<bool> _confirmarDesbloqueio(BuildContext context) async {
  final biometria = conta.desbloqueio == 'biometria';
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: superficie,
      icon: Icon(biometria ? Icons.fingerprint : Icons.lock_outline,
          color: dourado, size: 48),
      title: Text(biometria ? 'Confirma com tua digital' : 'Senha do telefone',
          style: const TextStyle(color: texto, fontWeight: FontWeight.bold)),
      content: Text(
          biometria
              ? 'Aqui o aparelho pediria tua biometria. Nenhuma digital é coletada pelo Galaxy Pay.'
              : 'Aqui o aparelho pediria a senha/PIN do telefone. Ela nunca é digitada nem guardada no Galaxy Pay.',
          style: const TextStyle(color: suave, height: 1.45)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar')),
      ],
    ),
  );
  return ok ?? false;
}

/// Configuração de desbloqueio: biometria, senha do telefone ou nenhum.
/// Salva só a preferência no aparelho (cache local), sem coletar nada.
class ConfigDesbloqueio extends StatefulWidget {
  const ConfigDesbloqueio({super.key});
  @override
  State<ConfigDesbloqueio> createState() => _ConfigDesbloqueioState();
}

class _ConfigDesbloqueioState extends State<ConfigDesbloqueio> {
  Future<void> escolher(String valor) async {
    if (valor == 'biometria' || valor == 'senha_aparelho') {
      final anterior = conta.desbloqueio;
      conta.desbloqueio = valor;
      final ok = await _confirmarDesbloqueio(context);
      if (!mounted) return;
      if (!ok) {
        conta.desbloqueio = anterior;
        setState(() {});
        return;
      }
    } else {
      conta.desbloqueio = valor;
    }
    CacheLocal.instancia.desbloqueio = conta.desbloqueio;
    await CacheLocal.instancia.salvar();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(switch (conta.desbloqueio) {
      'biometria' => 'Desbloqueio por biometria ligado.',
      'senha_aparelho' => 'Desbloqueio pela senha do telefone ligado.',
      _ => 'Desbloqueio extra desligado. Login só com CPF e senha.',
    })));
  }

  @override
  Widget build(BuildContext context) {
    Widget opcao(String valor, IconData icone, String titulo, String sub) =>
        RadioListTile<String>(
          value: valor,
          groupValue: conta.desbloqueio.isEmpty ? 'nenhum' : conta.desbloqueio,
          onChanged: (v) => escolher(v ?? 'nenhum'),
          activeColor: dourado,
          secondary: Icon(icone, color: ciano),
          title: Text(titulo,
              style:
                  const TextStyle(color: texto, fontWeight: FontWeight.w600)),
          subtitle: Text(sub, style: const TextStyle(color: suave)),
        );
    return Container(
      decoration: BoxDecoration(
          color: superficie,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CoresGalaxy.borda)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Row(children: [
            Icon(Icons.shield_outlined, color: dourado),
            SizedBox(width: 10),
            Expanded(
                child: Text('Desbloqueio do aparelho',
                    style: TextStyle(
                        color: texto,
                        fontWeight: FontWeight.bold,
                        fontSize: 17))),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
              'Além do CPF e da senha, confirma que é você no teu telefone antes da tela inicial. Nesta versão é uma simulação preparada: não trava teu teste e nenhuma biometria ou senha do aparelho é coletada, só a tua escolha fica salva aqui.',
              style: TextStyle(color: suave, height: 1.45)),
        ),
        opcao('biometria', Icons.fingerprint, 'Biometria (digital/rosto)',
            'O aparelho confirma, o Galaxy Pay não vê tua digital.'),
        opcao('senha_aparelho', Icons.phone_iphone_outlined,
            'Senha do telefone', 'PIN/padrão do aparelho, sem digitar aqui.'),
        opcao('nenhum', Icons.lock_open_outlined, 'Só CPF e senha',
            'Sem confirmação extra do aparelho.'),
        const SizedBox(height: 8),
      ]),
    );
  }
}

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});
  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  // flutter-building-forms: chave única no State, nunca no build.
  final _formKey = GlobalKey<FormState>();
  bool _tentouEnviar = false;
  int etapa = 0;
  final nome = TextEditingController();
  final usuario = TextEditingController();
  final cpf = TextEditingController();
  final senha = TextEditingController();
  final cep = TextEditingController();
  final numero = TextEditingController();
  final complemento = TextEditingController();
  final indicacao = TextEditingController();
  final email = TextEditingController();
  final celular = TextEditingController();
  final confirmarSenha = TextEditingController();
  final confEmail = TextEditingController();
  final confTelefone = TextEditingController();
  String canalConfirmacao = 'WhatsApp';
  String codigoEmail = '';
  String codigoTelefone = '';
  bool codigosEnviados = false;
  String renda = '';
  bool aceiteTermos = false;
  // Verificação de documentos SIMULADA: nenhum documento/selfie real é coletado.
  bool docFrente = false;
  bool docVerso = false;
  bool docSelfie = false;
  bool analisando = false;
  bool aprovada = false;
  int analisePasso = 0;
  String profissao = '';
  String enderecoBuscado = '';
  String? erro;
  bool buscando = false;

  // Passo 3 — ordem do cadastro: CPF, nome, contato+confirmação, CEP,
  // documento+selfie (simulado), senha, perfil/resumo e análise.
  static const titulos = [
    'CPF e nome',
    'E-mail e celular',
    'Onde você mora?',
    'Documento e selfie',
    'Crie sua senha',
    'Seu perfil',
    'Cartão e resumo',
    'Análise da conta',
  ];
  static const subtitulos = [
    'Começa pelo CPF de teste e teu nome completo. Não digita CPF real nesta versão.',
    'Confirma e-mail e celular com código. Nesta versão, o código simulado aparece na tela — nada é enviado de verdade.',
    'Digite o CEP e o endereço preenche sozinho. Só falta número e complemento.',
    'Simulação: nenhum documento ou selfie de verdade é coletado ou enviado.',
    'Cria uma senha só pra esta versão. Não compartilha com ninguém.',
    'Conta pra gente como você trabalha e quanto ganha por mês.',
    'Escolhe o estilo do cartão, confere tudo e envia pra análise.',
    'A gente confere teus dados e te avisa em poucos instantes.',
  ];
  @override
  void dispose() {
    for (final c in [
      nome,
      usuario,
      cpf,
      senha,
      cep,
      numero,
      complemento,
      indicacao,
      email,
      celular,
      confirmarSenha,
      confEmail,
      confTelefone
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static const profissoes = [
    'Mototáxi',
    'Motoboy',
    'Autônomo',
    'Comerciante',
    'Outro'
  ];

  Future<void> buscarCep() async {
    final digitos = cep.text.replaceAll(RegExp(r'\D'), '');
    if (!cepValido(cep.text)) {
      setState(() => erro = 'Digite um CEP com 8 números.');
      return;
    }
    final emCache = CacheLocal.instancia.cep.buscar(digitos);
    if (emCache != null) {
      setState(() {
        enderecoBuscado = emCache;
        erro = null;
      });
      return;
    }
    setState(() {
      buscando = true;
      erro = null;
    });
    try {
      final endereco = await ViaCepService().buscar(digitos);
      if (!mounted) return;
      if (endereco == null) {
        setState(() {
          erro = 'CEP não encontrado. Confere os números e tenta de novo.';
          enderecoBuscado = '';
        });
      } else {
        CacheLocal.instancia.cep.guardar(digitos, endereco.resumo);
        CacheLocal.instancia.salvar();
        setState(() => enderecoBuscado = endereco.resumo);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        erro =
            'Sem internet pra buscar o CEP agora. Confere a conexão e toca em buscar de novo, ou continua com endereço a confirmar.';
        enderecoBuscado = 'Endereço a confirmar';
      });
    } finally {
      if (mounted) {
        setState(() => buscando = false);
      }
    }
  }

  void enviarCodigos() {
    final r = Random();
    String gerar() => List.generate(6, (_) => r.nextInt(10)).join();
    setState(() {
      codigoEmail = gerar();
      codigoTelefone = gerar();
      codigosEnviados = true;
      erro = null;
    });
  }

  void continuar() {
    FocusScope.of(context).unfocus();
    setState(() {
      erro = null;
      _tentouEnviar = true;
    });
    if (!(_formKey.currentState?.validate() ?? true)) {
      setState(() =>
          erro = 'Confere os campos marcados em vermelho e tenta de novo.');
      return;
    }
    if (etapa == 0) {
      if (nome.text.trim().split(RegExp(r'\s+')).length < 2 ||
          nome.text.trim().length < 5) {
        setState(() => erro = 'Preenche teu nome e sobrenome.');
        return;
      }
      if (usuario.text.trim().length < 3) {
        setState(() => erro =
            'Escolhe um usuário de teste com pelo menos 3 letras, só minúsculas.');
        return;
      }
      if (!cpfValido(cpf.text)) {
        setState(() => erro =
            'CPF inválido. Toca em “Gerar CPF de teste” — não digita um CPF real.');
        return;
      }
      setState(() => etapa = 1);
    } else if (etapa == 1) {
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.text.trim())) {
        setState(() => erro = 'Confere teu e-mail, parece incompleto.');
        return;
      }
      final cel = celular.text.replaceAll(RegExp(r'\D'), '');
      if (cel.length < 10 || cel.length > 11) {
        setState(() => erro = 'Digite teu celular com DDD, só números.');
        return;
      }
      if (!codigosEnviados) {
        setState(() => erro =
            'Toca em “Enviar códigos” primeiro. Nesta versão eles aparecem na tela.');
        return;
      }
      if (confEmail.text.trim() != codigoEmail) {
        setState(() =>
            erro = 'Código do e-mail não confere. Confere e tenta de novo.');
        return;
      }
      if (confTelefone.text.trim() != codigoTelefone) {
        setState(() => erro =
            'Código do $canalConfirmacao não confere. Confere e tenta de novo.');
        return;
      }
      setState(() => etapa = 2);
    } else if (etapa == 2) {
      if (enderecoBuscado.isEmpty) {
        setState(() => erro = 'Busca o CEP primeiro pra preencher o endereço.');
        return;
      }
      if (numero.text.trim().isEmpty) {
        setState(() => erro = 'Falta só o número da residência.');
        return;
      }
      setState(() => etapa = 3);
    } else if (etapa == 3) {
      if (!(docFrente && docVerso && docSelfie)) {
        setState(() => erro = 'Falta simular os três: frente, verso e selfie.');
        return;
      }
      setState(() => etapa = 4);
    } else if (etapa == 4) {
      if (!senhaValida(senha.text)) {
        setState(() => erro = regraSenhaTexto);
        return;
      }
      if (confirmarSenha.text != senha.text) {
        setState(() => erro = 'As senhas não conferem. Digita de novo.');
        return;
      }
      setState(() => etapa = 5);
    } else if (etapa == 5) {
      if (profissao.isEmpty) {
        setState(() => erro = 'Escolhe como você trabalha pra continuar.');
        return;
      }
      if (renda.isEmpty) {
        setState(() => erro = 'Escolhe tua faixa de renda mensal.');
        return;
      }
      setState(() => etapa = 6);
    } else if (etapa == 6) {
      if (!aceiteTermos) {
        setState(
            () => erro = 'Pra enviar pra análise, aceita os termos da conta.');
        return;
      }
      iniciarAnalise();
    } else if (etapa == 7) {
      if (!aprovada) return;
      conta.nome = nome.text.trim();
      conta.usuario = usuario.text.trim();
      conta.cpfTeste = cpf.text.replaceAll(RegExp(r'\D'), '');
      conta.profissao = profissao;
      conta.senhaHash = hashSimples(senha.text);
      conta.endereco =
          '$enderecoBuscado, nº ${numero.text.trim()} ${complemento.text.trim()}'
              .trim();
      Navigator.of(context).pushReplacementNamed(Rotas.home);
    }
  }

  Future<void> iniciarAnalise() async {
    conta.nome = nome.text.trim();
    conta.usuario = usuario.text.trim();
    conta.email = email.text.trim();
    conta.celular = celular.text.trim();
    conta.renda = renda;
    conta.cpfTeste = cpf.text.replaceAll(RegExp(r'\D'), '');
    conta.profissao = profissao;
    conta.senhaHash = hashSimples(senha.text);
    conta.endereco =
        '$enderecoBuscado, nº ${numero.text.trim()} ${complemento.text.trim()}'
            .trim();
    setState(() {
      etapa = 7;
      analisando = true;
      aprovada = false;
      analisePasso = 0;
      erro = null;
    });
    for (var i = 1; i <= 4; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      setState(() => analisePasso = i);
    }
    if (!mounted) return;
    setState(() {
      analisando = false;
      aprovada = true;
    });
  }

  void voltar() {
    if (etapa == 7) return;
    if (etapa > 0) {
      setState(() {
        etapa--;
        erro = null;
      });
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(Rotas.login);
    }
  }

  void abrirAjuda() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Ajuda',
            style: TextStyle(color: tinta, fontWeight: FontWeight.bold)),
        content: const Text(
          '$avisoDesenvolvimento. '
          'Toca em “Gerar CPF de teste” e cria uma senha só pra esta versão.',
          style: TextStyle(color: suaveClaro, height: 1.45),
        ),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                abrirPrivacidade(context);
              },
              child: const Text('Privacidade')),
          TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                abrirSeguranca(context);
              },
              child: const Text('Segurança')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Entendi')),
        ],
      ),
    );
  }

  Widget regraSenha(String textoRegra, bool ok) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Icon(ok ? Icons.check_circle : Icons.circle_outlined,
              size: 18, color: ok ? azulBotao : suaveClaro),
          const SizedBox(width: 8),
          Expanded(
              child: Text(textoRegra,
                  style:
                      TextStyle(color: ok ? tinta : suaveClaro, fontSize: 14))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final s = senha.text;
    return PopScope(
      // Voltar do aparelho: desce uma etapa antes de sair do cadastro.
      canPop: etapa == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) voltar();
      },
      child: Scaffold(
        backgroundColor: lilas,
        body: SafeArea(
          // flutter-building-layouts: largura máxima legível, padding pela tela.
          child: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _tentouEnviar
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: transicaoSuave(
                    context,
                    ListView(
                      key: ValueKey(etapa),
                      padding:
                          EdgeInsets.all(constraints.maxWidth > 600 ? 24 : 16),
                      children: [
                        if (etapa == 0) ...[
                          _heroCadastro(),
                          const SizedBox(height: 16),
                          _seletorConta(),
                        ] else
                          Row(children: [
                            IconButton(
                              tooltip: 'Voltar',
                              icon: const Icon(Icons.arrow_back, color: tinta),
                              onPressed: voltar,
                            ),
                            const Orbita(tamanho: 36),
                            const SizedBox(width: 8),
                            const Expanded(
                                child: Text.rich(
                              TextSpan(children: [
                                TextSpan(
                                    text: 'Galaxy',
                                    style: TextStyle(
                                        color: tinta,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 19)),
                                TextSpan(
                                    text: ' Pay',
                                    style: TextStyle(
                                        color: Color(0xFF0E9BC4),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 19)),
                              ]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )),
                            const SizedBox(width: 8),
                            _botaoAjuda(claro: true),
                          ]),
                        const SizedBox(height: 20),
                        _progresso(),
                        const SizedBox(height: 8),
                        Text(
                          'Etapa ${etapa + 1} de 8 • ${((etapa + 1) * 100 / 8).round()}% — ${titulos[etapa]}',
                          style: const TextStyle(
                              color: tinta,
                              fontWeight: FontWeight.w800,
                              fontSize: 17),
                        ),
                        const SizedBox(height: 4),
                        Text(subtitulos[etapa],
                            style: const TextStyle(
                                color: suaveClaro, fontSize: 15, height: 1.4)),
                        const SizedBox(height: 20),
                        if (etapa == 0) ...[
                          TextFormField(
                            controller: cpf,
                            validator: (v) => cpfValido(v ?? '')
                                ? null
                                : 'CPF inválido. Gera um CPF de teste abaixo.',
                            onFieldSubmitted: (_) => continuar(),
                            style: const TextStyle(color: tinta, fontSize: 16),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [_CpfFormatter()],
                            decoration: _decClaro('CPF',
                                hint: '000.000.000-00',
                                helper:
                                    'Não digita um CPF real — usa o de teste.',
                                icon: Icons.credit_card_outlined),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => setState(() {
                                cpf.text = gerarCpfTeste();
                                erro = null;
                              }),
                              icon: const Icon(Icons.casino_outlined, size: 19),
                              label: const Text('Gerar CPF de teste'),
                              style: TextButton.styleFrom(
                                  foregroundColor: azulBotao,
                                  minimumSize: const Size(48, 48)),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: nome,
                            keyboardType: TextInputType.name,
                            autofillHints: const [AutofillHints.name],
                            validator: (v) => (v == null ||
                                    v.trim().split(RegExp(r'\s+')).length < 2)
                                ? 'Preenche teu nome e sobrenome.'
                                : null,
                            style: const TextStyle(color: tinta, fontSize: 16),
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: _decClaro('Nome completo',
                                hint: 'Como você quer ser chamado',
                                icon: Icons.badge_outlined),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: usuario,
                            autofillHints: const [AutofillHints.username],
                            validator: (v) => (v == null || v.trim().length < 3)
                                ? 'Usuário com pelo menos 3 letras minúsculas.'
                                : null,
                            style: const TextStyle(color: tinta, fontSize: 16),
                            textInputAction: TextInputAction.next,
                            inputFormatters: [_MinusculasFormatter()],
                            decoration: _decClaro('Usuário',
                                hint: 'ex.: motoboy.rj',
                                helper:
                                    'Só letras minúsculas, números, ponto e underline.',
                                icon: Icons.alternate_email),
                          ),
                        ],
                        if (etapa == 1) ...[
                          TextFormField(
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            validator: (v) =>
                                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                        .hasMatch((v ?? '').trim())
                                    ? null
                                    : 'Confere teu e-mail.',
                            style: const TextStyle(color: tinta, fontSize: 16),
                            textInputAction: TextInputAction.next,
                            onChanged: (_) =>
                                setState(() => codigosEnviados = false),
                            decoration: _decClaro('E-mail',
                                hint: 'voce@exemplo.com',
                                helper: 'É pra onde vão os avisos da conta.',
                                icon: Icons.mail_outline),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: celular,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumber
                            ],
                            validator: (v) {
                              final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                              return (d.length >= 10 && d.length <= 11)
                                  ? null
                                  : 'Celular com DDD, só números.';
                            },
                            style: const TextStyle(color: tinta, fontSize: 16),
                            textInputAction: TextInputAction.done,
                            inputFormatters: [_CelularFormatter()],
                            onChanged: (_) =>
                                setState(() => codigosEnviados = false),
                            decoration: _decClaro('Celular com DDD',
                                hint: '(21) 99999-9999',
                                helper: 'Confirmação e avisos chegam aqui.',
                                icon: Icons.phone_iphone_outlined),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFC9D2F2))),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _linhaResumo(Icons.mail_outline,
                                      email.text.isEmpty ? '—' : email.text),
                                  _linhaResumo(
                                      Icons.phone_iphone_outlined,
                                      celular.text.isEmpty
                                          ? '—'
                                          : celular.text),
                                ]),
                          ),
                          const SizedBox(height: 20),
                          const Text('Como quer receber o código do telefone?',
                              style: TextStyle(
                                  color: tinta,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16)),
                          const SizedBox(height: 12),
                          Wrap(spacing: 10, runSpacing: 10, children: [
                            for (final canal in ['WhatsApp', 'SMS'])
                              ChoiceChip(
                                label: Text(canal),
                                selected: canalConfirmacao == canal,
                                selectedColor: azulBotao,
                                backgroundColor: Colors.white,
                                side:
                                    const BorderSide(color: Color(0xFFC9D2F2)),
                                labelStyle: TextStyle(
                                    color: canalConfirmacao == canal
                                        ? Colors.white
                                        : tinta,
                                    fontWeight: FontWeight.w600),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                onSelected: (_) =>
                                    setState(() => canalConfirmacao = canal),
                              ),
                          ]),
                          const SizedBox(height: 20),
                          OutlinedButton.icon(
                            onPressed: enviarCodigos,
                            icon: const Icon(Icons.send_outlined),
                            label: Text(codigosEnviados
                                ? 'Reenviar códigos'
                                : 'Enviar códigos'),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: azulBotao,
                                side: const BorderSide(color: azulBotao),
                                minimumSize: const Size.fromHeight(52)),
                          ),
                          if (codigosEnviados) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFE8F6FF),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: azulBotao)),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                        'Simulação — nenhum e-mail, SMS ou WhatsApp real foi enviado. Teus códigos são:',
                                        style: TextStyle(
                                            color: tinta, height: 1.4)),
                                    const SizedBox(height: 10),
                                    Text('E-mail: $codigoEmail',
                                        style: const TextStyle(
                                            color: tinta,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 3)),
                                    const SizedBox(height: 6),
                                    Text('$canalConfirmacao: $codigoTelefone',
                                        style: const TextStyle(
                                            color: tinta,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 3)),
                                  ]),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: confEmail,
                              keyboardType: TextInputType.number,
                              validator: (v) => (v ?? '').trim() == codigoEmail
                                  ? null
                                  : 'Código do e-mail não confere.',
                              style:
                                  const TextStyle(color: tinta, fontSize: 18),
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: _decClaro('Código do e-mail',
                                  hint: '000000',
                                  icon: Icons.mark_email_read_outlined),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: confTelefone,
                              keyboardType: TextInputType.number,
                              validator: (v) => (v ?? '').trim() ==
                                      codigoTelefone
                                  ? null
                                  : 'Código do $canalConfirmacao não confere.',
                              style:
                                  const TextStyle(color: tinta, fontSize: 18),
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: _decClaro(
                                  'Código do $canalConfirmacao',
                                  hint: '000000',
                                  icon: Icons.sms_outlined),
                            ),
                          ],
                        ],
                        if (etapa == 2) ...[
                          TextFormField(
                            controller: cep,
                            autofillHints: const [AutofillHints.postalCode],
                            validator: (v) => cepValido(v ?? '')
                                ? null
                                : 'CEP com 8 números.',
                            style: const TextStyle(color: tinta, fontSize: 16),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(8),
                              _CepFormatter()
                            ],
                            decoration: _decClaro('CEP',
                                hint: '00000-000',
                                helper: 'O endereço preenche sozinho.',
                                icon: Icons.location_on_outlined),
                            onChanged: (v) {
                              if (enderecoBuscado.isNotEmpty && !cepValido(v))
                                setState(() => enderecoBuscado = '');
                              if (cepValido(v) && !buscando) buscarCep();
                            },
                          ),
                          const SizedBox(height: 16),
                          if (buscando)
                            const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Buscando endereço…',
                                      style: TextStyle(color: suaveClaro)),
                                  SizedBox(height: 10),
                                  SkeletonGalaxy(linhas: 2, altura: 14),
                                ])
                          else if (enderecoBuscado.isEmpty)
                            OutlinedButton.icon(
                              onPressed: buscarCep,
                              icon: const Icon(Icons.search),
                              label: const Text('Buscar endereço pelo CEP'),
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: azulBotao,
                                  side: const BorderSide(color: azulBotao),
                                  minimumSize: const Size.fromHeight(52)),
                            ),
                          if (enderecoBuscado.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: const Color(0xFFC9D2F2))),
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.home_outlined,
                                        color: azulBotao, size: 24),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          const Text('Endereço encontrado',
                                              style: TextStyle(
                                                  color: suaveClaro,
                                                  fontSize: 13)),
                                          const SizedBox(height: 4),
                                          Text(enderecoBuscado,
                                              style: const TextStyle(
                                                  color: tinta,
                                                  fontSize: 16,
                                                  height: 1.4)),
                                        ])),
                                  ]),
                            ),
                            const SizedBox(height: 16),
                            LayoutBuilder(builder: (context, c) {
                              final campoNumero = TextFormField(
                                controller: numero,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Falta o número.'
                                        : null,
                                style:
                                    const TextStyle(color: tinta, fontSize: 16),
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                decoration: _decClaro('Número *'),
                              );
                              final campoComplemento = TextFormField(
                                controller: complemento,
                                style:
                                    const TextStyle(color: tinta, fontSize: 16),
                                textInputAction: TextInputAction.done,
                                decoration: _decClaro('Complemento'),
                              );
                              // Tela estreita/fonte grande: empilha pra não estourar.
                              if (c.maxWidth < 340) {
                                return Column(children: [
                                  campoNumero,
                                  const SizedBox(height: 14),
                                  campoComplemento,
                                ]);
                              }
                              return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: campoNumero),
                                    const SizedBox(width: 14),
                                    Expanded(child: campoComplemento),
                                  ]);
                            }),
                            const SizedBox(height: 8),
                            const Text('* Só o número é obrigatório.',
                                style:
                                    TextStyle(color: suaveClaro, fontSize: 13)),
                          ],
                        ],
                        if (etapa == 3) ...[
                          for (final item in [
                            (
                              'Frente do documento',
                              Icons.badge_outlined,
                              docFrente
                            ),
                            (
                              'Verso do documento',
                              Icons.badge_outlined,
                              docVerso
                            ),
                            (
                              'Selfie pra confirmar que é você',
                              Icons.face_outlined,
                              docSelfie
                            ),
                          ]) ...[
                            OutlinedButton.icon(
                              onPressed: () => setState(() {
                                if (item.$1.startsWith('Frente'))
                                  docFrente = true;
                                if (item.$1.startsWith('Verso'))
                                  docVerso = true;
                                if (item.$1.startsWith('Selfie'))
                                  docSelfie = true;
                                erro = null;
                              }),
                              icon:
                                  Icon(item.$3 ? Icons.check_circle : item.$2),
                              label: Text(item.$3
                                  ? '${item.$1} — simulado ✓'
                                  : 'Simular: ${item.$1}'),
                            ),
                            const SizedBox(height: 12),
                          ],
                          const Text(
                            'Simulação: tocar só marca como feito aqui na tela. Nenhuma foto, documento ou selfie real é pedida, coletada ou enviada.',
                            style: TextStyle(color: suaveClaro, height: 1.4),
                          ),
                        ],
                        if (etapa == 4) ...[
                          CampoSenha(
                            controller: senha,
                            validator: (v) =>
                                senhaValida(v ?? '') ? null : regraSenhaTexto,
                            label: 'Crie tua senha',
                            claro: true,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 16),
                          regraSenha('Pelo menos 8 caracteres', s.length >= 8),
                          regraSenha('Primeira letra maiúscula',
                              RegExp(r'^[A-ZÀ-ÖØ-Þ]').hasMatch(s)),
                          regraSenha(
                              'Resto das letras minúsculo',
                              s.length > 1 &&
                                  !RegExp(r'[A-ZÀ-ÖØ-Þ]')
                                      .hasMatch(s.substring(1)) &&
                                  RegExp(r'[a-zà-öø-ÿ]')
                                      .hasMatch(s.substring(1))),
                          regraSenha('Um número', RegExp(r'[0-9]').hasMatch(s)),
                          regraSenha('Um símbolo, tipo ! ou @',
                              RegExp(r'[^A-Za-zÀ-ÖØ-öø-ÿ0-9]').hasMatch(s)),
                          const Padding(
                            padding: EdgeInsets.only(top: 4, bottom: 4),
                            child: Text('Exemplo: Galaxy123!',
                                style:
                                    TextStyle(color: suaveClaro, fontSize: 13)),
                          ),
                          const SizedBox(height: 14),
                          CampoSenha(
                            controller: confirmarSenha,
                            validator: (v) => v == senha.text
                                ? null
                                : 'As senhas não conferem.',
                            label: 'Confirma tua senha',
                            claro: true,
                          ),
                        ],
                        if (etapa == 5) ...[
                          const Text('Como você trabalha?',
                              style: TextStyle(
                                  color: tinta,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16)),
                          const SizedBox(height: 12),
                          Wrap(spacing: 10, runSpacing: 10, children: [
                            for (final p in profissoes)
                              ChoiceChip(
                                label: Text(p),
                                selected: profissao == p,
                                selectedColor: azulBotao,
                                backgroundColor: Colors.white,
                                side:
                                    const BorderSide(color: Color(0xFFC9D2F2)),
                                labelStyle: TextStyle(
                                    color:
                                        profissao == p ? Colors.white : tinta,
                                    fontWeight: FontWeight.w600),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                onSelected: (_) =>
                                    setState(() => profissao = p),
                              ),
                          ]),
                          const SizedBox(height: 20),
                          const Text('Quanto você ganha por mês?',
                              style: TextStyle(
                                  color: tinta,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16)),
                          const SizedBox(height: 12),
                          Wrap(spacing: 10, runSpacing: 10, children: [
                            for (final r in [
                              'Até R\$ 1.621',
                              'R\$ 1.621 a R\$ 3 mil',
                              'R\$ 3 mil a R\$ 5 mil',
                              'Acima de R\$ 5 mil'
                            ])
                              ChoiceChip(
                                label: Text(r),
                                selected: renda == r,
                                selectedColor: azulBotao,
                                backgroundColor: Colors.white,
                                side:
                                    const BorderSide(color: Color(0xFFC9D2F2)),
                                labelStyle: TextStyle(
                                    color: renda == r ? Colors.white : tinta,
                                    fontWeight: FontWeight.w600),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                onSelected: (_) => setState(() => renda = r),
                              ),
                          ]),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: indicacao,
                            style: const TextStyle(color: tinta, fontSize: 16),
                            textInputAction: TextInputAction.done,
                            inputFormatters: [_MinusculasFormatter()],
                            decoration: _decClaro(
                                'Código de indicação (opcional)',
                                hint: 'ex.: amigo.teste',
                                icon: Icons.group_outlined),
                          ),
                        ],
                        if (etapa == 6) ...[
                          for (final estilo in [
                            'Nebulosa',
                            'Eclipse',
                            'Órbita'
                          ]) ...[
                            _CartaoVisual(
                                estilo: estilo,
                                nome: nome.text,
                                selecionado: conta.estiloCartao == estilo,
                                compacto: true,
                                onTap: () => setState(() {
                                      conta.estiloCartao = estilo;
                                      CacheLocal.instancia.estiloCartao =
                                          estilo;
                                      CacheLocal.instancia.salvar();
                                    })),
                            const SizedBox(height: 14),
                          ],
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFC9D2F2))),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Confere antes de entrar',
                                      style: TextStyle(
                                          color: tinta,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                  const SizedBox(height: 12),
                                  _linhaResumo(Icons.person_outline,
                                      nome.text.isEmpty ? '—' : nome.text),
                                  _linhaResumo(
                                      Icons.alternate_email,
                                      usuario.text.isEmpty
                                          ? '—'
                                          : usuario.text),
                                  _linhaResumo(Icons.credit_card_outlined,
                                      'CPF de teste •••.•••.•••-${cpf.text.replaceAll(RegExp(r'\D'), '').length == 11 ? cpf.text.replaceAll(RegExp(r'\D'), '').substring(9) : '--'}'),
                                  _linhaResumo(Icons.work_outline,
                                      profissao.isEmpty ? '—' : profissao),
                                  _linhaResumo(
                                      Icons.home_outlined,
                                      '$enderecoBuscado, nº ${numero.text} ${complemento.text}'
                                          .trim()),
                                  _linhaResumo(Icons.mail_outline,
                                      email.text.isEmpty ? '—' : email.text),
                                  _linhaResumo(
                                      Icons.phone_iphone_outlined,
                                      celular.text.isEmpty
                                          ? '—'
                                          : celular.text),
                                  _linhaResumo(Icons.payments_outlined,
                                      renda.isEmpty ? '—' : renda),
                                  _linhaResumo(Icons.verified_user_outlined,
                                      'Documentos verificados (simulação)'),
                                  _linhaResumo(Icons.credit_card_outlined,
                                      'Cartão ${conta.estiloCartao} pré-pago, sem anuidade'),
                                ]),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFC9D2F2))),
                            child: CheckboxListTile(
                              value: aceiteTermos,
                              onChanged: (v) =>
                                  setState(() => aceiteTermos = v ?? false),
                              activeColor: azulBotao,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: const Text(
                                  'Li e aceito os termos da conta e a política de privacidade.',
                                  style: TextStyle(color: tinta, height: 1.4)),
                              subtitle: const Text(
                                  'Nesta versão, nenhum dado sai do celular.',
                                  style: TextStyle(color: suaveClaro)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, children: [
                            TextButton.icon(
                              onPressed: () => abrirPrivacidade(context),
                              icon: const Icon(Icons.privacy_tip_outlined,
                                  size: 19),
                              label:
                                  const Text('Ler a política de privacidade'),
                              style: TextButton.styleFrom(
                                  foregroundColor: azulBotao,
                                  minimumSize: const Size(48, 48)),
                            ),
                            TextButton.icon(
                              onPressed: () => abrirSeguranca(context),
                              icon: const Icon(Icons.shield_outlined, size: 19),
                              label: const Text('Ler os termos de segurança'),
                              style: TextButton.styleFrom(
                                  foregroundColor: azulBotao,
                                  minimumSize: const Size(48, 48)),
                            ),
                          ]),
                        ],
                        if (etapa == 7) ...[
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: const Color(0xFFC9D2F2))),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                      child: aprovada
                                          ? const Icon(Icons.check_circle,
                                              color: Color(0xFF0E9BC4),
                                              size: 64)
                                          : const SizedBox(
                                              width: 56,
                                              height: 56,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 4,
                                                  color: azulBotao))),
                                  const SizedBox(height: 16),
                                  Center(
                                      child: Text(
                                          aprovada
                                              ? 'Conta aprovada, ${nome.text.split(' ').first}! 🚀'
                                              : 'Analisando teus dados…',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: tinta,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w800))),
                                  const SizedBox(height: 8),
                                  Center(
                                      child: Text(
                                          aprovada
                                              ? 'Tua conta Galaxy Pay tá pronta. Cartão ${conta.estiloCartao} a caminho, sem anuidade.'
                                              : 'Isso leva poucos segundos. Não fecha o app.',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: suaveClaro,
                                              height: 1.45))),
                                  const SizedBox(height: 20),
                                  for (final (i, rotulo) in [
                                    (1, 'Dados pessoais conferidos'),
                                    (2, 'Endereço confirmado pelo CEP'),
                                    (3, 'Perfil e renda registrados'),
                                    (
                                      4,
                                      'Cartão ${conta.estiloCartao} reservado'
                                    ),
                                  ])
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: Row(children: [
                                        Icon(
                                            analisePasso >= i
                                                ? Icons.check_circle
                                                : Icons.schedule,
                                            color: analisePasso >= i
                                                ? const Color(0xFF0E9BC4)
                                                : suaveClaro,
                                            size: 22),
                                        const SizedBox(width: 10),
                                        Expanded(
                                            child: Text(rotulo,
                                                style: TextStyle(
                                                    color: analisePasso >= i
                                                        ? tinta
                                                        : suaveClaro,
                                                    fontWeight:
                                                        FontWeight.w600))),
                                      ]),
                                    ),
                                ]),
                          ),
                        ],
                        if (erro != null) ...[
                          const SizedBox(height: 16),
                          _erroClaro(erro!)
                        ],
                        const SizedBox(height: 24),
                        _botaoGradiente(
                            etapa == 6
                                ? 'Enviar pra análise'
                                : etapa == 7
                                    ? (aprovada
                                        ? 'Entrar na minha conta'
                                        : 'Analisando…')
                                    : 'Continuar',
                            (buscando || (etapa == 7 && !aprovada))
                                ? null
                                : continuar),
                        if (etapa > 0 && etapa < 7) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: voltar,
                            style: TextButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                foregroundColor: suaveClaro),
                            child: const Text('Voltar uma etapa'),
                          ),
                        ],
                        const SizedBox(height: 8),
                        const Center(
                            child: Text(
                          'Galaxy Pay em desenvolvimento.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: suaveClaro, fontSize: 13, height: 1.4),
                        )),
                      ],
                    ),
                    ValueKey(etapa),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _botaoAjuda({bool claro = false}) => OutlinedButton.icon(
        onPressed: abrirAjuda,
        icon: Icon(Icons.help_outline,
            size: 18, color: claro ? azulBotao : Colors.white),
        label: Text('Ajuda',
            style: TextStyle(
                color: claro ? azulBotao : Colors.white,
                fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: claro ? azulBotao : Colors.white54),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      );

  Widget _heroCadastro() {
    const estrelas = <Alignment>[
      Alignment(-0.85, -0.8),
      Alignment(-0.4, -0.92),
      Alignment(0.15, -0.85),
      Alignment(0.65, -0.7),
      Alignment(0.9, -0.35),
      Alignment(-0.92, -0.15),
      Alignment(0.45, 0.1),
      Alignment(-0.6, 0.55),
      Alignment(0.85, 0.65),
      Alignment(0.1, 0.9),
      Alignment(-0.2, 0.35),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF05060F), Color(0xFF1B1060), Color(0xFF173A9E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(children: [
          for (var i = 0; i < estrelas.length; i++)
            Align(
              alignment: estrelas[i],
              child: Container(
                width: i.isEven ? 3 : 2,
                height: i.isEven ? 3 : 2,
                margin: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                    color: Colors.white70, shape: BoxShape.circle),
              ),
            ),
          Positioned(
            right: -56,
            top: 64,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color(0xFFFFC24B).withOpacity(0.55), width: 2),
              ),
            ),
          ),
          Positioned(
            right: -30,
            top: 90,
            child: Container(
              width: 138,
              height: 138,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color(0xFF38E1FF).withOpacity(0.5), width: 2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Orbita(tamanho: 46),
                const SizedBox(width: 10),
                const Expanded(
                    child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: 'Galaxy',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 22)),
                    TextSpan(
                        text: ' Pay',
                        style: TextStyle(
                            color: Color(0xFF38E1FF),
                            fontWeight: FontWeight.w800,
                            fontSize: 22)),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )),
                const SizedBox(width: 8),
                _botaoAjuda(),
              ]),
              const SizedBox(height: 28),
              const Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: 'Teu dinheiro,\n',
                      style: TextStyle(color: Colors.white)),
                  TextSpan(
                      text: 'tua órbita. 🚀',
                      style: TextStyle(color: Color(0xFFFFC24B))),
                ]),
                style: TextStyle(
                    fontSize: 36,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5),
              ),
              const SizedBox(height: 14),
              const Text(
                'Conta gratuita pra trabalhador e autônomo: cobra no QR com gorjeta, recebe Pix e usa cartão pré-pago sem anuidade.',
                style: TextStyle(
                    color: Color(0xFFD7DEFF), fontSize: 16, height: 1.45),
              ),
              const SizedBox(height: 20),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _chipHero(Icons.bolt, 'Pix sem taxa'),
                _chipHero(Icons.qr_code_2, 'QR com gorjeta'),
                _chipHero(Icons.credit_card_outlined, 'Cartão sem anuidade'),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _chipHero(IconData icone, String rotulo) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icone, size: 16, color: const Color(0xFFFFC24B)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      );

  Widget _seletorConta() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFC9D2F2)),
        ),
        child: Row(children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF2F5CFF), Color(0xFF0E9BC4)]),
                borderRadius: BorderRadius.circular(999),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Center(
                    child: Semantics(
                  selected: true,
                  label: 'Criar conta grátis, selecionado',
                  child: Text(
                    'Criar conta grátis',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15),
                  ),
                )),
              ),
            ),
          ),
          Expanded(
            child: TextButton(
              onPressed: voltar,
              style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: tinta),
              child: const Text(
                'Já tenho conta',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
        ]),
      );

  Widget _progresso() => Semantics(
        label: 'Progresso da abertura de conta, etapa ${etapa + 1} de 8',
        child: Row(children: [
          for (var i = 0; i < 8; i++) ...[
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: i <= etapa
                      ? const LinearGradient(
                          colors: [Color(0xFFF5C451), Color(0xFF22D3EE)])
                      : null,
                  color: i <= etapa ? null : const Color(0xFFC9D2F2),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            if (i < 7) const SizedBox(width: 6),
          ],
        ]),
      );

  Widget _botaoGradiente(String rotulo, VoidCallback? onPressed) => Opacity(
        opacity: onPressed == null ? 0.55 : 1,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF2F5CFF), Color(0xFF0E9BC4)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Center(
                    child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    rotulo,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800),
                  ),
                )),
              ),
            ),
          ),
        ),
      );

  Widget _erroClaro(String mensagem) => Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFDECEA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFB3261E)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.error_outline, color: Color(0xFFB3261E), size: 22),
            const SizedBox(width: 10),
            Expanded(
                child: Text(mensagem,
                    style: const TextStyle(
                        color: Color(0xFF7A1A14), height: 1.4))),
          ]),
        ),
      );

  Widget _linhaResumo(IconData icone, String valor) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icone, color: azulBotao, size: 20),
          const SizedBox(width: 12),
          Expanded(
              child: Text(valor,
                  style: const TextStyle(color: tinta, height: 1.4))),
        ]),
      );
}

class _CpfFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final d = newValue.text.replaceAll(RegExp(r'\D'), '');
    final digitos = d.length > 11 ? d.substring(0, 11) : d;
    final textoCpf = formatarCpf(digitos);
    return TextEditingValue(
        text: textoCpf,
        selection: TextSelection.collapsed(offset: textoCpf.length));
  }
}

class _MinusculasFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final limpo =
        newValue.text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '');
    return TextEditingValue(
        text: limpo, selection: TextSelection.collapsed(offset: limpo.length));
  }
}

class _CelularFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 11) d = d.substring(0, 11);
    final b = StringBuffer();
    if (d.isNotEmpty)
      b.write('(${d.substring(0, d.length < 2 ? d.length : 2)}');
    if (d.length >= 2) b.write(') ');
    if (d.length > 2) {
      final resto = d.substring(2);
      final corte = resto.length > 5 ? 5 : resto.length;
      b.write(resto.substring(0, corte));
      if (resto.length > 5) b.write('-${resto.substring(5)}');
    }
    final t = b.toString();
    return TextEditingValue(
        text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

class _CepFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final d = newValue.text.replaceAll(RegExp(r'\D'), '');
    final textoCep =
        d.length > 5 ? '${d.substring(0, 5)}-${d.substring(5)}' : d;
    return TextEditingValue(
        text: textoCep,
        selection: TextSelection.collapsed(offset: textoCep.length));
  }
}

/// Linhas de contato do chip do cartão (pintura barata, estática).
class _ChipCartaoGalaxy extends CustomPainter {
  const _ChipCartaoGalaxy();

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..color = const Color(0x66000000)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
        Offset(0, size.height / 2), Offset(size.width, size.height / 2), tinta);
    canvas.drawLine(
        Offset(size.width / 2, 0), Offset(size.width / 2, size.height), tinta);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * 0.3, size.height * 0.28,
                size.width * 0.4, size.height * 0.44),
            const Radius.circular(3)),
        tinta);
  }

  @override
  bool shouldRepaint(_ChipCartaoGalaxy old) => false;
}

class _CartaoVisual extends StatelessWidget {
  const _CartaoVisual(
      {required this.estilo,
      required this.nome,
      this.selecionado = false,
      this.compacto = false,
      this.onTap,
      this.bloqueado = false});
  final String estilo;
  final String nome;
  final bool selecionado;
  final bool compacto;
  final VoidCallback? onTap;
  final bool bloqueado;

  List<Color> get cores => switch (estilo) {
        'Nebulosa' => const [
            Color(0xFF1B1040),
            Color(0xFF3B1D6E),
            Color(0xFF0E4D64)
          ],
        'Eclipse' => const [
            Color(0xFF050505),
            Color(0xFF1A1A22),
            Color(0xFF3A2A05)
          ],
        _ => const [Color(0xFF0B1E4B), Color(0xFF123B6D), Color(0xFF3A2A05)],
      };

  @override
  Widget build(BuildContext context) {
    final cartaoWidget = Container(
      constraints: BoxConstraints(minHeight: compacto ? 120 : 196),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
            colors: cores,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        border: Border.all(
            color: selecionado ? dourado : CoresGalaxy.borda,
            width: selecionado ? 2.5 : 1),
        boxShadow: const [
          BoxShadow(
              color: Color(0x73000000), blurRadius: 16, offset: Offset(0, 8)),
          BoxShadow(
              color: Color(0x2A22D3EE), blurRadius: 34, offset: Offset(0, 18)),
        ],
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              const Text('GALAXY PAY',
                  style: TextStyle(
                      color: ciano,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
              const Spacer(),
              if (selecionado)
                const Icon(Icons.check_circle, color: dourado, size: 24),
              if (bloqueado) const Icon(Icons.lock, color: erroCor, size: 24),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              // Chip dourado com contatos, igual cartão físico.
              Container(
                width: 42,
                height: 31,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFE29A),
                      Color(0xFFF5C451),
                      Color(0xFFB8860B)
                    ],
                  ),
                  border: Border.all(color: const Color(0x66000000)),
                ),
                child: const CustomPaint(painter: _ChipCartaoGalaxy()),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.contactless_outlined,
                  color: Color(0xCCEEF7FF), size: 26),
              const Spacer(),
              // Anéis de órbita discretos no canto do cartão.
              Transform.rotate(
                angle: -0.32,
                child: Container(
                  width: 86,
                  height: 34,
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.all(Radius.elliptical(43, 17)),
                    border:
                        Border.all(color: const Color(0x5522D3EE), width: 1.4),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(estilo,
                        style: TextStyle(
                            fontSize: compacto ? 22 : 28,
                            color: dourado,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                        estilo == 'Órbita'
                            ? '•••• 6180 • TON 618'
                            : '•••• 0000',
                        style:
                            const TextStyle(color: texto, fontFamily: 'Sora')),
                    if (nome.isNotEmpty)
                      Text(nome.toUpperCase(),
                          style: const TextStyle(color: suave, fontSize: 13)),
                  ])),
              const Orbita(tamanho: 56),
            ]),
          ]),
    );
    if (onTap == null)
      return Semantics(
          label: 'Cartão $estilo${bloqueado ? ', bloqueado' : ''}',
          child: cartaoWidget);
    return Semantics(
      button: true,
      selected: selecionado,
      label: 'Escolher cartão $estilo',
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: cartaoWidget),
    );
  }
}

class ShellPage extends StatefulWidget {
  const ShellPage({super.key, this.abaInicial = 0});
  final int abaInicial;
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int get aba => estadoApp.abaAtual;

  @override
  void initState() {
    super.initState();
    estadoApp.trocarAba(widget.abaInicial);
    estadoApp.addListener(_aoMudarEstado);
  }

  @override
  void dispose() {
    estadoApp.removeListener(_aoMudarEstado);
    super.dispose();
  }

  void _aoMudarEstado() {
    if (mounted) setState(() {});
  }

  void _trocarAba(int i) => estadoApp.trocarAba(i);
  @override
  Widget build(BuildContext context) {
    final paginas = [
      InicioTab(irPara: _trocarAba),
      const ExtratoTab(),
      CartaoTab(
          key: ValueKey(conta.estiloCartao + conta.cartaoBloqueado.toString()),
          irPara: _trocarAba),
      const AjudaTab(),
    ];
    return Scaffold(
      body: SafeArea(
        child: Stack(children: [
          for (var i = 0; i < paginas.length; i++)
            AnimatedOpacity(
              opacity: i == aba ? 1 : 0,
              duration: MediaQuery.of(context).disableAnimations
                  ? Duration.zero
                  : duracaoTransicao,
              child: AnimatedScale(
                scale: i == aba ? 1 : 0.992,
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero
                    : duracaoTransicao,
                curve: Curves.easeOutCubic,
                child: IgnorePointer(
                  ignoring: i != aba,
                  child:
                      ExcludeSemantics(excluding: i != aba, child: paginas[i]),
                ),
              ),
            ),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: aba,
        onDestinationSelected: _trocarAba,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: dourado),
              label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: dourado),
              label: 'Extrato'),
          NavigationDestination(
              icon: Icon(Icons.credit_card_outlined),
              selectedIcon: Icon(Icons.credit_card, color: dourado),
              label: 'Cartão'),
          NavigationDestination(
              icon: Icon(Icons.help_outline),
              selectedIcon: Icon(Icons.help, color: dourado),
              label: 'Ajuda'),
        ],
      ),
    );
  }
}

class InicioTab extends StatefulWidget {
  const InicioTab({super.key, required this.irPara});
  final ValueChanged<int> irPara;
  @override
  State<InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<InicioTab> {
  // Estado reativo da home (HomeViewModel): saldo visível/oculto,
  // conta e movimentações; a tela só observa e redesenha.
  final _vm = HomeViewModel(conta);
  // Rolagem da home alimenta o parallax do fundo espacial.
  final _rolagemHome = ScrollController();

  @override
  void dispose() {
    _rolagemHome.dispose();
    _vm.dispose();
    super.dispose();
  }

  // Onboarding: checklist curto, dispensável, sem tour bloqueando.
  bool viuCartao = false;
  bool viuAjuda = false;
  bool entendeuSimulado = false;
  bool checklistDispensado = false;
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => _home(context),
    );
  }

  Widget _home(BuildContext context) {
    final account = _vm.account;
    return Stack(children: [
      Positioned.fill(child: FundoEspacialGalaxy(rolagem: _rolagemHome)),
      ListView(
        controller: _rolagemHome,
        physics: const BouncingScrollPhysics(),
        cacheExtent: 320,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
        children: [
          // Cabeçalho espacial reutilizável: avatar, olho, ajuda,
          // convidar e saudação.
          Entrada3DGalaxy(
            ordem: 0,
            child: TopHeaderGalaxy(
              nome: account.nome,
              saldoVisivel: _vm.isBalanceVisible,
              aoAlternarSaldo: _vm.toggleBalanceVisibility,
              aoAjuda: () => widget.irPara(3),
              aoConvidar: () => _acaoSimulada(context, 'Indicar'),
              aoAvisos: () => abrirNotificacoes(context),
              aoPerfil: _opcoes,
            ),
          ),
          const SizedBox(height: 24),
          // Conta e saldo (bolinhas quando oculto), reativo.
          Entrada3DGalaxy(
            ordem: 1,
            intensidade: 0.7,
            child: AccountSectionGalaxy(
              saldo: account.saldo,
              saldoVisivel: _vm.isBalanceVisible,
              aoAbrirExtrato: () => widget.irPara(1),
            ),
          ),
          const SizedBox(height: 20),
          // Carrossel horizontal: Área Pix, Pagar, Transferir,
          // Depositar, Recarga de celular e o resto.
          Entrada3DGalaxy(
            ordem: 2,
            intensidade: 0.7,
            child: ActionCarouselGalaxy(
              atalhos: _vm.shortcuts,
              aoTocar: (a) => switch (a.id) {
                'pix' => _acaoSimulada(context, 'Pix'),
                'pagar' => _acaoSimulada(context, 'Pagar boleto'),
                'transferir' => _acaoSimulada(context, 'Transferir'),
                'depositar' => _acaoSimulada(context, 'Depositar'),
                'recarga' => _acaoSimulada(context, 'Recarga telefone'),
                'boleto' => _acaoSimulada(context, 'Pagar boleto'),
                'cofrinho' => _cofrinho(),
                'cobrar_qr' => _acaoSimulada(context, 'Cobrar QR'),
                'indicar' => _acaoSimulada(context, 'Indicar'),
                'seguranca' => _opcoes(),
                _ => widget.irPara(3),
              },
            ),
          ),
          const SizedBox(height: 16),
          Entrada3DGalaxy(
            ordem: 3,
            intensidade: 0.7,
            child: MyCardsBannerGalaxy(aoTocar: () => widget.irPara(2)),
          ),
          const SizedBox(height: 24),
          Entrada3DGalaxy(ordem: 4, child: _cardsHorizontais()),
          const SizedBox(height: 24),
          Entrada3DGalaxy(ordem: 5, child: _secaoCartoes()),
          const SizedBox(height: 24),
          // Seções SDUI da home (JSON local simulado; no produto
          // real o servidor manda e a home muda sem APK novo).
          SecoesSduiHome(aoTocarAcao: {
            'abrir_pix': () => _acaoSimulada(context, 'Pix'),
            'abrir_cobrar_qr': () => _acaoSimulada(context, 'Cobrar QR'),
            'abrir_cofrinho': _cofrinho,
            'abrir_cartao': () => widget.irPara(2),
            'abrir_ajuda': () => widget.irPara(3),
            'abrir_seguranca': _opcoes,
            'abrir_home': () => widget.irPara(0),
            'abrir_boleto': () => _acaoSimulada(context, 'Pagar boleto'),
            'abrir_recarga': () => _acaoSimulada(context, 'Recarga telefone'),
            'abrir_extrato': () => widget.irPara(1),
            'abrir_perfil': _opcoes,
            'abrir_notificacoes': () => abrirNotificacoes(context),
          }),
          if (!checklistDispensado) ...[
            const SizedBox(height: 24),
            _checklistPrimeirosPassos(),
          ],
          const SizedBox(height: 24),
          _tudoNumLugar(),
          const SizedBox(height: 24),
          const ConfigDesbloqueio(),
          const SizedBox(height: 24),
          const Text('Pra você',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: superficie,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: CoresGalaxy.borda)),
            child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.favorite_outline, color: dourado, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                        child: Text('Saúde financeira',
                            style: TextStyle(
                                color: texto,
                                fontWeight: FontWeight.bold,
                                fontSize: 16))),
                  ]),
                  SizedBox(height: 8),
                  Text(
                      'Aqui você acompanha pra onde o dinheiro vai, sem letra miúda.',
                      style: TextStyle(color: suave, height: 1.45)),
                  SizedBox(height: 16),
                  Row(children: [
                    Icon(Icons.shield_outlined, color: ciano, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                        child: Text(
                            'Segurança primeiro: nunca pedimos senha ou código no chat.',
                            style: TextStyle(color: suave, height: 1.45))),
                  ]),
                ]),
          ),
          const SizedBox(height: 24),
          Row(children: [
            const Expanded(
                child: Text('Últimos movimentos',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: texto))),
            TextButton(
                onPressed: () => widget.irPara(1),
                child: const Text('Ver extrato')),
          ]),
          const SizedBox(height: 4),
          for (final mov in _vm.transactions.take(3).map((t) => t.movimento))
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: superficie,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CoresGalaxy.borda)),
              child: Row(children: [
                Icon(mov.valor >= 0 ? Icons.arrow_downward : Icons.arrow_upward,
                    color: mov.valor >= 0 ? ciano : dourado),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(mov.titulo,
                          style: const TextStyle(
                              color: texto, fontWeight: FontWeight.w600)),
                      Text(mov.detalhe,
                          style: const TextStyle(color: suave, fontSize: 13)),
                    ])),
                Text('${mov.valor >= 0 ? '+' : '-'} ${reais(mov.valor.abs())}',
                    style: const TextStyle(
                        color: texto, fontWeight: FontWeight.w600)),
              ]),
            ),
        ],
      ),
      // Entrada fixa "Sobre" no canto inferior direito, leve e sem
      // atrapalhar a navegação (Moto E13).
      Positioned(
        right: 16,
        bottom: 16,
        child: BarraLateralGalaxy(aoIrCartao: () => widget.irPara(2)),
      ),
    ]);
  }

  // Cards horizontais Galaxy: indicação, coins e Órbita Segura.
  Widget _cardsHorizontais() {
    Widget card(String tag, String titulo, String textoCard, String botao,
            VoidCallback onTap) =>
        Container(
          width: 280,
          margin: const EdgeInsets.only(right: 14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF101D45), superficie],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CoresGalaxy.borda),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 12,
                    offset: Offset(0, 6)),
                BoxShadow(
                    color: Color(0x1A22D3EE),
                    blurRadius: 26,
                    offset: Offset(0, 14)),
              ]),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tag.toUpperCase(),
                style: const TextStyle(
                    color: dourado,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Text(titulo,
                style: const TextStyle(
                    color: texto,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    height: 1.35)),
            const SizedBox(height: 6),
            Text(textoCard, style: const TextStyle(color: suave, height: 1.45)),
            const SizedBox(height: 14),
            PressGalaxy(
                child: FilledButton(onPressed: onTap, child: Text(botao))),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Ofertas pra você',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          card(
              'Indique e ganhe',
              'R\$ 10 pra você e R\$ 10 pro teu indicado',
              'Vale quando ele depositar R\$ 10, com regras publicadas no lançamento.',
              'Indicar agora',
              () => _acaoSimulada(context, 'Indicar')),
          card(
              'Galaxy Coin',
              '1 coin a cada R\$ 1 gasto',
              '100 coins valem R\$ 1 e não expiram.',
              'Ver coins',
              () => _acaoSimulada(context, 'Indicar')),
          card(
              'Órbita Segura',
              'Limite menor fora de casa',
              'Fora do Wi-Fi de confiança, o teto cai sozinho. Tu manda no limite.',
              'Configurar',
              _opcoes),
        ]),
      ),
    ]);
  }

  Widget _secaoCartoes() {
    Widget linha(IconData icone, String titulo, String detalhe,
            {String? acao, VoidCallback? onAcao}) =>
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: superficie,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CoresGalaxy.borda)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icone, color: dourado, size: 28),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(titulo,
                      style: const TextStyle(
                          color: texto,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(detalhe,
                      style: const TextStyle(color: suave, height: 1.4)),
                  if (acao != null) ...[
                    const SizedBox(height: 10),
                    FilledButton(onPressed: onAcao, child: Text(acao)),
                  ],
                ])),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(
            child: Text('Meus cartões',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: texto))),
        TextButton(
            onPressed: () => widget.irPara(2), child: const Text('Ver tudo')),
      ]),
      const SizedBox(height: 8),
      CartaoInclinavelGalaxy(
          child: _CartaoVisual(
              estilo: conta.estiloCartao,
              nome: conta.nome,
              bloqueado: conta.cartaoBloqueado)),
      const SizedBox(height: 12),
      linha(
        Icons.credit_card_outlined,
        'Cartão físico ${conta.estiloCartao}',
        conta.fisicoPedido
            ? '${conta.numeroFisico} • ${conta.fisicoStatus} • limite diário ${reais(conta.limiteDiario)}${conta.cartaoBloqueado ? ' • bloqueado' : ''}'
            : 'Pré-pago, sem anuidade e sem fatura. Pede o teu e acompanha a entrega aqui.',
        acao: conta.fisicoPedido ? null : 'Pedir cartão físico',
        onAcao: () => setState(() => conta.pedirFisico()),
      ),
      const SizedBox(height: 12),
      linha(
        Icons.phone_iphone_outlined,
        'Cartão virtual',
        !conta.virtualCriado
            ? 'Pra compras online, sem esperar o físico chegar.'
            : '${conta.numeroVirtual} • ${conta.virtualBloqueado ? 'bloqueado' : conta.virtualAtivo ? 'ativo pra compras online' : 'criado, falta ativar'}',
        acao: !conta.virtualCriado
            ? 'Criar cartão virtual'
            : (!conta.virtualAtivo && !conta.virtualBloqueado
                ? 'Ativar cartão virtual'
                : null),
        onAcao: () => setState(() {
          if (!conta.virtualCriado) {
            conta.criarVirtual();
          } else {
            conta.virtualAtivo = true;
          }
        }),
      ),
      const SizedBox(height: 12),
      // Cartão pré-pago reutilizável: sem fatura, saldo e limite.
      PrepaidCardSectionGalaxy(
        saldo: conta.saldoSimulado,
        limiteDiario: conta.limiteDiario,
        bloqueado: conta.cartaoBloqueado,
        aoBloquear: (v) => setState(() => conta.cartaoBloqueado = v),
        saldoVisivel: _vm.isBalanceVisible,
      ),
    ]);
  }

  Widget _checklistPrimeirosPassos() {
    final feitos =
        [viuCartao, viuAjuda, entendeuSimulado].where((e) => e).length;
    Widget item(bool feito, String rotulo, VoidCallback onTap) => Semantics(
          button: true,
          checked: feito,
          label: rotulo,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(children: [
                Icon(feito ? Icons.check_circle : Icons.circle_outlined,
                    color: feito ? dourado : suave, size: 24),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(rotulo,
                        style: TextStyle(
                            color: feito ? suave : texto,
                            decoration:
                                feito ? TextDecoration.lineThrough : null))),
              ]),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: superficie,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CoresGalaxy.borda)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(
              child: Text('Primeiros passos',
                  style: TextStyle(
                      color: texto,
                      fontWeight: FontWeight.bold,
                      fontSize: 17))),
          Text('$feitos de 3', style: const TextStyle(color: ciano)),
          IconButton(
            tooltip: 'Dispensar primeiros passos',
            icon: const Icon(Icons.close, color: suave),
            onPressed: () => setState(() => checklistDispensado = true),
          ),
        ]),
        const Text(
            'Um passo por vez, no teu ritmo. Sem pressa e sem pegadinha.',
            style: TextStyle(color: suave, height: 1.4)),
        const SizedBox(height: 8),
        item(viuCartao, 'Ver meus cartões', () {
          setState(() => viuCartao = true);
          widget.irPara(2);
        }),
        item(viuAjuda, 'Conhecer a ajuda', () {
          setState(() => viuAjuda = true);
          widget.irPara(3);
        }),
        item(entendeuSimulado, 'Ler o aviso em Ajuda e Privacidade', () {
          setState(() => entendeuSimulado = true);
          widget.irPara(3);
        }),
        if (feitos == 3)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Pronto! Tu já conhece o essencial. 🚀',
                style: TextStyle(color: dourado, fontWeight: FontWeight.w600)),
          ),
      ]),
    );
  }

  /// Hub "Tudo num lugar só": conta, cartão, Pix, pagamentos, compras,
  /// segurança, metas e suporte nas telas reais do app; seguros,
  /// investimentos e empréstimo só como "em breve com parceiro
  /// autorizado", sem promessa de rendimento nem de aprovação.
  Widget _tudoNumLugar() {
    final itens = <(IconData, String, VoidCallback)>[
      (
        Icons.account_balance_wallet_outlined,
        'Conta e extrato',
        () => widget.irPara(1)
      ),
      (Icons.credit_card_outlined, 'Cartão', () => widget.irPara(2)),
      (Icons.bolt, 'Pix e transferências', () => _acaoSimulada(context, 'Pix')),
      (
        Icons.contactless_outlined,
        'Pix aproximação',
        () => abrirPixAproximacao(context)
      ),
      (
        Icons.alt_route_outlined,
        'Modalidades Pix',
        () => abrirPixModalidades(context)
      ),
      (
        Icons.receipt_outlined,
        'Pagamentos',
        () => _acaoSimulada(context, 'Pagar boleto')
      ),
      (Icons.shopping_bag_outlined, 'Compras', () => widget.irPara(2)),
      (
        Icons.phone_iphone_outlined,
        'Recarga telefone',
        () => _acaoSimulada(context, 'Recarga telefone')
      ),
      (Icons.savings_outlined, 'Metas e cofrinho', _cofrinho),
      (Icons.radar_outlined, 'Segurança', () => abrirOrbitaSegura(context)),
      (
        Icons.notifications_outlined,
        'Notificações',
        () => abrirNotificacoes(context)
      ),
      (
        Icons.health_and_safety_outlined,
        'Seguros',
        () => abrirEmBreve(context, 'Seguros', Icons.health_and_safety_outlined,
            ConteudoGalaxy.emBreveSeguros)
      ),
      (
        Icons.trending_up_outlined,
        'Investimentos',
        () => abrirEmBreve(context, 'Investimentos', Icons.trending_up_outlined,
            ConteudoGalaxy.emBreveInvestimentos)
      ),
      (
        Icons.handshake_outlined,
        'Empréstimo',
        () => abrirEmBreve(context, 'Empréstimo', Icons.handshake_outlined,
            ConteudoGalaxy.emBreveEmprestimo)
      ),
      (
        Icons.phonelink_erase_outlined,
        'Celular roubado',
        () => abrirCelularRoubado(context, aoBloquearCartoes: () {
              setState(() {
                conta.cartaoBloqueado = true;
                conta.virtualBloqueado = true;
              });
            })
      ),
      (
        Icons.verified_outlined,
        'App oficial',
        () => abrirBaixarOficial(context)
      ),
      (
        Icons.lightbulb_outline,
        'Seu dinheiro',
        () => abrirSeuDinheiro(context, aoAbrirCofrinho: _cofrinho)
      ),
      (
        Icons.security_outlined,
        'Segurança digital',
        () => abrirSegurancaDigital(context)
      ),
      (
        Icons.rocket_launch_outlined,
        'Conhecer o Galaxy',
        () => abrirConhecerGalaxy(context)
      ),
      (
        Icons.credit_score_outlined,
        'Cartão em detalhe',
        () => abrirCartaoDetalhe(context)
      ),
      (
        Icons.shield_outlined,
        'Central de Proteção',
        () => abrirCentralProtecao(context, aoIrCartao: () => widget.irPara(2))
      ),
      (
        Icons.info_outline,
        'Sobre a Galaxy Pay',
        () => abrirSobreGalaxy(context)
      ),
      (Icons.help_outline, 'Ajuda e suporte', () => widget.irPara(3)),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Tudo num lugar só',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
      const SizedBox(height: 4),
      const Text(
          'Conta, cartão, Pix, pagamentos, compras, segurança, metas e '
          'suporte na tua órbita. Seguros, investimentos e empréstimo: '
          'em breve, com parceiro autorizado.',
          style: TextStyle(color: suave, height: 1.4)),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.92,
        children: [
          for (final (icone, rotulo, onTap) in itens)
            Semantics(
              button: true,
              label: rotulo,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: superficie,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: CoresGalaxy.borda)),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icone, color: ciano, size: 28),
                        const SizedBox(height: 8),
                        Text(rotulo,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: texto,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                height: 1.25)),
                      ]),
                ),
              ),
            ),
        ],
      ),
    ]);
  }

  void _notificacoes() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: superficie,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Notificações',
              style: TextStyle(
                  color: texto, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          for (final n in conta.notificacoes)
            ListTile(
              leading: const Icon(Icons.notifications_outlined, color: ciano),
              title: Text(n, style: const TextStyle(color: texto)),
              minTileHeight: 56,
            ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ]),
      ),
    );
  }

  void _cofrinho() {
    final valorCtrl = TextEditingController(text: '50,00');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: superficie,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.savings_outlined, color: dourado, size: 52),
          const SizedBox(height: 12),
          const Text('Cofrinho Galaxy',
              style: TextStyle(
                  color: texto, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Simulação • valores fictícios',
              style: TextStyle(
                  color: dourado, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
              'Guardado: ${reais(conta.cofrinho)} • Saldo: ${reais(conta.saldoSimulado)}\nGuarda pra tua meta, no teu ritmo.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: suave, height: 1.45)),
          const SizedBox(height: 16),
          TextField(
            controller: valorCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: texto),
            decoration: const InputDecoration(
                labelText: 'Valor (R\$)', labelStyle: TextStyle(color: suave)),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
                child: FilledButton(
              onPressed: () async {
                final v = double.tryParse(valorCtrl.text
                        .replaceAll('.', '')
                        .replaceAll(',', '.')) ??
                    0;
                if (v <= 0 || v > conta.saldoSimulado) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Valor inválido ou maior que o saldo.')));
                  return;
                }
                final confirmou = await confirmarPagamentoSimulado(context,
                    tipo: 'Guardar no cofrinho',
                    valor: v,
                    destinoNome: 'Cofrinho Galaxy',
                    destinoDoc: mascararDoc(conta.cpfTeste),
                    destinoInst:
                        'Galaxy Pay (parceiro autorizado em preparação)',
                    chave: 'Cofrinho Galaxy');
                if (!confirmou || !context.mounted) return;
                if (!conta.guardarCofrinho(v)) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Valor inválido ou maior que o saldo.')));
                  return;
                }
                setState(() {});
                Navigator.pop(ctx);
                mostrarComprovante(context, conta.movimentos.first);
              },
              child: const Text('Guardar'),
            )),
            const SizedBox(width: 12),
            Expanded(
                child: OutlinedButton(
              onPressed: () async {
                final v = double.tryParse(valorCtrl.text
                        .replaceAll('.', '')
                        .replaceAll(',', '.')) ??
                    0;
                if (v <= 0 || v > conta.cofrinho) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Valor inválido ou maior que o cofrinho.')));
                  return;
                }
                final confirmou = await confirmarPagamentoSimulado(context,
                    tipo: 'Retirar do cofrinho',
                    valor: v,
                    destinoNome: conta.nome.isEmpty ? 'Kleyson' : conta.nome,
                    destinoDoc: mascararDoc(conta.cpfTeste),
                    destinoInst:
                        'Galaxy Pay (parceiro autorizado em preparação)',
                    chave: 'Cofrinho Galaxy');
                if (!confirmou || !context.mounted) return;
                if (!conta.retirarCofrinho(v)) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Valor inválido ou maior que o cofrinho.')));
                  return;
                }
                setState(() {});
                Navigator.pop(ctx);
                mostrarComprovante(context, conta.movimentos.first);
              },
              child: const Text('Retirar'),
            )),
          ]),
        ]),
      ),
    );
  }

  void _opcoes() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: superficie,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Opções',
              style: TextStyle(
                  color: texto, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          for (final (icone, titulo, aba) in [
            (Icons.credit_card_outlined, 'Meus cartões', 2),
            (Icons.receipt_long_outlined, 'Extrato', 1),
            (Icons.help_outline, 'Ajuda e robozinho', 3),
          ])
            ListTile(
              leading: Icon(icone, color: ciano),
              title: Text(titulo, style: const TextStyle(color: texto)),
              trailing: const Icon(Icons.chevron_right, color: suave),
              minTileHeight: 56,
              onTap: () {
                Navigator.pop(ctx);
                widget.irPara(aba);
              },
            ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined, color: ciano),
            title: const Text('Avisos', style: TextStyle(color: texto)),
            minTileHeight: 56,
            onTap: () {
              Navigator.pop(ctx);
              _notificacoes();
            },
          ),
          ListTile(
            leading: const Icon(Icons.shield_outlined, color: ciano),
            title: const Text('Segurança e desbloqueio',
                style: TextStyle(color: texto)),
            subtitle: const Text('Biometria ou senha do telefone',
                style: TextStyle(color: suave)),
            minTileHeight: 56,
            onTap: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'Desce na tela inicial até “Desbloqueio do aparelho”.')));
            },
          ),
          for (final (icone, titulo, subtitulo, abrir) in [
            (
              Icons.radar_outlined,
              'Órbita Segura',
              'Limite menor fora do Wi-Fi de confiança',
              abrirOrbitaSegura
            ),
            (
              Icons.notifications_outlined,
              'Notificações',
              'Avisos por app, WhatsApp e e-mail, do teu jeito',
              abrirNotificacoes
            ),
            (
              Icons.verified_outlined,
              'Baixar o app oficial',
              'Só loja oficial ou canal oficial do Kleyson',
              abrirBaixarOficial
            ),
          ])
            ListTile(
              leading: Icon(icone, color: ciano),
              title: Text(titulo, style: const TextStyle(color: texto)),
              subtitle: Text(subtitulo,
                  style: const TextStyle(color: suave, height: 1.4)),
              trailing: const Icon(Icons.chevron_right, color: suave),
              minTileHeight: 56,
              onTap: () {
                Navigator.pop(ctx);
                abrir(context);
              },
            ),
          ListTile(
            leading: const Icon(Icons.phonelink_erase_outlined, color: dourado),
            title: const Text('Celular roubado ou perdido',
                style: TextStyle(color: texto)),
            subtitle: const Text('Guia passo a passo e bloqueio de cartões',
                style: TextStyle(color: suave, height: 1.4)),
            trailing: const Icon(Icons.chevron_right, color: suave),
            minTileHeight: 56,
            onTap: () {
              Navigator.pop(ctx);
              abrirCelularRoubado(context, aoBloquearCartoes: () {
                setState(() {
                  conta.cartaoBloqueado = true;
                  conta.virtualBloqueado = true;
                });
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: erroCor),
            title: const Text('Sair da conta', style: TextStyle(color: texto)),
            minTileHeight: 56,
            onTap: () {
              Navigator.pop(ctx);
              estadoApp.sairTeste();
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(Rotas.login, (_) => false);
            },
          ),
        ])),
      ),
    );
  }

  void _acaoSimulada(BuildContext context, String tipo) {
    // Chave única de idempotência por intenção: repetir/toque duplo
    // reconhece a mesma chave e não debita duas vezes.
    final chaveIdempotencia = '$tipo-${DateTime.now().microsecondsSinceEpoch}';
    final valorCtrl = TextEditingController(text: '10,00');
    final destinoCtrl = TextEditingController(
        text: tipo == 'Recarga telefone' ? conta.celular : '');
    // Preenchimento manual só quando a chave é válida mas não está
    // no diretório de teste (nunca inventar destinatário).
    final nomeManualCtrl = TextEditingController();
    final instManualCtrl = TextEditingController();
    final ehPix = tipo == 'Pix' || tipo == 'Transferir';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: superficie,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
        // Autodetectação: digitou/colou a chave, já mostra quem recebe.
        final det = ehPix ? detectarChavePix(destinoCtrl.text) : null;
        return Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                  switch (tipo) {
                    'Pix' => Icons.bolt,
                    'Cobrar QR' => Icons.qr_code_2,
                    'Pagar boleto' => Icons.receipt_outlined,
                    'Recarga telefone' => Icons.phone_iphone_outlined,
                    'Transferir' => Icons.swap_horiz,
                    'Depositar' => Icons.arrow_downward,
                    _ => Icons.group_add_outlined,
                  },
                  color: dourado,
                  size: 56),
              const SizedBox(height: 12),
              Text('$tipo',
                  style: const TextStyle(
                      color: texto, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Simulação • valores fictícios',
                  style: TextStyle(
                      color: dourado,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                  switch (tipo) {
                    'Indicar' =>
                      'Teu código: GALAXY-${conta.usuario.isEmpty ? 'TESTE' : conta.usuario.toUpperCase()}. No lançamento, indicação vale R\$ 10 + R\$ 10 após depósito de R\$ 10, com regras publicadas.',
                    'Cobrar QR' =>
                      'Mostra o QR pro cliente: ele digita o valor e a gorjeta. Confirmando aqui, o recebimento cai no saldo e no extrato.',
                    'Pagar boleto' =>
                      'Digita ou cola a linha digitável e o valor do boleto.',
                    'Recarga telefone' =>
                      'Recarga de celular pro número que tu escolher.',
                    'Transferir' =>
                      'Transferência pra uma chave Pix. Confere o destino antes de confirmar.',
                    'Depositar' => 'O valor cai no saldo e aparece no extrato.',
                    _ =>
                      'Envia Pix pra uma chave. Confere o destino antes de confirmar.',
                  },
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: suave, height: 1.45)),
              if (tipo == 'Cobrar QR') ...[
                const SizedBox(height: 16),
                Container(
                  width: 168,
                  height: 168,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16)),
                  child: GridView.count(
                    crossAxisCount: 7,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (var i = 0; i < 49; i++)
                        Container(
                          margin: const EdgeInsets.all(1.5),
                          color: (i * 7 + i ~/ 7) % 3 == 0
                              ? Colors.black
                              : Colors.white,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text('QR Galaxy Pay',
                    style: TextStyle(color: suave, fontSize: 13)),
              ],
              if (tipo == 'Pix' ||
                  tipo == 'Transferir' ||
                  tipo == 'Pagar boleto' ||
                  tipo == 'Recarga telefone') ...[
                const SizedBox(height: 16),
                TextField(
                  controller: destinoCtrl,
                  onChanged: ehPix ? (_) => setSheet(() {}) : null,
                  keyboardType: tipo == 'Recarga telefone'
                      ? TextInputType.phone
                      : tipo != 'Pagar boleto'
                          ? TextInputType.emailAddress
                          : TextInputType.number,
                  inputFormatters:
                      tipo == 'Recarga telefone' ? [_CelularFormatter()] : null,
                  style: const TextStyle(color: texto),
                  decoration: InputDecoration(
                      labelText: tipo == 'Recarga telefone'
                          ? 'Telefone com DDD'
                          : tipo != 'Pagar boleto'
                              ? 'Chave Pix'
                              : 'Linha digitável',
                      hintText: tipo == 'Recarga telefone'
                          ? '(21) 99999-9999'
                          : tipo != 'Pagar boleto'
                              ? 'ex.: amigo@teste.com'
                              : '00000.00000 00000.000000',
                      labelStyle: const TextStyle(color: suave),
                      hintStyle: const TextStyle(color: suave)),
                ),
              ],
              if (ehPix) ...[
                const SizedBox(height: 10),
                if (destinoCtrl.text.trim().isEmpty)
                  const Text(exemplosChavePix,
                      style: TextStyle(color: suave, fontSize: 12, height: 1.4))
                else if (!det!.valida)
                  Text('⚠️ ${det.erro}',
                      style: const TextStyle(
                          color: erroCor, fontSize: 13, height: 1.4))
                else if (det.conhecida)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: superficie2,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ciano)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('✓ ${det.rotulo} detectada — quem recebe:',
                              style: const TextStyle(
                                  color: ciano, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(det.destinatario!.nome,
                              style: const TextStyle(
                                  color: texto,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold)),
                          Text(
                              'CPF/CNPJ ${det.destinatario!.docMascarado} · '
                              '${det.destinatario!.instituicao}',
                              style:
                                  const TextStyle(color: suave, height: 1.4)),
                          const Text(
                              'Confere se é essa pessoa mesmo antes de '
                              'confirmar. No produto real, essa consulta é '
                              'no DICT pelo parceiro autorizado.',
                              style: TextStyle(
                                  color: suave, fontSize: 12, height: 1.4)),
                        ]),
                  )
                else ...[
                  Text(
                      '⚠️ ${det.rotulo} válida, mas não achei essa chave '
                      'no diretório de teste. Confere cada caractere — '
                      'chave errada manda pra pessoa errada. No produto '
                      'real, a consulta é no DICT pelo parceiro '
                      'autorizado. Pra testar aqui, preenche quem recebe:',
                      style: const TextStyle(
                          color: dourado, fontSize: 13, height: 1.45)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nomeManualCtrl,
                    style: const TextStyle(color: texto),
                    decoration: const InputDecoration(
                        labelText: 'Nome de quem recebe',
                        labelStyle: TextStyle(color: suave)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: instManualCtrl,
                    style: const TextStyle(color: texto),
                    decoration: const InputDecoration(
                        labelText: 'Instituição de quem recebe (opcional)',
                        labelStyle: TextStyle(color: suave)),
                  ),
                ],
              ],
              if (tipo != 'Indicar') ...[
                const SizedBox(height: 16),
                TextField(
                  controller: valorCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: texto),
                  decoration: const InputDecoration(
                      labelText: 'Valor (R\$)',
                      labelStyle: TextStyle(color: suave)),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final v = double.tryParse(valorCtrl.text
                            .replaceAll('.', '')
                            .replaceAll(',', '.')) ??
                        0;
                    // Órbita Segura: fora do Wi-Fi de confiança,
                    // Pix/transferência e boleto têm teto menor.
                    final cache = CacheLocal.instancia;
                    if (cache.foraDoWifiConfiavel &&
                        ((tipo == 'Pix' && v > cache.limitePixForaDeCasa) ||
                            (tipo == 'Pagar boleto' &&
                                v > cache.tetoBoletoForaDeCasa))) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              'Órbita Segura: fora do Wi-Fi de confiança, '
                              '${tipo == 'Pix' ? 'Pix vai até ${reais(cache.limitePixForaDeCasa)}' : 'boleto vai até ${reais(cache.tetoBoletoForaDeCasa)}'} '
                              'nesta versão. Ajusta em Início > Tudo num '
                              'lugar só > Segurança.')));
                      return;
                    }
                    if (tipo == 'Recarga telefone' &&
                        destinoCtrl.text.replaceAll(RegExp(r'\D'), '').length <
                            10) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text(
                              'Digita o telefone com DDD pra recarregar.')));
                      return;
                    }
                    if (ehPix) {
                      final d = detectarChavePix(destinoCtrl.text);
                      if (destinoCtrl.text.trim().isEmpty || !d.valida) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(destinoCtrl.text.trim().isEmpty
                                ? 'Escreve a chave Pix de quem vai receber.'
                                : d.erro)));
                        return;
                      }
                      if (!d.conhecida && nomeManualCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                                content: Text('Chave não encontrada no teste: '
                                    'confere a chave ou preenche o nome '
                                    'de quem recebe.')));
                        return;
                      }
                    }
                    if (tipo != 'Indicar') {
                      if (v <= 0 ||
                          (tipo != 'Depositar' &&
                              tipo != 'Cobrar QR' &&
                              v > conta.saldoSimulado)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Valor inválido ou maior que o saldo.')));
                        return;
                      }
                      final detConf =
                          ehPix ? detectarChavePix(destinoCtrl.text) : null;
                      final confirmou = await confirmarPagamentoSimulado(
                          context,
                          tipo: tipo,
                          valor: v,
                          destinoNome: detConf?.destinatario?.nome ??
                              (nomeManualCtrl.text.trim().isNotEmpty
                                  ? nomeManualCtrl.text.trim()
                                  : switch (tipo) {
                                      'Pagar boleto' =>
                                        'Beneficiário do boleto',
                                      'Recarga telefone' =>
                                        'Telefone ${mascararChave(destinoCtrl.text)}',
                                      'Depositar' => 'Tua conta Galaxy Pay',
                                      'Cobrar QR' => 'Tua conta Galaxy Pay',
                                      _ => 'Destinatário da chave Pix',
                                    }),
                          destinoDoc: detConf?.destinatario?.docMascarado ??
                              mascararDoc(ehPix ? destinoCtrl.text : ''),
                          destinoInst: detConf?.destinatario?.instituicao ??
                              (instManualCtrl.text.trim().isNotEmpty
                                  ? instManualCtrl.text.trim()
                                  : switch (tipo) {
                                      'Pagar boleto' =>
                                        'Banco / instituição recebedora do boleto',
                                      'Recarga telefone' => 'Operadora',
                                      _ =>
                                        'Galaxy Pay (parceiro autorizado em preparação)',
                                    }),
                          chave: tipo == 'Depositar' || tipo == 'Cobrar QR'
                              ? 'QR / chave Galaxy Pay'
                              : mascararChave(destinoCtrl.text));
                      if (!confirmou || !context.mounted) return;
                    }
                    final ok = switch (tipo) {
                      'Pix' => conta.pixSimulado(v,
                          chaveIdempotencia: chaveIdempotencia,
                          destino: destinoCtrl.text.trim(),
                          destinatarioNomeManual: nomeManualCtrl.text,
                          destinatarioInstManual: instManualCtrl.text),
                      'Transferir' => conta.pixSimulado(v,
                          chaveIdempotencia: chaveIdempotencia,
                          destino: destinoCtrl.text.trim(),
                          transferencia: true,
                          destinatarioNomeManual: nomeManualCtrl.text,
                          destinatarioInstManual: instManualCtrl.text),
                      'Depositar' => conta.cobrarQrSimulado(v, deposito: true),
                      'Pagar boleto' => conta.pagarBoletoSimulado(v,
                          chaveIdempotencia: chaveIdempotencia,
                          codigo: destinoCtrl.text.trim()),
                      'Recarga telefone' => conta.recargaSimulada(v,
                          chaveIdempotencia: chaveIdempotencia,
                          numero: destinoCtrl.text.trim()),
                      'Cobrar QR' => conta.cobrarQrSimulado(v),
                      _ => true,
                    };
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content:
                              Text('Valor inválido ou maior que o saldo.')));
                      return;
                    }
                    setState(() {});
                    Navigator.pop(ctx);
                    if (tipo == 'Indicar') {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pronto!')));
                    } else {
                      mostrarComprovante(context, conta.movimentos.first);
                    }
                  },
                  child: Text(switch (tipo) {
                    'Indicar' => 'Entendi',
                    'Cobrar QR' => 'Confirmar recebimento',
                    'Pagar boleto' => 'Pagar boleto',
                    'Recarga telefone' => 'Recarregar',
                    'Transferir' => 'Transferir',
                    'Depositar' => 'Depositar',
                    _ => 'Enviar Pix',
                  }),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar')),
            ]),
          ),
        );
      }),
    );
  }
}

/// Passo 4 — tela de confirmação antes de pagar (simulação).
/// Mostra valor, tipo e destino mascarado; só executa se confirmar.
Future<bool> confirmarPagamentoSimulado(BuildContext context,
    {required String tipo,
    required double valor,
    required String destinoNome,
    required String destinoDoc,
    required String destinoInst,
    required String chave}) async {
  Widget linha(String rotulo, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 128,
              child: Text(rotulo,
                  style: const TextStyle(color: suave, fontSize: 13))),
          Expanded(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: texto, fontWeight: FontWeight.w600))),
        ]),
      );
  final r = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: superficie,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.fact_check_outlined, color: ciano, size: 52),
          const SizedBox(height: 10),
          const Text('Confere antes de confirmar',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: texto, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Simulação • valores fictícios • nenhum dinheiro real',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: dourado, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Text(reais(valor),
              style: const TextStyle(
                  color: dourado, fontSize: 34, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          linha('Tipo', tipo),
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Destino',
                  style: TextStyle(
                      color: texto,
                      fontSize: 17,
                      fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          linha('Nome', destinoNome),
          linha('CPF/CNPJ', destinoDoc),
          linha('Instituição', destinoInst),
          linha('Chave / código', chave),
          linha('Saldo atual', reais(conta.saldoSimulado)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar pagamento simulado'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Voltar e corrigir')),
        ]),
      ),
    ),
  );
  return r ?? false;
}

/// Comprovante completo: pra onde foi, de quem é, CPF/CNPJ mascarado
/// e instituição dos dois lados. Compartilhar copia o texto completo.
void mostrarComprovante(BuildContext context, Movimento mov) {
  Widget linha(String rotulo, String valor) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 128,
              child: Text(rotulo,
                  style: const TextStyle(color: suave, fontSize: 13))),
          Expanded(
              child: Text(valor,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: texto, fontWeight: FontWeight.w600))),
        ]),
      );
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: superficie,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.receipt_long_outlined, color: dourado, size: 52),
          const SizedBox(height: 10),
          const Text('Comprovante',
              style: TextStyle(
                  color: texto, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(mov.titulo, style: const TextStyle(color: suave)),
          const SizedBox(height: 10),
          Text(reais(mov.valor.abs()),
              style: const TextStyle(
                  color: dourado, fontSize: 34, fontWeight: FontWeight.bold)),
          Text('✓ ${mov.status}',
              style:
                  const TextStyle(color: ciano, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          linha('Data e hora', mov.dataHora),
          linha('Tipo', mov.titulo),
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Destino',
                  style: TextStyle(
                      color: texto,
                      fontSize: 17,
                      fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          linha('Nome', mov.destinatarioNome),
          linha('CPF/CNPJ', mov.destinatarioDoc),
          linha('Instituição', mov.destinatarioInst),
          linha('Chave / código', mov.chave),
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Origem',
                  style: TextStyle(
                      color: texto,
                      fontSize: 17,
                      fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          linha('Nome', mov.pagadorNome),
          linha('CPF/CNPJ', mov.pagadorDoc),
          linha('Instituição', mov.pagadorInst),
          linha('Saldo da conta', reais(conta.saldoSimulado)),
          const SizedBox(height: 6),
          Text(
              'Galaxy Pay · parceiro autorizado em preparação\nID da transação: ${mov.id}\nPrecisa de ajuda? Fala com a gente na aba Ajuda do aplicativo.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: suave, height: 1.45, fontSize: 13)),
          const SizedBox(height: 6),
          const Text(
              'CPF/CNPJ sempre mascarado, nunca completo. Nesta versão de teste nenhum dinheiro real se moveu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: suave, height: 1.4, fontSize: 13)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(
                    ClipboardData(text: mov.textoComprovante));
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                      content: Text(
                          'Comprovante copiado! Cola onde quiser compartilhar.')));
                }
              },
              icon: const Icon(Icons.share_outlined),
              label: const Text('Compartilhar comprovante'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Voltar pra conta')),
        ]),
      ),
    ),
  );
}

class ExtratoTab extends StatefulWidget {
  const ExtratoTab({super.key});
  @override
  State<ExtratoTab> createState() => _ExtratoTabState();
}

class _ExtratoTabState extends State<ExtratoTab> {
  String filtro = 'Todos';
  static const filtros = [
    'Todos',
    'Entradas',
    'Saídas',
    'Cartão',
    'Pix',
    'Boleto'
  ];

  bool _passa(Movimento m) => switch (filtro) {
        'Entradas' => m.valor >= 0,
        'Saídas' => m.valor < 0,
        'Cartão' => m.categoria == 'Cartão',
        'Pix' => m.categoria == 'Pix',
        'Boleto' => m.categoria == 'Boleto',
        'Recarga' => m.categoria == 'Recarga',
        'Cofrinho' => m.categoria == 'Cofrinho',
        _ => true,
      };

  IconData _icone(Movimento m) => switch (m.categoria) {
        'Pix' => Icons.bolt,
        'Cartão' => Icons.credit_card_outlined,
        'Boleto' => Icons.receipt_outlined,
        'Recarga' => Icons.phone_iphone_outlined,
        'Cofrinho' => Icons.savings_outlined,
        _ => m.valor >= 0 ? Icons.arrow_downward : Icons.arrow_upward,
      };

  @override
  Widget build(BuildContext context) {
    final entradas = conta.movimentos
        .where((m) => m.valor > 0)
        .fold<double>(0, (a, m) => a + m.valor);
    final saidas = conta.movimentos
        .where((m) => m.valor < 0)
        .fold<double>(0, (a, m) => a - m.valor);
    final lista = conta.movimentos.where(_passa).toList();
    Widget resumo(String rotulo, String valor, Color cor) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: superficie,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: CoresGalaxy.borda)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rotulo, style: const TextStyle(color: suave, fontSize: 13)),
              const SizedBox(height: 4),
              Text(valor,
                  style: TextStyle(
                      color: cor, fontWeight: FontWeight.bold, fontSize: 17)),
            ]),
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        const Text('Extrato',
            style: TextStyle(
                fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 8),
        Text('Saldo da conta: ${reais(conta.saldoSimulado)}',
            style: const TextStyle(color: suave, fontSize: 16)),
        const SizedBox(height: 20),
        Row(children: [
          resumo('Entradas', '+ ${reais(entradas)}', ciano),
          const SizedBox(width: 12),
          resumo('Saídas', '- ${reais(saidas)}', dourado),
        ]),
        const SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final f in filtros)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f),
                  selected: filtro == f,
                  selectedColor: dourado,
                  backgroundColor: superficie,
                  side: const BorderSide(color: CoresGalaxy.borda),
                  labelStyle: TextStyle(
                      color: filtro == f ? fundo : texto,
                      fontWeight: FontWeight.w600),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  onSelected: (_) => setState(() => filtro = f),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('Hoje',
            style: TextStyle(
                color: texto, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        if (lista.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: superficie, borderRadius: BorderRadius.circular(16)),
            child: const Text('Nenhum movimento neste filtro ainda.',
                style: TextStyle(color: suave)),
          ),
        for (final mov in lista)
          InkWell(
            onTap: () => mostrarComprovante(context, mov),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: superficie,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CoresGalaxy.borda)),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: superficie2,
                  child: Icon(_icone(mov),
                      color: mov.valor >= 0 ? ciano : dourado, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(mov.titulo,
                          style: const TextStyle(
                              color: texto, fontWeight: FontWeight.w600)),
                      Text('${mov.detalhe} • ${mov.quando}',
                          style: const TextStyle(color: suave, fontSize: 13)),
                    ])),
                Text('${mov.valor >= 0 ? '+' : '-'} ${reais(mov.valor.abs())}',
                    style: TextStyle(
                        color: mov.valor >= 0 ? ciano : texto,
                        fontWeight: FontWeight.bold)),
              ]),
            ),
          ),
      ],
    );
  }
}

class CartaoTab extends StatefulWidget {
  const CartaoTab({super.key, required this.irPara});
  final ValueChanged<int> irPara;
  @override
  State<CartaoTab> createState() => _CartaoTabState();
}

class _CartaoTabState extends State<CartaoTab> {
  void _aviso(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Widget _caixa(List<Widget> filhos) => Container(
        decoration: BoxDecoration(
            color: superficie,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CoresGalaxy.borda)),
        child: Column(children: filhos),
      );

  Widget _opcao(
          IconData icone, String titulo, String sub, VoidCallback onTap) =>
      ListTile(
        leading: Icon(icone, color: ciano),
        title: Text(titulo,
            style: const TextStyle(color: texto, fontWeight: FontWeight.w600)),
        subtitle: Text(sub, style: const TextStyle(color: suave)),
        trailing: const Icon(Icons.chevron_right, color: suave),
        minTileHeight: 56,
        onTap: onTap,
      );

  void _verNumero({required bool virtual}) {
    Widget linha(String r, String v) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            SizedBox(
                width: 84,
                child: Text(r, style: const TextStyle(color: suave))),
            Expanded(
                child: SelectableText(v,
                    style: const TextStyle(
                        color: texto, fontWeight: FontWeight.w600))),
          ]),
        );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: superficie,
        title: Text(virtual ? 'Cartão virtual' : 'Cartão físico',
            style: const TextStyle(color: texto, fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          linha(
              'Número',
              virtual
                  ? conta.numeroVirtualCompleto
                  : conta.numeroFisicoCompleto),
          linha('Validade',
              virtual ? conta.validadeVirtual : conta.validadeFisico),
          linha('CVV', virtual ? conta.cvvVirtual : conta.cvvFisico),
          linha('Nome',
              conta.nome.isEmpty ? 'CLIENTE GALAXY' : conta.nome.toUpperCase()),
          const SizedBox(height: 12),
          const Text(
              'Nunca compartilha número, validade ou CVV do teu cartão com ninguém.',
              style: TextStyle(color: suave, height: 1.45)),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ],
      ),
    );
  }

  void _compraVirtual() {
    final valorCtrl = TextEditingController(text: '25,00');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: superficie,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.shopping_bag_outlined, color: dourado, size: 52),
          const SizedBox(height: 12),
          const Text('Compra com cartão virtual',
              style: TextStyle(
                  color: texto, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
              'Testa o cartão virtual numa loja de exemplo. O valor sai do saldo e aparece no extrato.',
              textAlign: TextAlign.center,
              style: TextStyle(color: suave, height: 1.45)),
          const SizedBox(height: 16),
          TextField(
            controller: valorCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: texto),
            decoration: const InputDecoration(
                labelText: 'Valor (R\$)', labelStyle: TextStyle(color: suave)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final v = double.tryParse(valorCtrl.text
                        .replaceAll('.', '')
                        .replaceAll(',', '.')) ??
                    0;
                if (!conta.compraVirtualSimulada(v)) {
                  _aviso(
                      'Não deu: confere se o virtual tá ativo, desbloqueado e com saldo/limite.');
                  return;
                }
                setState(() {});
                Navigator.pop(ctx);
                mostrarComprovante(context, conta.movimentos.first);
              },
              child: const Text('Confirmar compra'),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        const Text('Meus cartões',
            style: TextStyle(
                fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 8),
        const Text(
            'Pré-pago, sem anuidade e sem fatura. Primeiro cria o virtual e pede o físico; depois controla tudo por aqui.',
            style: TextStyle(color: suave, fontSize: 16, height: 1.4)),
        const SizedBox(height: 24),
        if (!conta.virtualCriado) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                setState(() => conta.criarVirtual());
                _aviso('Cartão virtual criado! Ativa ele pra comprar online.');
              },
              icon: const Icon(Icons.phone_iphone_outlined),
              label: const Text('Criar cartão virtual'),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!conta.fisicoPedido) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() => conta.pedirFisico());
                _aviso('Cartão físico pedido! Acompanha a entrega por aqui.');
              },
              icon: const Icon(Icons.credit_card_outlined),
              label: const Text('Pedir cartão físico'),
            ),
          ),
          const SizedBox(height: 24),
        ],
        const Text('Cartão virtual',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        if (!conta.virtualCriado)
          _caixa([
            const ListTile(
              leading: Icon(Icons.phone_iphone_outlined, color: ciano),
              title: Text('Ainda não criado',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text('Cria em segundos e usa pra compras online.',
                  style: TextStyle(color: suave)),
            ),
          ])
        else ...[
          _CartaoVisual(
              estilo: conta.estiloCartao,
              nome: conta.nome,
              compacto: true,
              bloqueado: conta.virtualBloqueado),
          const SizedBox(height: 12),
          _caixa([
            SwitchListTile(
              value: conta.virtualAtivo,
              activeColor: dourado,
              secondary: const Icon(Icons.shopping_bag_outlined, color: ciano),
              title: const Text('Ativar pra compras online',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  conta.virtualAtivo
                      ? 'Ativo: já pode testar uma compra.'
                      : 'Desativado: ativa quando quiser comprar.',
                  style: const TextStyle(color: suave)),
              onChanged: conta.virtualBloqueado
                  ? null
                  : (v) => setState(() => conta.virtualAtivo = v),
            ),
            const Divider(color: CoresGalaxy.borda, height: 1),
            _opcao(
                Icons.shopping_bag_outlined,
                'Fazer compra de teste',
                conta.virtualAtivo && !conta.virtualBloqueado
                    ? 'Testa o virtual numa loja de exemplo'
                    : 'Ativa e desbloqueia o virtual primeiro',
                _compraVirtual),
            const Divider(color: CoresGalaxy.borda, height: 1),
            SwitchListTile(
              value: conta.virtualBloqueado,
              activeColor: dourado,
              secondary: Icon(
                  conta.virtualBloqueado
                      ? Icons.lock
                      : Icons.lock_open_outlined,
                  color: ciano),
              title: const Text('Bloquear cartão virtual',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  conta.virtualBloqueado
                      ? 'Bloqueado: nenhuma compra passa.'
                      : 'Desbloqueado.',
                  style: const TextStyle(color: suave)),
              onChanged: (v) => setState(() => conta.virtualBloqueado = v),
            ),
            const Divider(color: CoresGalaxy.borda, height: 1),
            _opcao(Icons.visibility_outlined, 'Ver número do virtual',
                conta.numeroVirtual, () => _verNumero(virtual: true)),
            const Divider(color: CoresGalaxy.borda, height: 1),
            _opcao(
                Icons.receipt_long_outlined,
                'Ver extrato do cartão',
                'Compras do virtual aparecem no extrato',
                () => widget.irPara(1)),
          ]),
        ],
        const SizedBox(height: 28),
        const Text('Cartão físico',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        _CartaoVisual(
            estilo: conta.estiloCartao,
            nome: conta.nome,
            bloqueado: conta.cartaoBloqueado),
        const SizedBox(height: 12),
        _caixa([
          ListTile(
            leading: const Icon(Icons.local_shipping_outlined, color: ciano),
            title: const Text('Entrega do físico',
                style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
            subtitle:
                Text(conta.fisicoStatus, style: const TextStyle(color: suave)),
            minTileHeight: 56,
          ),
          const Divider(color: CoresGalaxy.borda, height: 1),
          SwitchListTile(
            value: conta.cartaoBloqueado,
            activeColor: dourado,
            secondary: Icon(
                conta.cartaoBloqueado ? Icons.lock : Icons.lock_open_outlined,
                color: ciano),
            title: const Text('Bloquear cartão físico',
                style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
            subtitle: Text(
                conta.cartaoBloqueado ? 'Bloqueado na hora.' : 'Desbloqueado.',
                style: const TextStyle(color: suave)),
            onChanged: (v) => setState(() => conta.cartaoBloqueado = v),
          ),
          const Divider(color: CoresGalaxy.borda, height: 1),
          _opcao(Icons.visibility_outlined, 'Ver número do físico',
              conta.numeroFisico, () => _verNumero(virtual: false)),
          const Divider(color: CoresGalaxy.borda, height: 1),
          _opcao(
              Icons.trending_up_outlined,
              'Limite diário: ${reais(conta.limiteDiario)}',
              'Pedir aumento de limite', () {
            if (conta.aumentarLimite()) {
              setState(() {});
              _aviso(
                  'Limite diário aumentado pra ${reais(conta.limiteDiario)}.');
            } else {
              _aviso('Limite diário já tá no máximo: R\$ 10.000.');
            }
          }),
        ]),
      ],
    );
  }
}

class AjudaTab extends StatelessWidget {
  const AjudaTab({super.key});

  static const faqs = [
    (
      'Como abro minha conta?',
      'Toca em “Abrir minha conta grátis”, preenche teus dados, cria a senha, confirma o endereço pelo CEP, escolhe o cartão e envia pra análise. Nesta versão, usa só dados de teste.'
    ),
    (
      'O saldo e os cartões são de verdade?',
      'Ainda não: $avisoDesenvolvimento. O fluxo é igual ao do cliente pra tu testar tudo.'
    ),
    (
      'Como crio e ativo o cartão virtual?',
      'Na aba Cartão, toca em “Criar cartão virtual” e depois liga “Ativar pra compras online”. Aí dá pra fazer uma compra de teste e ver no extrato.'
    ),
    (
      'Como peço o cartão físico?',
      'Na aba Cartão, toca em “Pedir cartão físico”. Ele é pré-pago, sem anuidade e sem fatura; acompanha a entrega por aqui.'
    ),
    (
      'Como bloqueio um cartão?',
      'Na aba Cartão, liga “Bloquear” no virtual ou no físico. Bloqueia na hora e dá pra desbloquear quando quiser.'
    ),
    (
      'Como aumento meu limite?',
      'Na aba Cartão, em “Aumentar limite”. Nesta versão aprova na hora; com parceiro autorizado, depende do teu histórico de uso.'
    ),
    (
      'Como pago um boleto?',
      'Na tela inicial, toca em “Pagar boleto”, digita a linha digitável e o valor e confirma. Aparece no extrato.'
    ),
    (
      'Como cobro no QR com gorjeta?',
      'Na tela inicial, toca em “Cobrar QR” e mostra o QR pro cliente: ele digita o valor e a gorjeta. Confirmando, o recebimento cai no saldo.'
    ),
    (
      'Como envio um Pix?',
      'Na tela inicial, toca em “Pix”, informa a chave e o valor e confirma. Aparece no extrato.'
    ),
    (
      'Como confirmo e-mail e telefone?',
      'Na abertura da conta, a gente manda código pro e-mail e pro telefone, por SMS ou WhatsApp, do jeito que tu escolher. Nesta versão o código aparece na tela.'
    ),
    (
      'Qual é a regra da senha?',
      'Primeira letra maiúscula, resto das letras minúsculo, com número e símbolo. Exemplo: Galaxy123!'
    ),
    (
      'Caí num golpe, e agora?',
      'Bloqueia os cartões na aba Cartão, troca tua senha e chama o robozinho pra falar com uma pessoa. Nunca passa senha ou código pra ninguém.'
    ),
    (
      'Quais dados vocês guardam de mim?',
      'Nesta versão, nenhum dado real: CPF, senha e cartão são de teste e ficam só no teu aparelho. Lista de espera guarda só nome, WhatsApp ou e-mail, profissão e indicação opcional. Detalhe completo em “Política de privacidade” aqui na Ajuda.'
    ),
    (
      'Vocês pedem senha ou código no chat?',
      'Nunca. Nem o robozinho. Se alguém pedir senha, código, CPF completo ou número de cartão em nome do Galaxy Pay, é golpe. Lê os “Termos de segurança” aqui na Ajuda.'
    ),
    (
      'O que é a Órbita Segura?',
      'É a camada extra fora de casa: fora do teu Wi-Fi de confiança, o limite de Pix e transferência fica menor e o boleto tem teto. Nesta versão o app não lê o nome real da tua rede. Liga em Início > Tudo num lugar só > Segurança.'
    ),
    (
      'Celular roubado ou perdido, e agora?',
      'Apaga o aparelho à distância (Android: Encontre Meu Dispositivo; iPhone: app Buscar), bloqueia os cartões na aba Cartão, avisa teus outros bancos e a operadora, troca as senhas e faz boletim de ocorrência. Guia completo aqui na Ajuda, em "Celular roubado ou perdido".'
    ),
    (
      'Como escolho meus avisos?',
      'Em Ajuda > Notificações tu escolhe canal (app, WhatsApp ou e-mail) e tipo (transações, compras no cartão, segurança). Nesta versão a escolha fica só no teu aparelho.'
    ),
    (
      'Tem seguro, investimento ou empréstimo?',
      'Ainda não: em breve, só com parceiro autorizado e contrato assinado. Sem promessa de rendimento nem de aprovação, e ninguém pode cobrar taxa pra liberar crédito em nome do Galaxy Pay.'
    ),
    (
      'Onde baixo o aplicativo oficial?',
      'Só da loja oficial do teu aparelho, conferindo o desenvolvedor. Nesta fase de teste, o APK só vem pelo canal oficial do Kleyson. APK de link estranho com nossa marca é risco de golpe: não instala.'
    ),
    (
      'Como me protejo de golpe?',
      'Na central "Segurança digital Galaxy", aqui na Ajuda: falsa central, phishing, comprovante Pix falso, maquininha, loja falsa e mais, com sinal de alerta e o que fazer. Regra número um: o Galaxy Pay nunca pede senha, código, CPF completo ou cartão.'
    ),
    (
      'Como monto minha reserva de emergência?',
      'Começa guardando um pouco toda semana no Cofrinho Galaxy, com meta chamada "reserva", e mira com o tempo alguns meses das despesas essenciais. Mais dicas na área "Seu dinheiro", aqui na Ajuda. Educação geral, sem promessa de rendimento.'
    ),
    (
      'O que é Pix por aproximação?',
      'É pagar encostando o celular na maquininha, sem ler QR: precisa de NFC ligado, internet e maquininha habilitada, e toda transação pede senha ou biometria. Nem todo celular tem NFC — confere em Configurações > Conexões. Vê em Início > Tudo num lugar só > Pix aproximação.'
    ),
    (
      'Quais são as modalidades do Pix?',
      'Tradicional pra pagar na hora, aproximação na maquininha, agendado pra data certa, automático pra conta recorrente com teto, e crédito em preparação com parceiro autorizado, sem promessa. Vê em Início > Tudo num lugar só > Modalidades Pix.'
    ),
    (
      'Login e desbloqueio são seguros?',
      'Login é CPF + tua senha. Se quiser, liga biometria ou senha do telefone em Início > Desbloqueio do aparelho. Nunca pedimos senha ou código fora do app.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
        color: Colors.transparent,
        child: Stack(children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
            children: [
              const Text('Ajuda',
                  style: TextStyle(
                      fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
              const SizedBox(height: 8),
              const Text(
                  'Perguntas frequentes primeiro. Não achou? Chama o robozinho aqui embaixo.',
                  style: TextStyle(color: suave, fontSize: 16, height: 1.4)),
              const SizedBox(height: 12),
              aviso(),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                    color: superficie,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CoresGalaxy.borda)),
                child: Column(children: [
                  ListTile(
                    leading:
                        const Icon(Icons.privacy_tip_outlined, color: ciano),
                    title: const Text('Política de privacidade',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'O que a gente coleta (quase nada hoje), teus direitos e contato oficial.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirPrivacidade(context),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading: const Icon(Icons.shield_outlined, color: dourado),
                    title: const Text('Termos de segurança',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Nunca pedimos senha ou código. Como se proteger de golpe.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirSeguranca(context),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading: const Icon(Icons.radar_outlined, color: ciano),
                    title: const Text('Órbita Segura',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Limite menor de Pix e teto de boleto fora do Wi-Fi de confiança.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirOrbitaSegura(context),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading:
                        const Icon(Icons.notifications_outlined, color: ciano),
                    title: const Text('Notificações',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Avisos por app, WhatsApp e e-mail, do teu jeito. Só neste aparelho.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirNotificacoes(context),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading: const Icon(Icons.phonelink_erase_outlined,
                        color: dourado),
                    title: const Text('Celular roubado ou perdido',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Apagar à distância, bloquear cartões e conta, protocolo e pessoa real.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () =>
                        abrirCelularRoubado(context, aoBloquearCartoes: () {
                      conta.cartaoBloqueado = true;
                      conta.virtualBloqueado = true;
                    }),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading: const Icon(Icons.verified_outlined, color: ciano),
                    title: const Text('Baixar o app oficial',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Só loja oficial ou canal oficial do Kleyson. Cuidado com APK falso.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirBaixarOficial(context),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading:
                        const Icon(Icons.security_outlined, color: dourado),
                    title: const Text('Segurança digital Galaxy',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Guia de golpes: falsa central, phishing, comprovante falso, maquininha e mais.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirSegurancaDigital(context),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading: const Icon(Icons.lightbulb_outline, color: ciano),
                    title: const Text('Seu dinheiro',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Reserva de emergência, metas, hábitos e bem-estar financeiro.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirSeuDinheiro(context),
                  ),
                  const Divider(color: CoresGalaxy.borda, height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline, color: dourado),
                    title: const Text('Sobre a Galaxy Pay',
                        style: TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Missão, quem somos, fase atual e valores. Sem número inventado.',
                        style: TextStyle(color: suave, height: 1.4)),
                    trailing: const Icon(Icons.chevron_right, color: suave),
                    onTap: () => abrirSobreGalaxy(context),
                  ),
                ]),
              ),
              for (final (pergunta, resposta) in faqs)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: superficie,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoresGalaxy.borda)),
                  child: ExpansionTile(
                    iconColor: dourado,
                    collapsedIconColor: ciano,
                    title: Text(pergunta,
                        style: const TextStyle(
                            color: texto, fontWeight: FontWeight.w600)),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(resposta,
                              style:
                                  const TextStyle(color: suave, height: 1.45)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: FilledButton.icon(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: superficie,
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28))),
                builder: (_) => const BotAssistente(),
              ),
              icon: const Icon(Icons.smart_toy_outlined),
              label: const Text('Robozinho'),
              style: FilledButton.styleFrom(
                  minimumSize: const Size(56, 56),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ]));
  }
}

/// Bot assistente (skill agents-pro): FAQ primeiro, fluxo fixo com guardrails,
/// nunca pede senha/código/CPF, handoff humano com protocolo após
/// 3 tentativas sem resolver ou a pedido. Simulado, sem IA paga conectada.
class BotAssistente extends StatefulWidget {
  const BotAssistente({super.key});
  @override
  State<BotAssistente> createState() => _BotAssistenteState();
}

class _BotAssistenteState extends State<BotAssistente> {
  final mensagens = <({bool bot, String texto})>[
    (
      bot: true,
      texto:
          'Oi! Sou o robozinho do Galaxy Pay 🤖 Respondo pelas perguntas frequentes primeiro. Nunca me manda senha, código, CPF ou número de cartão, tá?'
    ),
  ];
  final campo = TextEditingController();
  final rolagem = ScrollController();
  int semResolver = 0;
  bool aguardandoResolveu = false;
  String protocolo = '';

  @override
  void dispose() {
    campo.dispose();
    rolagem.dispose();
    super.dispose();
  }

  void _rolar() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (rolagem.hasClients) {
          rolagem.animateTo(rolagem.position.maxScrollExtent,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut);
        }
      });

  void _humano() {
    protocolo =
        'BOT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    setState(() {
      aguardandoResolveu = false;
      mensagens.add((
        bot: true,
        texto:
            'Beleza, te passo pra uma pessoa de verdade. Protocolo $protocolo. Quando o atendimento abrir com parceiro autorizado, a conversa continua daqui, sem tu repetir tudo.'
      ));
    });
    _rolar();
  }

  void enviar([String? pronta]) {
    final q = (pronta ?? campo.text).trim();
    if (q.isEmpty) return;
    campo.clear();
    final lower = q.toLowerCase();
    // Guardrail: segredo nunca entra nem fica guardado.
    final temSegredo = lower.contains('senha') ||
        lower.contains('código') ||
        lower.contains('codigo') ||
        RegExp(r'\d{4}[\s.-]?\d{4}').hasMatch(q) ||
        RegExp(r'\d{3}\.\d{3}\.\d{3}-\d{2}').hasMatch(q);
    String resposta;
    var resolve = true;
    final respostaDigital = SegurancaDigital.respostaBot(lower);
    final respostaDinheiro = SeuDinheiro.respostaBot(lower);
    final respostaModalidades = PixModalidades.respostaBot(lower);
    final respostaConhecer = ConhecerGalaxy.respostaBot(lower);
    final respostaSobre = SobreGalaxy.respostaBot(lower);
    final respostaProtecao = CentralProtecao.respostaBot(lower);
    final respostaCartao = CartaoDetalhe.respostaBot(lower);
    if (temSegredo) {
      resposta =
          'Para aí ✋ Nunca manda senha, código, CPF ou número de cartão pra ninguém, nem pra mim — isso é golpe. Apaguei da conversa e não guardei nada. Me conta só o problema, sem os números.';
    } else if (lower.contains('humano') ||
        lower.contains('pessoa') ||
        lower.contains('atendente')) {
      setState(() => mensagens.add((bot: false, texto: q)));
      _humano();
      return;
    } else if (lower.contains('aproxima') || lower.contains('nfc')) {
      resposta = ConteudoGalaxy.pixAproximacao +
          ' Testa em Início > Tudo num lugar só > Pix aproximação, '
              'com limite do teu jeito ligado à Órbita Segura.';
    } else if (respostaModalidades != null) {
      resposta = respostaModalidades;
    } else if (respostaDigital != null) {
      resposta = respostaDigital;
    } else if (respostaCartao != null) {
      resposta = respostaCartao;
    } else if (respostaProtecao != null) {
      resposta = respostaProtecao;
    } else if (respostaSobre != null) {
      resposta = respostaSobre;
    } else if (respostaConhecer != null) {
      resposta = respostaConhecer;
    } else if (respostaDinheiro != null) {
      resposta = respostaDinheiro;
    } else if (lower.contains('roubado') ||
        lower.contains('roubaram') ||
        lower.contains('furto') ||
        lower.contains('perdi o celular') ||
        lower.contains('celular perdido') ||
        lower.contains('apagar o celular') ||
        lower.contains('apagar à distância') ||
        lower.contains('apagar a distancia')) {
      resposta = ConteudoGalaxy.celularRoubadoResumo;
    } else if (lower.contains('órbita segura') ||
        lower.contains('orbita segura') ||
        lower.contains('fora de casa') ||
        lower.contains('wifi de confiança') ||
        lower.contains('wi-fi de confiança') ||
        lower.contains('wifi de confianca') ||
        lower.contains('wi-fi de confianca')) {
      resposta = ConteudoGalaxy.orbitaSeguraExplicacao;
    } else if (lower.contains('wi-fi') ||
        lower.contains('wifi') ||
        lower.contains('rede pública') ||
        lower.contains('rede publica')) {
      resposta = ConteudoGalaxy.wifiSeguro;
    } else if (lower.contains('notifica') ||
        lower.contains('alerta') ||
        lower.contains('avisos') ||
        lower.contains('aviso')) {
      resposta = ConteudoGalaxy.notificacoesExplicacao;
    } else if (lower.contains('seguro')) {
      resposta = ConteudoGalaxy.emBreveSeguros;
    } else if (lower.contains('invest')) {
      resposta = ConteudoGalaxy.emBreveInvestimentos;
    } else if (lower.contains('emprést') || lower.contains('emprest')) {
      resposta = ConteudoGalaxy.emBreveEmprestimo;
    } else if (lower.contains('baixar') ||
        lower.contains('apk') ||
        lower.contains('loja oficial') ||
        lower.contains('app falso') ||
        lower.contains('aplicativo falso') ||
        lower.contains('instalar')) {
      resposta = ConteudoGalaxy.baixarOficial;
    } else if (lower.contains('privacidade') ||
        lower.contains('meus dados') ||
        lower.contains('lgpd') ||
        lower.contains('apagar') ||
        lower.contains('excluir')) {
      resposta = PrivacidadeSeguranca.respostaBotPrivacidade;
    } else if (lower.contains('segurança') ||
        lower.contains('seguranca') ||
        lower.contains('golpe') ||
        lower.contains('fraude')) {
      resposta = PrivacidadeSeguranca.respostaBotSeguranca;
    } else if (lower.contains('virtual')) {
      resposta =
          'Cartão virtual: aba Cartão > “Criar cartão virtual” > liga “Ativar pra compras online”. Depois testa em “Fazer compra de teste” e confere no extrato.';
    } else if (lower.contains('físico') || lower.contains('fisico')) {
      resposta =
          'Cartão físico: aba Cartão > “Pedir cartão físico”. É pré-pago, sem anuidade e sem fatura. Acompanha a entrega por aqui.';
    } else if (lower.contains('bloque')) {
      resposta =
          'Bloquear é na aba Cartão: liga “Bloquear” no virtual ou no físico. Bloqueia na hora.';
    } else if (lower.contains('limite')) {
      resposta =
          'Limite: aba Cartão > “Aumentar limite”. Hoje teu limite diário é ${reais(conta.limiteDiario)}.';
    } else if (lower.contains('extrato') || lower.contains('saldo')) {
      resposta =
          'Teu saldo é ${reais(conta.saldoSimulado)}. Na aba Extrato tu filtra Entradas, Saídas, Cartão e Pix.';
    } else if (lower.contains('pix') || lower.contains('cobrar')) {
      resposta =
          'Cobrar no QR com gorjeta é o coração do Galaxy Pay. Nesta versão, $avisoDesenvolvimento.';
    } else if (lower.contains('biometria') ||
        lower.contains('digital') ||
        lower.contains('desbloqueio')) {
      resposta =
          'Desbloqueio: Início > “Desbloqueio do aparelho”. Escolhe biometria ou senha do telefone; a gente nunca coleta tua digital nem tua senha.';
    } else if (lower.contains('login') ||
        lower.contains('entrar') ||
        lower.contains('conta')) {
      resposta =
          'Login é CPF + tua senha. Ainda não tem conta? “Abrir minha conta grátis” leva poucos minutos, em etapas.';
    } else if (lower.contains('cep') || lower.contains('endere')) {
      resposta =
          'No cadastro, digita o CEP que rua, bairro e cidade preenchem sozinhos. Só falta número e complemento.';
    } else {
      resolve = false;
      resposta =
          'Hmm, essa eu não sei responder pela ajuda rápida. Tenta uma das opções aqui embaixo ou me explica de outro jeito.';
    }
    setState(() {
      mensagens.add((
        bot: false,
        texto: temSegredo ? '(mensagem removida por segurança)' : q
      ));
      mensagens.add((bot: true, texto: resposta));
      if (resolve) {
        aguardandoResolveu = true;
      } else {
        semResolver++;
        aguardandoResolveu = false;
      }
    });
    _rolar();
    if (!resolve && semResolver >= 3) {
      semResolver = 0;
      _humano();
    }
  }

  void _resolveu(bool sim) {
    setState(() {
      aguardandoResolveu = false;
      mensagens.add((bot: false, texto: sim ? 'Resolveu 👍' : 'Não resolveu'));
      if (sim) semResolver = 0;
    });
    if (sim) {
      setState(() => mensagens.add(
          (bot: true, texto: 'Boa! Qualquer coisa, tô aqui na tua órbita 🚀')));
      _rolar();
    } else {
      _humano();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 12, 8),
          child: Row(children: [
            const CircleAvatar(
              backgroundColor: superficie2,
              child: Icon(Icons.smart_toy_outlined, color: dourado),
            ),
            const SizedBox(width: 12),
            const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('Robozinho Galaxy Pay',
                      style: TextStyle(
                          color: texto,
                          fontWeight: FontWeight.bold,
                          fontSize: 17)),
                  Text('Ajuda rápida • nunca pede senha',
                      style: TextStyle(color: suave, fontSize: 13)),
                ])),
            IconButton(
              tooltip: 'Fechar robozinho',
              icon: const Icon(Icons.close, color: suave),
              onPressed: () => Navigator.pop(context),
            ),
          ]),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(children: [
            for (final pergunta in [
              'Como crio o cartão virtual?',
              'Como peço o cartão físico?',
              'Como bloqueio o cartão?',
              'Quais dados vocês guardam de mim? Privacidade',
              'Termos de segurança',
              'Celular roubado, e agora?',
              'O que é a Órbita Segura?',
              'Como escolho as notificações?',
              'Tem seguro ou investimento?',
              'Onde baixo o app oficial?',
              'Falsa central ligou pra mim',
              'Comprovante de Pix falso?',
              'Pix em dobro é verdade?',
              'Como monto minha reserva de emergência?',
              'Como gastar menos?',
              'Pix por aproximação, como funciona?',
              'Pix agendado e automático, como funciona?',
              'Tem conta pra empresa ou MEI?',
              'Quais são os canais de atendimento?',
              'Sobre a Galaxy Pay, quem criou?',
              'Central de Proteção Galaxy',
              'Roubaram meu celular',
              'Quero denunciar um golpe',
              'Como é a análise e o limite inicial?',
              'Galaxy Coin, como funciona?',
              'Quero falar com uma pessoa'
            ])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  label: Text(pergunta),
                  backgroundColor: superficie2,
                  labelStyle: const TextStyle(color: texto),
                  side: const BorderSide(color: CoresGalaxy.borda),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onPressed: () => enviar(pergunta),
                ),
              ),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            controller: rolagem,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            itemCount: mensagens.length,
            itemBuilder: (_, i) {
              final m = mensagens[i];
              return Align(
                alignment: m.bot ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.82),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: m.bot ? superficie2 : superficie,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(m.bot ? 4 : 20),
                      bottomRight: Radius.circular(m.bot ? 20 : 4),
                    ),
                    border:
                        Border.all(color: m.bot ? CoresGalaxy.borda : ciano),
                  ),
                  child: Text(m.texto,
                      style: TextStyle(
                          color: m.bot ? texto : ciano, height: 1.45)),
                ),
              );
            },
          ),
        ),
        if (aguardandoResolveu)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Row(children: [
              const Expanded(
                  child: Text('Resolveu teu problema?',
                      style: TextStyle(color: texto))),
              FilledButton(
                  onPressed: () => _resolveu(true), child: const Text('Sim')),
              const SizedBox(width: 8),
              OutlinedButton(
                  onPressed: () => _resolveu(false), child: const Text('Não')),
            ]),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
              16, 8, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
          child: Row(children: [
            Expanded(
                child: TextField(
              controller: campo,
              textInputAction: TextInputAction.send,
              decoration: const InputDecoration(
                  labelText: 'Escreve aqui',
                  hintText: 'Sem senha, sem documento'),
              onSubmitted: (_) => enviar(),
            )),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Enviar mensagem',
              onPressed: () => enviar(),
              style: IconButton.styleFrom(
                  backgroundColor: dourado,
                  foregroundColor: fundo,
                  minimumSize: const Size(56, 56)),
              icon: const Icon(Icons.send),
            ),
          ]),
        ),
      ]),
    );
  }
}

class PerfilTab extends StatelessWidget {
  const PerfilTab({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        const Text('Perfil',
            style: TextStyle(
                fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 24),
        Row(children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: superficie2,
            child: Text(
              conta.nome.isEmpty ? 'G' : conta.nome.trim()[0].toUpperCase(),
              style: const TextStyle(
                  color: dourado, fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(conta.nome.isEmpty ? 'Viajante' : conta.nome,
                    style: const TextStyle(
                        color: texto,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                Text(
                    conta.usuario.isEmpty
                        ? 'Conta de teste'
                        : '@${conta.usuario}',
                    style: const TextStyle(color: suave)),
              ])),
        ]),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
              color: superficie, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.badge_outlined, color: ciano),
              title: const Text('Dados da conta',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  'Telefone ${mascararTelefone(conta.celular)} • E-mail ${mascararEmail(conta.email)}',
                  style: const TextStyle(color: suave, height: 1.4)),
              trailing: const Icon(Icons.chevron_right, color: suave),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const DadosContaPage())),
            ),
            const Divider(color: CoresGalaxy.borda, height: 1),
            ListTile(
              leading: const Icon(Icons.lock_outline, color: ciano),
              title: const Text('Trocar senha',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: const Text('Senha atual + nova senha',
                  style: TextStyle(color: suave)),
              trailing: const Icon(Icons.chevron_right, color: suave),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const TrocarSenhaPage())),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
              color: superficie, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.home_outlined, color: ciano),
              title: const Text('Endereço do teste',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  conta.endereco.isEmpty
                      ? 'Não informado neste teste'
                      : conta.endereco,
                  style: const TextStyle(color: suave, height: 1.4)),
            ),
            const Divider(color: CoresGalaxy.borda, height: 1),
            ListTile(
              leading: const Icon(Icons.credit_card_outlined, color: ciano),
              title: const Text('Cartão',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  '${conta.estiloCartao} • ${conta.cartaoBloqueado ? 'bloqueado' : 'desbloqueado'}',
                  style: const TextStyle(color: suave)),
            ),
            const Divider(color: CoresGalaxy.borda, height: 1),
            const ListTile(
              leading: Icon(Icons.shield_outlined, color: ciano),
              title: Text('Segurança do teste',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  'Dados de teste, só na memória do aparelho. Fechou o app, a conta de teste some.',
                  style: TextStyle(color: suave, height: 1.4)),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(Rotas.openFinance),
          icon: const Icon(Icons.account_balance_outlined),
          label: const Text('Ligar outro banco (Open Finance)'),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () {
            conta.nome = '';
            conta.usuario = '';
            conta.senhaHash = '';
            conta.endereco = '';
            conta.cartaoBloqueado = false;
            Navigator.of(context).pushReplacementNamed(Rotas.login);
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sair da conta de teste'),
        ),
      ],
    );
  }
}

/// Open Finance SIMULADO (open-banking): explicação + consentimento claro.
/// Sem senha de banco, sem dado real, revogável. A ligação de verdade
/// depende de instituição parceira autorizada — ainda não existe.
class OpenFinancePage extends StatefulWidget {
  const OpenFinancePage({super.key});
  @override
  State<OpenFinancePage> createState() => _OpenFinancePageState();
}

class _OpenFinancePageState extends State<OpenFinancePage> {
  String banco = '';
  bool consentiu = false;
  bool autorizado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: fundo,
        title: const Text('Open Finance'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            const Text('Ligar outro banco',
                style: TextStyle(
                    fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
            const SizedBox(height: 8),
            const Text(
              'No Open Finance de verdade, você autoriza um banco a compartilhar '
              'dados com outro, sem passar sua senha pra ninguém: a confirmação '
              'acontece no app do seu próprio banco.',
              style: TextStyle(color: suave, fontSize: 16, height: 1.45),
            ),
            const SizedBox(height: 24),
            const Text('Como seria, passo a passo',
                style: TextStyle(
                    color: texto, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            _passo('1',
                'Você escolhe o banco e o que compartilhar: só saldo e extrato, por 12 meses.'),
            _passo('2',
                'Você confirma no app do seu banco, com a segurança dele. Nunca pedimos sua senha aqui.'),
            _passo('3',
                'Você pode revogar quando quiser, na hora, sem multa e sem burocracia.'),
            const SizedBox(height: 24),
            if (!autorizado) ...[
              const Text('Banco de exemplo',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final b in ['Banco Exemplo A', 'Banco Exemplo B'])
                  ChoiceChip(
                    label: Text(b),
                    selected: banco == b,
                    selectedColor: dourado,
                    backgroundColor: superficie,
                    side: const BorderSide(color: CoresGalaxy.borda),
                    labelStyle: TextStyle(
                        color: banco == b ? fundo : texto,
                        fontWeight: FontWeight.w600),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    onSelected: (_) => setState(() => banco = b),
                  ),
              ]),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: consentiu,
                activeColor: dourado,
                checkColor: fundo,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'Autorizo compartilhar só saldo e extrato por 12 meses (simulação). Posso revogar quando quiser.',
                  style: TextStyle(color: texto, height: 1.4),
                ),
                onChanged: (v) => setState(() => consentiu = v ?? false),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: (consentiu && banco.isNotEmpty)
                    ? () => setState(() => autorizado = true)
                    : null,
                child: const Text('Autorizar'),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: superficie,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: dourado)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.check_circle, color: dourado, size: 26),
                        SizedBox(width: 12),
                        Expanded(
                            child: Text('Consentimento ativo',
                                style: TextStyle(
                                    color: texto,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17))),
                      ]),
                      const SizedBox(height: 10),
                      Text(
                        '$banco • só saldo e extrato • 12 meses. Nenhum dado real foi acessado: é só a tela de teste.',
                        style: const TextStyle(color: suave, height: 1.45),
                      ),
                    ]),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  autorizado = false;
                  consentiu = false;
                  banco = '';
                }),
                icon: const Icon(Icons.block_outlined),
                label: const Text('Revogar agora'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _passo(String numero, String textoPasso) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: superficie2,
            child: Text(numero,
                style: const TextStyle(
                    color: dourado, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text(textoPasso,
                  style: const TextStyle(color: suave, height: 1.45))),
        ]),
      );
}
