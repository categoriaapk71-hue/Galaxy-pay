import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Tokens Galaxy Pay (visual-design-foundations: grade 8pt, escala tipográfica)
const fundo = Color(0xFF050914);
const superficie = Color(0xFF0D1730);
const superficie2 = Color(0xFF12203F);
const ciano = Color(0xFF22D3EE);
const dourado = Color(0xFFF5B544);
const texto = Color(0xFFE8F2FF);
const suave = Color(0xFFB7CBE8);
const erroCor = Color(0xFFFFB4AB);
// Cadastro (tela inicial galaxy-pay-app-base): fundo lilás + hero escuro
const lilas = Color(0xFFE4E8FB);
const tinta = Color(0xFF141A33);
const suaveClaro = Color(0xFF4A5578);
const azulBotao = Color(0xFF2F5CFF);

bool senhaValida(String s) =>
    s.length >= 8 &&
    RegExp(r'[A-Za-z]').hasMatch(s) &&
    RegExp(r'[0-9]').hasMatch(s) &&
    RegExp(r'[^A-Za-z0-9]').hasMatch(s);

bool cepValido(String s) => s.replaceAll(RegExp(r'\D'), '').length == 8;

String formatarCpf(String digitos) {
  final d = digitos.replaceAll(RegExp(r'\D'), '');
  final b = StringBuffer();
  for (var i = 0; i < d.length && i < 11; i++) {
    if (i == 3 || i == 6) b.write('.');
    if (i == 9) b.write('-');
    b.write(d[i]);
  }
  return b.toString();
}

bool cpfValido(String s) {
  final d = s.replaceAll(RegExp(r'\D'), '');
  if (d.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(d)) return false;
  int dv(int ate) {
    var soma = 0;
    for (var i = 0; i < ate; i++) {
      soma += int.parse(d[i]) * (ate + 1 - i);
    }
    final resto = soma % 11;
    return resto < 2 ? 0 : 11 - resto;
  }

  return dv(9) == int.parse(d[9]) && dv(10) == int.parse(d[10]);
}

// CPF fictício só pra testar a tela; nunca usar CPF de verdade no protótipo.
String gerarCpfTeste() {
  final r = Random();
  String base;
  do {
    base = List.generate(9, (_) => r.nextInt(10)).join();
  } while (RegExp(r'^(\d)\1{8}$').hasMatch(base));
  int dv(String digitos) {
    var soma = 0;
    for (var i = 0; i < digitos.length; i++) {
      soma += int.parse(digitos[i]) * (digitos.length + 1 - i);
    }
    final resto = soma % 11;
    return resto < 2 ? 0 : 11 - resto;
  }

  final comDv1 = '$base${dv(base)}';
  return formatarCpf('$comDv1${dv(comDv1)}');
}

String hashSimples(String s) {
  var h = 5381;
  for (final c in s.codeUnits) {
    h = ((h * 33) ^ c) & 0x7fffffff;
  }
  return h.toRadixString(16);
}

class Conta {
  String nome = '';
  String usuario = '';
  String senhaHash = '';
  String endereco = '';
  String cpfTeste = '';
  String profissao = '';
  String estiloCartao = 'Órbita';
  bool cartaoBloqueado = false;
}

final conta = Conta();

void main() => runApp(const GalaxyPayApp());

class GalaxyPayApp extends StatelessWidget {
  const GalaxyPayApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galaxy Pay',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: fundo,
        colorScheme: const ColorScheme.dark(
          primary: ciano,
          secondary: dourado,
          surface: superficie,
          onSurface: texto,
          error: erroCor,
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.bold,
              color: texto),
          titleLarge: TextStyle(
              fontSize: 22,
              height: 1.25,
              fontWeight: FontWeight.bold,
              color: texto),
          titleMedium: TextStyle(
              fontSize: 17,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: texto),
          bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: texto),
          bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: suave),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: superficie,
          labelStyle: const TextStyle(color: suave),
          hintStyle: const TextStyle(color: Color(0xFF8FA8CC)),
          helperStyle: const TextStyle(color: suave),
          errorStyle: const TextStyle(color: erroCor, fontSize: 14),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF24365E))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF24365E))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: ciano, width: 2)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: erroCor)),
          focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: erroCor, width: 2)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: dourado,
            foregroundColor: fundo,
            minimumSize: const Size.fromHeight(56),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ciano,
            minimumSize: const Size.fromHeight(56),
            side: const BorderSide(color: ciano),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: superficie,
          indicatorColor: superficie2,
          labelTextStyle: WidgetStateProperty.all(
              const TextStyle(fontSize: 13, color: texto)),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

// Assinatura orbital leve: anel dourado + planeta ciano, sem animação.
class Orbita extends StatelessWidget {
  const Orbita({super.key, this.tamanho = 72});
  final double tamanho;
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Logo Galaxy Pay, anel orbital dourado',
        child: SizedBox(
            width: tamanho,
            height: tamanho,
            child: CustomPaint(painter: _OrbitaPainter())),
      );
}

class _OrbitaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(centro, size.width * 0.16, Paint()..color = dourado);
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(-0.42);
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.96,
          height: size.height * 0.38),
      Paint()
        ..color = ciano
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(Offset(size.width * 0.46, 0), size.width * 0.07,
        Paint()..color = ciano);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget aviso() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1E05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dourado),
      ),
      child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline, color: dourado, size: 22),
        SizedBox(width: 12),
        Expanded(
            child: Text(
          'Protótipo de teste, tudo simulado e sem dinheiro real. Use dados fictícios — não digite CPF nem senha de verdade. Nada é cobrado e nada sai do seu celular.',
          style:
              TextStyle(color: Color(0xFFFFD98A), height: 1.45, fontSize: 14),
        )),
      ]),
    );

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
    hintStyle: const TextStyle(color: Color(0xFF8A94B8)),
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
      this.claro = false});
  final TextEditingController controller;
  final String label;
  final String? helper;
  final List<String>? autofill;
  final ValueChanged<String>? onChanged;
  final bool claro;
  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool mostrar = false;
  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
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
  final usuario = TextEditingController();
  final senha = TextEditingController();
  String? erro;
  bool entrando = false;

  Future<void> entrar() async {
    FocusScope.of(context).unfocus();
    if (usuario.text.trim().length < 3) {
      setState(
          () => erro = 'Digite um usuário fictício com pelo menos 3 letras.');
      return;
    }
    if (!senhaValida(senha.text)) {
      setState(() => erro =
          'Senha de teste: mínimo 8 caracteres, com letra, número e símbolo. Ex.: teste123!');
      return;
    }
    if (conta.usuario.isNotEmpty &&
        (conta.usuario != usuario.text.trim() ||
            conta.senhaHash != hashSimples(senha.text))) {
      setState(() => erro =
          'Usuário ou senha não conferem com a conta criada neste teste.');
      return;
    }
    setState(() {
      entrando = true;
      erro = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    if (conta.usuario.isEmpty) {
      conta.usuario = usuario.text.trim();
      conta.senhaHash = hashSimples(senha.text);
    }
    if (conta.nome.isEmpty) conta.nome = usuario.text.trim();
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const ShellPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            const SizedBox(height: 16),
            cabecalho('Que bom te ver',
                subtitulo:
                    'Entra com tua conta de teste. Teu dinheiro, tua órbita.'),
            const SizedBox(height: 24),
            aviso(),
            const SizedBox(height: 32),
            TextField(
              controller: usuario,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Usuário (fictício)',
                hintText: 'ex.: kleyson.teste',
                prefixIcon: Icon(Icons.person_outline, color: suave),
              ),
            ),
            const SizedBox(height: 16),
            CampoSenha(
                controller: senha, label: 'Senha de teste', autofill: null),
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
                child: Text('Ainda não tem conta de teste?',
                    style: TextStyle(color: suave))),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CadastroPage())),
              child: const Text('Criar conta de teste'),
            ),
            const SizedBox(height: 24),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.shield_outlined, color: suave, size: 18),
              SizedBox(width: 8),
              Flexible(
                  child: Text('Sem cobrança, sem Pix, sem dinheiro real.',
                      style: TextStyle(color: suave, fontSize: 13))),
            ]),
          ],
        ),
      ),
    );
  }
}

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});
  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  int etapa = 0;
  final nome = TextEditingController();
  final usuario = TextEditingController();
  final cpf = TextEditingController();
  final senha = TextEditingController();
  final cep = TextEditingController();
  final numero = TextEditingController();
  final complemento = TextEditingController();
  final indicacao = TextEditingController();
  String profissao = '';
  String enderecoBuscado = '';
  String? erro;
  bool buscando = false;

  static const titulos = [
    'Quem é você',
    'Crie sua senha',
    'Onde você mora?',
    'Seu perfil',
    'Cartão e resumo',
  ];
  static const subtitulos = [
    'Nome, usuário e CPF de teste. Nada sai do celular.',
    'Senha fictícia, só pra testar o login depois.',
    'Digite o CEP e o endereço preenche sozinho. Só falta número e complemento.',
    'Conta pra gente como você trabalha. Indicação é opcional.',
    'Escolhe o estilo, confere tudo e entra.',
  ];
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
    setState(() {
      buscando = true;
      erro = null;
    });
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      final req = await client
          .getUrl(Uri.parse('https://viacep.com.br/ws/$digitos/json/'));
      final resp = await req.close().timeout(const Duration(seconds: 8));
      final body = await resp.transform(utf8.decoder).join();
      client.close();
      if (!mounted) return;
      final dados = jsonDecode(body) as Map<String, dynamic>;
      if (dados['erro'] != null) {
        setState(() {
          erro = 'CEP não encontrado. Confere os números e tenta de novo.';
          enderecoBuscado = '';
        });
      } else {
        final partes = [dados['logradouro'], dados['bairro']]
            .where((e) => e != null && '$e'.trim().isNotEmpty)
            .join(', ');
        final cidade = '${dados['localidade'] ?? ''}/${dados['uf'] ?? ''}';
        setState(() =>
            enderecoBuscado = partes.isEmpty ? cidade : '$partes — $cidade');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        erro =
            'Não deu pra buscar o CEP agora (internet?). Toca em buscar de novo ou continua com endereço a confirmar.';
        enderecoBuscado = 'Endereço a confirmar';
      });
    } finally {
      if (mounted) setState(() => buscando = false);
    }
  }

  void continuar() {
    FocusScope.of(context).unfocus();
    setState(() => erro = null);
    if (etapa == 0) {
      if (nome.text.trim().split(RegExp(r'\s+')).length < 2 ||
          nome.text.trim().length < 5) {
        setState(() => erro = 'Preenche nome e sobrenome fictícios.');
        return;
      }
      if (usuario.text.trim().length < 3) {
        setState(() => erro =
            'Escolhe um usuário fictício com pelo menos 3 letras, só minúsculas.');
        return;
      }
      if (!cpfValido(cpf.text)) {
        setState(() => erro =
            'CPF de teste inválido. Toca em “Gerar CPF de teste” que a gente cria um fictício pra você.');
        return;
      }
      setState(() => etapa = 1);
    } else if (etapa == 1) {
      if (!senhaValida(senha.text)) {
        setState(() =>
            erro = 'Senha: mínimo 8 caracteres, com letra, número e símbolo.');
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
      if (profissao.isEmpty) {
        setState(() => erro = 'Escolhe como você trabalha pra continuar.');
        return;
      }
      setState(() => etapa = 4);
    } else {
      conta.nome = nome.text.trim();
      conta.usuario = usuario.text.trim();
      conta.cpfTeste = cpf.text.replaceAll(RegExp(r'\D'), '');
      conta.profissao = profissao;
      conta.senhaHash = hashSimples(senha.text);
      conta.endereco =
          '$enderecoBuscado, nº ${numero.text.trim()} ${complemento.text.trim()}'
              .trim();
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ShellPage()));
    }
  }

  void voltar() {
    if (etapa > 0) {
      setState(() {
        etapa--;
        erro = null;
      });
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginPage()));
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
          'Este é um protótipo de teste, tudo simulado e sem dinheiro real. '
          'Use dados fictícios: toque em “Gerar CPF de teste”, crie uma senha de teste e nunca digite CPF ou senha de verdade. '
          'Nada é cobrado, não tem Pix real e nada sai do seu celular.',
          style: TextStyle(color: suaveClaro, height: 1.45),
        ),
        actions: [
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
    return Scaffold(
      backgroundColor: lilas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (etapa == 0) ...[
              _heroCadastro(),
              const SizedBox(height: 16),
              _bannerPrototipo(),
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
                const Text.rich(TextSpan(children: [
                  TextSpan(
                      text: 'Galaxy',
                      style: TextStyle(
                          color: tinta,
                          fontWeight: FontWeight.w800,
                          fontSize: 19)),
                  TextSpan(
                      text: ' Pay',
                      style: TextStyle(
                          color: Color(0xFF0E7FD8),
                          fontWeight: FontWeight.w800,
                          fontSize: 19)),
                ])),
                const Spacer(),
                _botaoAjuda(claro: true),
              ]),
            const SizedBox(height: 20),
            _progresso(),
            const SizedBox(height: 8),
            Text(
              'Etapa ${etapa + 1} de 5 — ${titulos[etapa]}',
              style: const TextStyle(
                  color: tinta, fontWeight: FontWeight.w800, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(subtitulos[etapa],
                style: const TextStyle(
                    color: suaveClaro, fontSize: 15, height: 1.4)),
            const SizedBox(height: 20),
            if (etapa == 0) ...[
              TextField(
                controller: nome,
                style: const TextStyle(color: tinta, fontSize: 16),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _decClaro('Nome completo',
                    hint: 'Ex.: Maria da Silva (fictício)',
                    icon: Icons.badge_outlined),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: usuario,
                style: const TextStyle(color: tinta, fontSize: 16),
                textInputAction: TextInputAction.next,
                inputFormatters: [_MinusculasFormatter()],
                decoration: _decClaro('Usuário',
                    hint: 'ex.: maria.teste',
                    helper: 'Só letras minúsculas, números, ponto e underline.',
                    icon: Icons.alternate_email),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: cpf,
                style: const TextStyle(color: tinta, fontSize: 16),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [_CpfFormatter()],
                decoration: _decClaro('CPF (de teste)',
                    hint: '000.000.000-00',
                    helper: 'Não digite seu CPF de verdade neste protótipo.',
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
            ],
            if (etapa == 1) ...[
              _bannerPrototipo(),
              const SizedBox(height: 20),
              CampoSenha(
                controller: senha,
                label: 'Crie uma senha de teste',
                claro: true,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              regraSenha('Pelo menos 8 caracteres', s.length >= 8),
              regraSenha(
                  'Uma letra e um número',
                  RegExp(r'[A-Za-z]').hasMatch(s) &&
                      RegExp(r'[0-9]').hasMatch(s)),
              regraSenha('Um símbolo, tipo ! ou @',
                  RegExp(r'[^A-Za-z0-9]').hasMatch(s)),
            ],
            if (etapa == 2) ...[
              TextField(
                controller: cep,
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
                const Row(children: [
                  SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 3, color: azulBotao)),
                  SizedBox(width: 12),
                  Expanded(
                      child: Text('Buscando endereço…',
                          style: TextStyle(color: suaveClaro))),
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
                      border: Border.all(color: const Color(0xFFC9D2F2))),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.home_outlined,
                            color: azulBotao, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              const Text('Endereço encontrado',
                                  style: TextStyle(
                                      color: suaveClaro, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(enderecoBuscado,
                                  style: const TextStyle(
                                      color: tinta, fontSize: 16, height: 1.4)),
                            ])),
                      ]),
                ),
                const SizedBox(height: 16),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      child: TextField(
                    controller: numero,
                    style: const TextStyle(color: tinta, fontSize: 16),
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    decoration: _decClaro('Número *'),
                  )),
                  const SizedBox(width: 14),
                  Expanded(
                      child: TextField(
                    controller: complemento,
                    style: const TextStyle(color: tinta, fontSize: 16),
                    textInputAction: TextInputAction.done,
                    decoration: _decClaro('Complemento'),
                  )),
                ]),
                const SizedBox(height: 8),
                const Text('* Só o número é obrigatório.',
                    style: TextStyle(color: suaveClaro, fontSize: 13)),
              ],
            ],
            if (etapa == 3) ...[
              const Text('Como você trabalha?',
                  style: TextStyle(
                      color: tinta, fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final p in profissoes)
                  ChoiceChip(
                    label: Text(p),
                    selected: profissao == p,
                    selectedColor: azulBotao,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFC9D2F2)),
                    labelStyle: TextStyle(
                        color: profissao == p ? Colors.white : tinta,
                        fontWeight: FontWeight.w600),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    onSelected: (_) => setState(() => profissao = p),
                  ),
              ]),
              const SizedBox(height: 20),
              TextField(
                controller: indicacao,
                style: const TextStyle(color: tinta, fontSize: 16),
                textInputAction: TextInputAction.done,
                inputFormatters: [_MinusculasFormatter()],
                decoration: _decClaro('Código de indicação (opcional)',
                    hint: 'ex.: amigo.teste', icon: Icons.group_outlined),
              ),
            ],
            if (etapa == 4) ...[
              for (final estilo in ['Nebulosa', 'Eclipse', 'Órbita']) ...[
                _CartaoVisual(
                    estilo: estilo,
                    nome: nome.text,
                    selecionado: conta.estiloCartao == estilo,
                    compacto: true,
                    onTap: () => setState(() => conta.estiloCartao = estilo)),
                const SizedBox(height: 14),
              ],
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFC9D2F2))),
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
                      _linhaResumo(Icons.alternate_email,
                          usuario.text.isEmpty ? '—' : usuario.text),
                      _linhaResumo(Icons.credit_card_outlined,
                          'CPF de teste •••.•••.•••-${cpf.text.replaceAll(RegExp(r'\D'), '').length == 11 ? cpf.text.replaceAll(RegExp(r'\D'), '').substring(9) : '--'}'),
                      _linhaResumo(Icons.work_outline,
                          profissao.isEmpty ? '—' : profissao),
                      _linhaResumo(
                          Icons.home_outlined,
                          '$enderecoBuscado, nº ${numero.text} ${complemento.text}'
                              .trim()),
                      _linhaResumo(Icons.credit_card_outlined,
                          'Cartão ${conta.estiloCartao} (simulado)'),
                    ]),
              ),
            ],
            if (erro != null) ...[
              const SizedBox(height: 16),
              _erroClaro(erro!)
            ],
            const SizedBox(height: 24),
            _botaoGradiente(etapa == 4 ? 'Finalizar e entrar' : 'Continuar',
                buscando ? null : continuar),
            if (etapa > 0) ...[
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
              'Protótipo simulado — sem cobrança, sem Pix real, sem dinheiro de verdade.',
              textAlign: TextAlign.center,
              style: TextStyle(color: suaveClaro, fontSize: 13, height: 1.4),
            )),
          ],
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
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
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
                const Flexible(
                    child: Text.rich(TextSpan(children: [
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
                ]))),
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
                _chipHero(Icons.pix, 'Pix sem taxa'),
                _chipHero(Icons.qr_code_2, 'QR com gorjeta'),
                _chipHero(Icons.credit_card_outlined, 'Cartão sem anuidade'),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _chipHero(IconData icone, String rotulo) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icone, size: 16, color: const Color(0xFFFFC24B)),
          const SizedBox(width: 6),
          Text(rotulo,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _bannerPrototipo() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0B3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF5B544)),
        ),
        child:
            const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFF7A4D00), size: 22),
          SizedBox(width: 10),
          Expanded(
              child: Text(
            'Protótipo de teste, tudo simulado: use dados fictícios. Não digite CPF nem senha de verdade — nada é cobrado e nada sai do seu celular.',
            style: TextStyle(
                color: Color(0xFF5C3D00),
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w600),
          )),
        ]),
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
                    colors: [Color(0xFF2F5CFF), Color(0xFF0E7FD8)]),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const SizedBox(
                height: 48,
                child: Center(
                    child: Text(
                  'Criar conta grátis',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15),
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
        label: 'Progresso do cadastro, etapa ${etapa + 1} de 5',
        child: Row(children: [
          for (var i = 0; i < 5; i++) ...[
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: i <= etapa
                      ? const LinearGradient(
                          colors: [Color(0xFF2F5CFF), Color(0xFF0E7FD8)])
                      : null,
                  color: i <= etapa ? null : const Color(0xFFC9D2F2),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            if (i < 4) const SizedBox(width: 6),
          ],
        ]),
      );

  Widget _botaoGradiente(String rotulo, VoidCallback? onPressed) => Opacity(
        opacity: onPressed == null ? 0.55 : 1,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF2F5CFF), Color(0xFF0E7FD8)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 56,
                child: Center(
                    child: Text(
                  rotulo,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800),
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
            color: selecionado ? dourado : const Color(0xFF24365E),
            width: selecionado ? 2.5 : 1),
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
            const SizedBox(height: 16),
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
                    const Text('•••• 0000 • cartão simulado',
                        style: TextStyle(color: texto)),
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
          label: 'Cartão $estilo simulado${bloqueado ? ', bloqueado' : ''}',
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
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int aba = 0;
  @override
  Widget build(BuildContext context) {
    final paginas = [
      InicioTab(irPara: (i) => setState(() => aba = i)),
      CartaoTab(
          key: ValueKey(conta.estiloCartao + conta.cartaoBloqueado.toString())),
      const AjudaTab(),
      PerfilTab(
          key: ValueKey(conta.nome +
              conta.estiloCartao +
              conta.cartaoBloqueado.toString())),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: aba, children: paginas)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: aba,
        onDestinationSelected: (i) => setState(() => aba = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: dourado),
              label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.credit_card_outlined),
              selectedIcon: Icon(Icons.credit_card, color: dourado),
              label: 'Cartão'),
          NavigationDestination(
              icon: Icon(Icons.help_outline),
              selectedIcon: Icon(Icons.help, color: dourado),
              label: 'Ajuda'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: dourado),
              label: 'Perfil'),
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
  bool mostrarSaldo = true;
  @override
  Widget build(BuildContext context) {
    final primeiroNome =
        conta.nome.isEmpty ? 'viajante' : conta.nome.split(' ').first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        Row(children: [
          const Orbita(tamanho: 44),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Olá, $primeiroNome',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: texto)),
                const Text('Teu dinheiro, tua órbita.',
                    style: TextStyle(color: suave)),
              ])),
          IconButton(
            tooltip: 'Ajuda',
            icon: const Icon(Icons.help_outline, color: ciano, size: 28),
            onPressed: () => widget.irPara(2),
          ),
        ]),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: superficie,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF24365E))),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(
                  child: Text('Saldo simulado',
                      style: TextStyle(color: suave, fontSize: 15))),
              IconButton(
                tooltip: mostrarSaldo ? 'Ocultar saldo' : 'Mostrar saldo',
                icon: Icon(
                    mostrarSaldo
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: ciano),
                onPressed: () => setState(() => mostrarSaldo = !mostrarSaldo),
              ),
            ]),
            Semantics(
              label: mostrarSaldo
                  ? 'Saldo simulado de mil reais fictícios'
                  : 'Saldo oculto',
              child: Text(mostrarSaldo ? 'R\$ 1.000,00' : 'R\$ ••••••',
                  style: const TextStyle(
                      fontSize: 36,
                      height: 1.1,
                      fontWeight: FontWeight.bold,
                      color: texto)),
            ),
            const SizedBox(height: 8),
            const Text('Valor fictício, só pra testar a tela. Nada é cobrado.',
                style: TextStyle(color: suave, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 24),
        const Text('Atalhos',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        Row(children: [
          _atalho(
              Icons.credit_card_outlined, 'Meu cartão', () => widget.irPara(1)),
          const SizedBox(width: 12),
          _atalho(Icons.help_outline, 'Ajuda', () => widget.irPara(2)),
          const SizedBox(width: 12),
          _atalho(Icons.person_outline, 'Perfil', () => widget.irPara(3)),
        ]),
        const SizedBox(height: 24),
        _CartaoVisual(
            estilo: conta.estiloCartao,
            nome: conta.nome,
            bloqueado: conta.cartaoBloqueado),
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
              border: Border.all(color: const Color(0xFF24365E))),
          child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.favorite_outline, color: dourado, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                      child: Text('Saúde financeira (simulada)',
                          style: TextStyle(
                              color: texto,
                              fontWeight: FontWeight.bold,
                              fontSize: 16))),
                ]),
                SizedBox(height: 8),
                Text(
                    'Sem gastos neste teste. Quando a conta for real, aqui você acompanha pra onde o dinheiro vai, sem letra miúda.',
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
        const Text('Movimentos',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: superficie, borderRadius: BorderRadius.circular(20)),
          child: const Column(children: [
            Icon(Icons.receipt_long_outlined, color: suave, size: 36),
            SizedBox(height: 12),
            Text('Nenhum movimento ainda',
                style: TextStyle(
                    color: texto, fontWeight: FontWeight.w600, fontSize: 16)),
            SizedBox(height: 6),
            Text(
                'Neste protótipo não entra nem sai dinheiro. Quando houver parceira e conta real, o extrato aparece aqui.',
                textAlign: TextAlign.center,
                style: TextStyle(color: suave, height: 1.45)),
          ]),
        ),
      ],
    );
  }

  Widget _atalho(IconData icone, String rotulo, VoidCallback onTap) => Expanded(
        child: Semantics(
          button: true,
          label: rotulo,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              constraints: const BoxConstraints(minHeight: 88),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: superficie,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF24365E))),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icone, color: dourado, size: 28),
                    const SizedBox(height: 8),
                    Text(rotulo,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: texto,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ]),
            ),
          ),
        ),
      );
}

class CartaoTab extends StatefulWidget {
  const CartaoTab({super.key});
  @override
  State<CartaoTab> createState() => _CartaoTabState();
}

class _CartaoTabState extends State<CartaoTab> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        const Text('Meu cartão',
            style: TextStyle(
                fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 8),
        const Text('Pré-pago simulado, sem fatura e sem cobrança.',
            style: TextStyle(color: suave, fontSize: 16, height: 1.4)),
        const SizedBox(height: 24),
        _CartaoVisual(
            estilo: conta.estiloCartao,
            nome: conta.nome,
            bloqueado: conta.cartaoBloqueado),
        const SizedBox(height: 24),
        const Text('Estilo do cartão',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final estilo in ['Nebulosa', 'Eclipse', 'Órbita'])
            ChoiceChip(
              label: Text(estilo),
              selected: conta.estiloCartao == estilo,
              selectedColor: dourado,
              labelStyle: TextStyle(
                  color: conta.estiloCartao == estilo ? fundo : texto,
                  fontWeight: FontWeight.w600),
              backgroundColor: superficie,
              side: const BorderSide(color: Color(0xFF24365E)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              onSelected: (_) => setState(() => conta.estiloCartao = estilo),
            ),
        ]),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
              color: superficie, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            SwitchListTile(
              value: conta.cartaoBloqueado,
              activeColor: dourado,
              title: const Text('Bloquear cartão',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  conta.cartaoBloqueado
                      ? 'Bloqueado neste teste.'
                      : 'Desbloqueado neste teste.',
                  style: const TextStyle(color: suave)),
              secondary: Icon(
                  conta.cartaoBloqueado ? Icons.lock : Icons.lock_open_outlined,
                  color: ciano),
              onChanged: (v) => setState(() => conta.cartaoBloqueado = v),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            const ListTile(
              leading: Icon(Icons.speed_outlined, color: ciano),
              title: Text('Limite diário simulado',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text('R\$ 10.000,00 fictícios',
                  style: TextStyle(color: suave)),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            const ListTile(
              leading: Icon(Icons.visibility_off_outlined, color: ciano),
              title: Text('Número do cartão',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text('•••• 0000 — nunca mostre número de verdade',
                  style: TextStyle(color: suave)),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        aviso(),
      ],
    );
  }
}

class AjudaTab extends StatefulWidget {
  const AjudaTab({super.key});
  @override
  State<AjudaTab> createState() => _AjudaTabState();
}

class _AjudaTabState extends State<AjudaTab> {
  final mensagens = <({bool bot, String texto})>[
    (
      bot: true,
      texto:
          'Oi! Sou o bot de teste do Galaxy Pay. Pergunta aí, sem mandar senha nem documento.'
    ),
  ];
  final campo = TextEditingController();
  final rolagem = ScrollController();

  void enviar([String? pronta]) {
    final q = (pronta ?? campo.text).trim();
    if (q.isEmpty) return;
    campo.clear();
    final lower = q.toLowerCase();
    String resposta;
    if (lower.contains('senha') ||
        lower.contains('código') ||
        lower.contains('codigo')) {
      resposta =
          'Nunca passe senha ou código pra ninguém, nem pra mim. Neste teste, use só senha fictícia.';
    } else if (lower.contains('saldo') ||
        lower.contains('dinheiro') ||
        lower.contains('cobrar') ||
        lower.contains('pix')) {
      resposta =
          'O saldo é simulado, não é dinheiro de verdade, nada é cobrado e não tem Pix neste protótipo.';
    } else if (lower.contains('cep') || lower.contains('endere')) {
      resposta =
          'No cadastro, digite o CEP que rua, bairro e cidade preenchem sozinhos. Só falta número e complemento.';
    } else if (lower.contains('cartão') ||
        lower.contains('cartao') ||
        lower.contains('bloquear')) {
      resposta =
          'Na aba Cartão você troca o estilo (Nebulosa, Eclipse, Órbita) e testa bloquear/desbloquear.';
    } else if (lower.contains('humano') ||
        lower.contains('pessoa') ||
        lower.contains('atendente')) {
      resposta =
          'Neste teste ainda não tem atendimento humano. Quando tiver, vai ser por aqui, com protocolo.';
    } else {
      resposta =
          'Anotado! Se travar em alguma tela, me conta onde foi que a gente corrige.';
    }
    setState(() {
      mensagens.add((bot: false, texto: q));
      mensagens.add((bot: true, texto: resposta));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (rolagem.hasClients) {
        rolagem.animateTo(rolagem.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Ajuda',
                style: TextStyle(
                    fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
            SizedBox(height: 8),
            Text('Resposta rápida, sem pedir senha nem documento.',
                style: TextStyle(color: suave, fontSize: 16)),
          ]),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(children: [
          for (final pergunta in [
            'O saldo é de verdade?',
            'Como funciona o CEP?',
            'Como bloqueio o cartão?',
            'Quero falar com uma pessoa'
          ])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(pergunta),
                backgroundColor: superficie,
                labelStyle: const TextStyle(color: texto),
                side: const BorderSide(color: Color(0xFF24365E)),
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
                  color: m.bot ? superficie : superficie2,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(m.bot ? 4 : 20),
                    bottomRight: Radius.circular(m.bot ? 20 : 4),
                  ),
                  border: Border.all(
                      color: m.bot ? const Color(0xFF24365E) : ciano),
                ),
                child: Text(m.texto,
                    style:
                        TextStyle(color: m.bot ? texto : ciano, height: 1.45)),
              ),
            );
          },
        ),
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
    ]);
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
              leading: const Icon(Icons.home_outlined, color: ciano),
              title: const Text('Endereço do teste',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  conta.endereco.isEmpty
                      ? 'Não informado neste teste'
                      : conta.endereco,
                  style: const TextStyle(color: suave, height: 1.4)),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            ListTile(
              leading: const Icon(Icons.credit_card_outlined, color: ciano),
              title: const Text('Cartão',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  '${conta.estiloCartao} • ${conta.cartaoBloqueado ? 'bloqueado' : 'desbloqueado'} (simulado)',
                  style: const TextStyle(color: suave)),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            const ListTile(
              leading: Icon(Icons.shield_outlined, color: ciano),
              title: Text('Segurança do teste',
                  style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  'Dados fictícios, só na memória do aparelho. Fechou o app, a conta de teste some.',
                  style: TextStyle(color: suave, height: 1.4)),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        aviso(),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () {
            conta.nome = '';
            conta.usuario = '';
            conta.senhaHash = '';
            conta.endereco = '';
            conta.cartaoBloqueado = false;
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginPage()));
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sair da conta de teste'),
        ),
      ],
    );
  }
}
