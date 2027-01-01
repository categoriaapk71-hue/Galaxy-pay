import 'dart:convert';
import 'dart:io';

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

bool senhaValida(String s) =>
    s.length >= 8 &&
    RegExp(r'[A-Za-z]').hasMatch(s) &&
    RegExp(r'[0-9]').hasMatch(s) &&
    RegExp(r'[^A-Za-z0-9]').hasMatch(s);

bool cepValido(String s) => s.replaceAll(RegExp(r'\D'), '').length == 8;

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
          headlineMedium: TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.bold, color: texto),
          titleLarge: TextStyle(fontSize: 22, height: 1.25, fontWeight: FontWeight.bold, color: texto),
          titleMedium: TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w600, color: texto),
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF24365E))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF24365E))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: ciano, width: 2)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: erroCor)),
          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: erroCor, width: 2)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: dourado,
            foregroundColor: fundo,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ciano,
            minimumSize: const Size.fromHeight(56),
            side: const BorderSide(color: ciano),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: superficie,
          indicatorColor: superficie2,
          labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 13, color: texto)),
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
        child: SizedBox(width: tamanho, height: tamanho, child: CustomPaint(painter: _OrbitaPainter())),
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
      Rect.fromCenter(center: Offset.zero, width: size.width * 0.96, height: size.height * 0.38),
      Paint()..color = ciano..style = PaintingStyle.stroke..strokeWidth = 2.5,
    );
    canvas.drawCircle(Offset(size.width * 0.46, 0), size.width * 0.07, Paint()..color = ciano);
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
        Expanded(child: Text(
          'Protótipo de teste, tudo simulado e sem dinheiro real. Use dados fictícios — não digite CPF nem senha de verdade. Nada é cobrado e nada sai do seu celular.',
          style: TextStyle(color: Color(0xFFFFD98A), height: 1.45, fontSize: 14),
        )),
      ]),
    );

Widget cabecalho(String titulo, {String? subtitulo}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(children: [
          Orbita(tamanho: 48),
          SizedBox(width: 12),
          Flexible(child: Text('GALAXY PAY', style: TextStyle(color: ciano, letterSpacing: 3, fontWeight: FontWeight.bold, fontSize: 15))),
        ]),
        const SizedBox(height: 24),
        Text(titulo, style: const TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 8),
        Text(subtitulo ?? 'Teu dinheiro, tua órbita.', style: const TextStyle(color: suave, fontSize: 16, height: 1.4)),
      ],
    );

Widget erroBox(String? erro) => erro == null
    ? const SizedBox.shrink()
    : Semantics(liveRegion: true, child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF3A1210), borderRadius: BorderRadius.circular(16), border: Border.all(color: erroCor)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.error_outline, color: erroCor, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(erro, style: const TextStyle(color: erroCor, height: 1.4))),
        ]),
      ));

class CampoSenha extends StatefulWidget {
  const CampoSenha({super.key, required this.controller, required this.label, this.helper, this.autofill, this.onChanged});
  final TextEditingController controller;
  final String label;
  final String? helper;
  final List<String>? autofill;
  final ValueChanged<String>? onChanged;
  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool mostrar = false;
  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        obscureText: !mostrar,
        autofillHints: widget.autofill,
        textInputAction: TextInputAction.done,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          prefixIcon: const Icon(Icons.lock_outline, color: suave),
          suffixIcon: IconButton(
            tooltip: mostrar ? 'Ocultar senha' : 'Mostrar senha',
            icon: Icon(mostrar ? Icons.visibility_off : Icons.visibility, color: ciano),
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
      setState(() => erro = 'Digite um usuário fictício com pelo menos 3 letras.');
      return;
    }
    if (!senhaValida(senha.text)) {
      setState(() => erro = 'Senha de teste: mínimo 8 caracteres, com letra, número e símbolo. Ex.: teste123!');
      return;
    }
    if (conta.usuario.isNotEmpty &&
        (conta.usuario != usuario.text.trim() || conta.senhaHash != hashSimples(senha.text))) {
      setState(() => erro = 'Usuário ou senha não conferem com a conta criada neste teste.');
      return;
    }
    setState(() { entrando = true; erro = null; });
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    if (conta.usuario.isEmpty) {
      conta.usuario = usuario.text.trim();
      conta.senhaHash = hashSimples(senha.text);
    }
    if (conta.nome.isEmpty) conta.nome = usuario.text.trim();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShellPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            const SizedBox(height: 16),
            cabecalho('Que bom te ver', subtitulo: 'Entra com tua conta de teste. Teu dinheiro, tua órbita.'),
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
            CampoSenha(controller: senha, label: 'Senha de teste', autofill: null),
            if (erro != null) ...[const SizedBox(height: 16), erroBox(erro)],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: entrando ? null : entrar,
              child: entrando
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: fundo))
                  : const Text('Entrar'),
            ),
            const SizedBox(height: 16),
            const Center(child: Text('Ainda não tem conta de teste?', style: TextStyle(color: suave))),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CadastroPage())),
              child: const Text('Criar conta de teste'),
            ),
            const SizedBox(height: 24),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.shield_outlined, color: suave, size: 18),
              SizedBox(width: 8),
              Flexible(child: Text('Sem cobrança, sem Pix, sem dinheiro real.', style: TextStyle(color: suave, fontSize: 13))),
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
  final senha = TextEditingController();
  final cep = TextEditingController();
  final numero = TextEditingController();
  final complemento = TextEditingController();
  String enderecoBuscado = '';
  String? erro;
  bool buscando = false;

  static const titulos = ['Quem é você no teste?', 'Onde você mora?', 'Seu cartão e resumo'];
  static const subtitulos = [
    'Nome, usuário e senha fictícios. Nada sai do celular.',
    'Digite o CEP e o endereço preenche sozinho. Só falta número e complemento.',
    'Escolhe o estilo, confere tudo e entra.',
  ];

  Future<void> buscarCep() async {
    final digitos = cep.text.replaceAll(RegExp(r'\D'), '');
    if (!cepValido(cep.text)) {
      setState(() => erro = 'Digite um CEP com 8 números.');
      return;
    }
    setState(() { buscando = true; erro = null; });
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse('https://viacep.com.br/ws/$digitos/json/'));
      final resp = await req.close().timeout(const Duration(seconds: 8));
      final body = await resp.transform(utf8.decoder).join();
      client.close();
      if (!mounted) return;
      final dados = jsonDecode(body) as Map<String, dynamic>;
      if (dados['erro'] != null) {
        setState(() { erro = 'CEP não encontrado. Confere os números e tenta de novo.'; enderecoBuscado = ''; });
      } else {
        final partes = [dados['logradouro'], dados['bairro']]
            .where((e) => e != null && '$e'.trim().isNotEmpty).join(', ');
        final cidade = '${dados['localidade'] ?? ''}/${dados['uf'] ?? ''}';
        setState(() => enderecoBuscado = partes.isEmpty ? cidade : '$partes — $cidade');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        erro = 'Não deu pra buscar o CEP agora (internet?). Toca em buscar de novo ou continua com endereço a confirmar.';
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
      if (nome.text.trim().length < 3) { setState(() => erro = 'Preenche um nome fictício com pelo menos 3 letras.'); return; }
      if (usuario.text.trim().length < 3) { setState(() => erro = 'Escolhe um usuário fictício com pelo menos 3 letras.'); return; }
      if (!senhaValida(senha.text)) { setState(() => erro = 'Senha: mínimo 8 caracteres, com letra, número e símbolo.'); return; }
      setState(() => etapa = 1);
    } else if (etapa == 1) {
      if (enderecoBuscado.isEmpty) { setState(() => erro = 'Busca o CEP primeiro pra preencher o endereço.'); return; }
      if (numero.text.trim().isEmpty) { setState(() => erro = 'Falta só o número da residência.'); return; }
      setState(() => etapa = 2);
    } else {
      conta.nome = nome.text.trim();
      conta.usuario = usuario.text.trim();
      conta.senhaHash = hashSimples(senha.text);
      conta.endereco = '$enderecoBuscado, nº ${numero.text.trim()} ${complemento.text.trim()}'.trim();
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShellPage()));
    }
  }

  Widget regraSenha(String textoRegra, bool ok) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Icon(ok ? Icons.check_circle : Icons.circle_outlined, size: 18, color: ok ? ciano : suave),
          const SizedBox(width: 8),
          Expanded(child: Text(textoRegra, style: TextStyle(color: ok ? texto : suave, fontSize: 14))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final s = senha.text;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: fundo,
        title: const Text('Criar conta de teste'),
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => etapa > 0 ? setState(() { etapa--; erro = null; }) : Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Row(children: [
              Text('Etapa ${etapa + 1} de 3', style: const TextStyle(color: ciano, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text(['Dados', 'Endereço', 'Cartão'][etapa], style: const TextStyle(color: suave)),
            ]),
            const SizedBox(height: 12),
            Semantics(
              label: 'Progresso do cadastro, etapa ${etapa + 1} de 3',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: (etapa + 1) / 3, minHeight: 8, color: dourado, backgroundColor: superficie),
              ),
            ),
            const SizedBox(height: 24),
            Text(titulos[etapa], style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(subtitulos[etapa], style: const TextStyle(color: suave, fontSize: 16, height: 1.4)),
            const SizedBox(height: 24),
            if (etapa == 0) ...[
              aviso(),
              const SizedBox(height: 24),
              TextField(
                controller: nome,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nome (fictício)', prefixIcon: Icon(Icons.badge_outlined, color: suave)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: usuario,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Usuário (fictício)', hintText: 'ex.: kleyson.teste', prefixIcon: Icon(Icons.alternate_email, color: suave)),
              ),
              const SizedBox(height: 16),
              CampoSenha(
                controller: senha,
                label: 'Crie uma senha de teste',
                autofill: null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              regraSenha('Pelo menos 8 caracteres', s.length >= 8),
              regraSenha('Uma letra e um número', RegExp(r'[A-Za-z]').hasMatch(s) && RegExp(r'[0-9]').hasMatch(s)),
              regraSenha('Um símbolo, tipo ! ou @', RegExp(r'[^A-Za-z0-9]').hasMatch(s)),
            ],
            if (etapa == 1) ...[
              TextField(
                controller: cep,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8), _CepFormatter()],
                decoration: const InputDecoration(
                  labelText: 'CEP',
                  hintText: '00000-000',
                  helperText: 'O endereço preenche sozinho.',
                  prefixIcon: Icon(Icons.location_on_outlined, color: suave),
                ),
                onChanged: (v) { if (enderecoBuscado.isNotEmpty && !cepValido(v)) setState(() => enderecoBuscado = ''); if (cepValido(v) && !buscando) buscarCep(); },
              ),
              const SizedBox(height: 16),
              if (buscando)
                const Row(children: [
                  SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: ciano)),
                  SizedBox(width: 12),
                  Expanded(child: Text('Buscando endereço…', style: TextStyle(color: suave))),
                ])
              else if (enderecoBuscado.isEmpty)
                OutlinedButton.icon(onPressed: buscarCep, icon: const Icon(Icons.search), label: const Text('Buscar endereço pelo CEP')),
              if (enderecoBuscado.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF24365E))),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.home_outlined, color: ciano, size: 24),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Endereço encontrado', style: TextStyle(color: suave, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(enderecoBuscado, style: const TextStyle(color: texto, fontSize: 16, height: 1.4)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 16),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: TextField(
                    controller: numero,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Número *'),
                  )),
                  const SizedBox(width: 16),
                  Expanded(child: TextField(
                    controller: complemento,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(labelText: 'Complemento'),
                  )),
                ]),
                const SizedBox(height: 8),
                const Text('* Só o número é obrigatório.', style: TextStyle(color: suave, fontSize: 13)),
              ],
            ],
            if (etapa == 2) ...[
              for (final estilo in ['Nebulosa', 'Eclipse', 'Órbita']) ...[
                _CartaoVisual(estilo: estilo, nome: nome.text, selecionado: conta.estiloCartao == estilo, compacto: true,
                    onTap: () => setState(() => conta.estiloCartao = estilo)),
                const SizedBox(height: 16),
              ],
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Confere antes de entrar', style: TextStyle(color: texto, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  _linhaResumo(Icons.person_outline, nome.text.isEmpty ? '—' : nome.text),
                  _linhaResumo(Icons.alternate_email, usuario.text.isEmpty ? '—' : usuario.text),
                  _linhaResumo(Icons.home_outlined, '$enderecoBuscado, nº ${numero.text} ${complemento.text}'.trim()),
                  _linhaResumo(Icons.credit_card_outlined, 'Cartão ${conta.estiloCartao} (simulado)'),
                ]),
              ),
            ],
            if (erro != null) ...[const SizedBox(height: 16), erroBox(erro)],
            const SizedBox(height: 32),
            FilledButton(onPressed: buscando ? null : continuar, child: Text(etapa == 2 ? 'Finalizar e entrar' : 'Continuar')),
            if (etapa > 0) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() { etapa--; erro = null; }),
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: const Text('Voltar uma etapa', style: TextStyle(color: suave)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _linhaResumo(IconData icone, String valor) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icone, color: ciano, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(valor, style: const TextStyle(color: texto, height: 1.4))),
        ]),
      );
}

class _CepFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final d = newValue.text.replaceAll(RegExp(r'\D'), '');
    final textoCep = d.length > 5 ? '${d.substring(0, 5)}-${d.substring(5)}' : d;
    return TextEditingValue(text: textoCep, selection: TextSelection.collapsed(offset: textoCep.length));
  }
}

class _CartaoVisual extends StatelessWidget {
  const _CartaoVisual({required this.estilo, required this.nome, this.selecionado = false, this.compacto = false, this.onTap, this.bloqueado = false});
  final String estilo;
  final String nome;
  final bool selecionado;
  final bool compacto;
  final VoidCallback? onTap;
  final bool bloqueado;

  List<Color> get cores => switch (estilo) {
        'Nebulosa' => const [Color(0xFF1B1040), Color(0xFF3B1D6E), Color(0xFF0E4D64)],
        'Eclipse' => const [Color(0xFF050505), Color(0xFF1A1A22), Color(0xFF3A2A05)],
        _ => const [Color(0xFF0B1E4B), Color(0xFF123B6D), Color(0xFF3A2A05)],
      };

  @override
  Widget build(BuildContext context) {
    final cartaoWidget = Container(
      constraints: BoxConstraints(minHeight: compacto ? 120 : 196),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: cores, begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: selecionado ? dourado : const Color(0xFF24365E), width: selecionado ? 2.5 : 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          const Text('GALAXY PAY', style: TextStyle(color: ciano, letterSpacing: 3, fontWeight: FontWeight.bold, fontSize: 13)),
          const Spacer(),
          if (selecionado) const Icon(Icons.check_circle, color: dourado, size: 24),
          if (bloqueado) const Icon(Icons.lock, color: erroCor, size: 24),
        ]),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(estilo, style: TextStyle(fontSize: compacto ? 22 : 28, color: dourado, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('•••• 0000 • cartão simulado', style: TextStyle(color: texto)),
            if (nome.isNotEmpty) Text(nome.toUpperCase(), style: const TextStyle(color: suave, fontSize: 13)),
          ])),
          const Orbita(tamanho: 56),
        ]),
      ]),
    );
    if (onTap == null) return Semantics(label: 'Cartão $estilo simulado${bloqueado ? ', bloqueado' : ''}', child: cartaoWidget);
    return Semantics(
      button: true,
      selected: selecionado,
      label: 'Escolher cartão $estilo',
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(24), child: cartaoWidget),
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
      CartaoTab(key: ValueKey(conta.estiloCartao + conta.cartaoBloqueado.toString())),
      const AjudaTab(),
      PerfilTab(key: ValueKey(conta.nome + conta.estiloCartao + conta.cartaoBloqueado.toString())),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: aba, children: paginas)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: aba,
        onDestinationSelected: (i) => setState(() => aba = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: dourado), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.credit_card_outlined), selectedIcon: Icon(Icons.credit_card, color: dourado), label: 'Cartão'),
          NavigationDestination(icon: Icon(Icons.help_outline), selectedIcon: Icon(Icons.help, color: dourado), label: 'Ajuda'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: dourado), label: 'Perfil'),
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
    final primeiroNome = conta.nome.isEmpty ? 'viajante' : conta.nome.split(' ').first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        Row(children: [
          const Orbita(tamanho: 44),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Olá, $primeiroNome', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: texto)),
            const Text('Teu dinheiro, tua órbita.', style: TextStyle(color: suave)),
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
          decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF24365E))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Saldo simulado', style: TextStyle(color: suave, fontSize: 15))),
              IconButton(
                tooltip: mostrarSaldo ? 'Ocultar saldo' : 'Mostrar saldo',
                icon: Icon(mostrarSaldo ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: ciano),
                onPressed: () => setState(() => mostrarSaldo = !mostrarSaldo),
              ),
            ]),
            Semantics(
              label: mostrarSaldo ? 'Saldo simulado de mil reais fictícios' : 'Saldo oculto',
              child: Text(mostrarSaldo ? 'R\$ 1.000,00' : 'R\$ ••••••',
                  style: const TextStyle(fontSize: 36, height: 1.1, fontWeight: FontWeight.bold, color: texto)),
            ),
            const SizedBox(height: 8),
            const Text('Valor fictício, só pra testar a tela. Nada é cobrado.', style: TextStyle(color: suave, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 24),
        const Text('Atalhos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        Row(children: [
          _atalho(Icons.credit_card_outlined, 'Meu cartão', () => widget.irPara(1)),
          const SizedBox(width: 12),
          _atalho(Icons.help_outline, 'Ajuda', () => widget.irPara(2)),
          const SizedBox(width: 12),
          _atalho(Icons.person_outline, 'Perfil', () => widget.irPara(3)),
        ]),
        const SizedBox(height: 24),
        _CartaoVisual(estilo: conta.estiloCartao, nome: conta.nome, bloqueado: conta.cartaoBloqueado),
        const SizedBox(height: 24),
        const Text('Pra você', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF24365E))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.favorite_outline, color: dourado, size: 24),
              SizedBox(width: 12),
              Expanded(child: Text('Saúde financeira (simulada)', style: TextStyle(color: texto, fontWeight: FontWeight.bold, fontSize: 16))),
            ]),
            SizedBox(height: 8),
            Text('Sem gastos neste teste. Quando a conta for real, aqui você acompanha pra onde o dinheiro vai, sem letra miúda.', style: TextStyle(color: suave, height: 1.45)),
            SizedBox(height: 16),
            Row(children: [
              Icon(Icons.shield_outlined, color: ciano, size: 24),
              SizedBox(width: 12),
              Expanded(child: Text('Segurança primeiro: nunca pedimos senha ou código no chat.', style: TextStyle(color: suave, height: 1.45))),
            ]),
          ]),
        ),
        const SizedBox(height: 24),
        const Text('Movimentos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(20)),
          child: const Column(children: [
            Icon(Icons.receipt_long_outlined, color: suave, size: 36),
            SizedBox(height: 12),
            Text('Nenhum movimento ainda', style: TextStyle(color: texto, fontWeight: FontWeight.w600, fontSize: 16)),
            SizedBox(height: 6),
            Text('Neste protótipo não entra nem sai dinheiro. Quando houver parceira e conta real, o extrato aparece aqui.',
                textAlign: TextAlign.center, style: TextStyle(color: suave, height: 1.45)),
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
              decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF24365E))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icone, color: dourado, size: 28),
                const SizedBox(height: 8),
                Text(rotulo, textAlign: TextAlign.center, style: const TextStyle(color: texto, fontSize: 14, fontWeight: FontWeight.w600)),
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
        const Text('Meu cartão', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 8),
        const Text('Pré-pago simulado, sem fatura e sem cobrança.', style: TextStyle(color: suave, fontSize: 16, height: 1.4)),
        const SizedBox(height: 24),
        _CartaoVisual(estilo: conta.estiloCartao, nome: conta.nome, bloqueado: conta.cartaoBloqueado),
        const SizedBox(height: 24),
        const Text('Estilo do cartão', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final estilo in ['Nebulosa', 'Eclipse', 'Órbita'])
            ChoiceChip(
              label: Text(estilo),
              selected: conta.estiloCartao == estilo,
              selectedColor: dourado,
              labelStyle: TextStyle(color: conta.estiloCartao == estilo ? fundo : texto, fontWeight: FontWeight.w600),
              backgroundColor: superficie,
              side: const BorderSide(color: Color(0xFF24365E)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              onSelected: (_) => setState(() => conta.estiloCartao = estilo),
            ),
        ]),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            SwitchListTile(
              value: conta.cartaoBloqueado,
              activeColor: dourado,
              title: const Text('Bloquear cartão', style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(conta.cartaoBloqueado ? 'Bloqueado neste teste.' : 'Desbloqueado neste teste.', style: const TextStyle(color: suave)),
              secondary: Icon(conta.cartaoBloqueado ? Icons.lock : Icons.lock_open_outlined, color: ciano),
              onChanged: (v) => setState(() => conta.cartaoBloqueado = v),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            const ListTile(
              leading: Icon(Icons.speed_outlined, color: ciano),
              title: Text('Limite diário simulado', style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text('R\$ 10.000,00 fictícios', style: TextStyle(color: suave)),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            const ListTile(
              leading: Icon(Icons.visibility_off_outlined, color: ciano),
              title: Text('Número do cartão', style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text('•••• 0000 — nunca mostre número de verdade', style: TextStyle(color: suave)),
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
    (bot: true, texto: 'Oi! Sou o bot de teste do Galaxy Pay. Pergunta aí, sem mandar senha nem documento.'),
  ];
  final campo = TextEditingController();
  final rolagem = ScrollController();

  void enviar([String? pronta]) {
    final q = (pronta ?? campo.text).trim();
    if (q.isEmpty) return;
    campo.clear();
    final lower = q.toLowerCase();
    String resposta;
    if (lower.contains('senha') || lower.contains('código') || lower.contains('codigo')) {
      resposta = 'Nunca passe senha ou código pra ninguém, nem pra mim. Neste teste, use só senha fictícia.';
    } else if (lower.contains('saldo') || lower.contains('dinheiro') || lower.contains('cobrar') || lower.contains('pix')) {
      resposta = 'O saldo é simulado, não é dinheiro de verdade, nada é cobrado e não tem Pix neste protótipo.';
    } else if (lower.contains('cep') || lower.contains('endere')) {
      resposta = 'No cadastro, digite o CEP que rua, bairro e cidade preenchem sozinhos. Só falta número e complemento.';
    } else if (lower.contains('cartão') || lower.contains('cartao') || lower.contains('bloquear')) {
      resposta = 'Na aba Cartão você troca o estilo (Nebulosa, Eclipse, Órbita) e testa bloquear/desbloquear.';
    } else if (lower.contains('humano') || lower.contains('pessoa') || lower.contains('atendente')) {
      resposta = 'Neste teste ainda não tem atendimento humano. Quando tiver, vai ser por aqui, com protocolo.';
    } else {
      resposta = 'Anotado! Se travar em alguma tela, me conta onde foi que a gente corrige.';
    }
    setState(() {
      mensagens.add((bot: false, texto: q));
      mensagens.add((bot: true, texto: resposta));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (rolagem.hasClients) {
        rolagem.animateTo(rolagem.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Ajuda', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
            SizedBox(height: 8),
            Text('Resposta rápida, sem pedir senha nem documento.', style: TextStyle(color: suave, fontSize: 16)),
          ]),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(children: [
          for (final pergunta in ['O saldo é de verdade?', 'Como funciona o CEP?', 'Como bloqueio o cartão?', 'Quero falar com uma pessoa'])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(pergunta),
                backgroundColor: superficie,
                labelStyle: const TextStyle(color: texto),
                side: const BorderSide(color: Color(0xFF24365E)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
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
                  border: Border.all(color: m.bot ? const Color(0xFF24365E) : ciano),
                ),
                child: Text(m.texto, style: TextStyle(color: m.bot ? texto : ciano, height: 1.45)),
              ),
            );
          },
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Row(children: [
          Expanded(child: TextField(
            controller: campo,
            textInputAction: TextInputAction.send,
            decoration: const InputDecoration(labelText: 'Escreve aqui', hintText: 'Sem senha, sem documento'),
            onSubmitted: (_) => enviar(),
          )),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Enviar mensagem',
            onPressed: () => enviar(),
            style: IconButton.styleFrom(backgroundColor: dourado, foregroundColor: fundo, minimumSize: const Size(56, 56)),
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
        const Text('Perfil', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 24),
        Row(children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: superficie2,
            child: Text(
              conta.nome.isEmpty ? 'G' : conta.nome.trim()[0].toUpperCase(),
              style: const TextStyle(color: dourado, fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(conta.nome.isEmpty ? 'Viajante' : conta.nome, style: const TextStyle(color: texto, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(conta.usuario.isEmpty ? 'Conta de teste' : '@${conta.usuario}', style: const TextStyle(color: suave)),
          ])),
        ]),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(color: superficie, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.home_outlined, color: ciano),
              title: const Text('Endereço do teste', style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text(conta.endereco.isEmpty ? 'Não informado neste teste' : conta.endereco, style: const TextStyle(color: suave, height: 1.4)),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            ListTile(
              leading: const Icon(Icons.credit_card_outlined, color: ciano),
              title: const Text('Cartão', style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text('${conta.estiloCartao} • ${conta.cartaoBloqueado ? 'bloqueado' : 'desbloqueado'} (simulado)', style: const TextStyle(color: suave)),
            ),
            const Divider(color: Color(0xFF24365E), height: 1),
            const ListTile(
              leading: Icon(Icons.shield_outlined, color: ciano),
              title: Text('Segurança do teste', style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
              subtitle: Text('Dados fictícios, só na memória do aparelho. Fechou o app, a conta de teste some.', style: TextStyle(color: suave, height: 1.4)),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        aviso(),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () { conta.nome=''; conta.usuario=''; conta.senhaHash=''; conta.endereco=''; conta.cartaoBloqueado=false; Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage())); },
          icon: const Icon(Icons.logout),
          label: const Text('Sair da conta de teste'),
        ),
      ],
    );
  }
}
