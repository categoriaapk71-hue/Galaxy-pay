import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const fundo = Color(0xFF050914);
const cartao = Color(0xFF0D1730);
const ciano = Color(0xFF22D3EE);
const dourado = Color(0xFFF5B544);
const texto = Color(0xFFE8F2FF);
const suave = Color(0xFF9FB6D9);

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

// Conta só na memória do aparelho, nada vai pra servidor.
class Conta {
  String nome = '';
  String usuario = '';
  String senhaHash = '';
  String endereco = '';
  String estiloCartao = 'Órbita';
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
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: fundo,
        colorScheme: const ColorScheme.dark(
          primary: ciano,
          secondary: dourado,
          surface: cartao,
          onSurface: texto,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cartao,
          labelStyle: const TextStyle(color: suave),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: dourado,
            foregroundColor: fundo,
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

Widget aviso() => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1E05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dourado),
      ),
      child: const Text(
        'Protótipo de teste, tudo simulado e sem dinheiro real. '
        'Use dados fictícios — não digite CPF nem senha de verdade. '
        'Nada é cobrado e nada sai do seu celular.',
        style: TextStyle(color: dourado, height: 1.35),
      ),
    );

Widget cabecalho(String titulo) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('GALAXY PAY',
            style: TextStyle(color: ciano, letterSpacing: 3, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(titulo,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: texto)),
        const SizedBox(height: 4),
        const Text('Teu dinheiro, tua órbita.', style: TextStyle(color: suave, fontSize: 16)),
      ],
    );

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usuario = TextEditingController();
  final senha = TextEditingController();
  String? erro;

  void entrar() {
    if (usuario.text.trim().length < 3) {
      setState(() => erro = 'Digite um usuário fictício com pelo menos 3 letras.');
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
      setState(() => erro = 'Usuário ou senha não conferem com a conta criada neste teste.');
      return;
    }
    if (conta.nome.isEmpty) conta.nome = usuario.text.trim();
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            cabecalho('Entrar'),
            const SizedBox(height: 20),
            aviso(),
            const SizedBox(height: 24),
            TextField(
              controller: usuario,
              decoration: const InputDecoration(
                  labelText: 'Usuário (fictício)', hintText: 'ex.: kleyson.teste'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: senha,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Senha de teste'),
            ),
            if (erro != null) ...[
              const SizedBox(height: 16),
              Text(erro!, style: const TextStyle(color: Color(0xFFFF8A80))),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: entrar, child: const Text('Entrar')),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CadastroPage())),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52), foregroundColor: ciano),
              child: const Text('Criar conta de teste'),
            ),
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
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse('https://viacep.com.br/ws/$digitos/json/'));
      final resp = await req.close().timeout(const Duration(seconds: 8));
      final body = await resp.transform(utf8.decoder).join();
      client.close();
      final dados = jsonDecode(body) as Map<String, dynamic>;
      if (dados['erro'] == true) {
        setState(() => erro = 'CEP não encontrado. Confere e tenta de novo.');
      } else {
        setState(() => enderecoBuscado =
            '${dados['logradouro'] ?? ''}, ${dados['bairro'] ?? ''} — ${dados['localidade'] ?? ''}/${dados['uf'] ?? ''}');
      }
    } catch (_) {
      setState(() => erro =
          'Não deu pra buscar o CEP agora (internet?). Você pode continuar e escrever o endereço depois.');
      enderecoBuscado = 'Endereço a confirmar';
    } finally {
      if (mounted) setState(() => buscando = false);
    }
  }

  void continuar() {
    setState(() => erro = null);
    if (etapa == 0) {
      if (nome.text.trim().length < 3 || usuario.text.trim().length < 3) {
        setState(() => erro = 'Preenche nome e usuário fictícios.');
        return;
      }
      if (!senhaValida(senha.text)) {
        setState(() => erro = 'Senha: mínimo 8, com letra, número e símbolo.');
        return;
      }
      setState(() => etapa = 1);
    } else if (etapa == 1) {
      if (enderecoBuscado.isEmpty) {
        setState(() => erro = 'Busca o CEP primeiro pra preencher o endereço.');
        return;
      }
      if (numero.text.trim().isEmpty) {
        setState(() => erro = 'Falta só o número da residência.');
        return;
      }
      setState(() => etapa = 2);
    } else {
      conta.nome = nome.text.trim();
      conta.usuario = usuario.text.trim();
      conta.senhaHash = hashSimples(senha.text);
      conta.endereco =
          '$enderecoBuscado, nº ${numero.text.trim()} ${complemento.text.trim()}';
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: fundo, title: const Text('Criar conta de teste')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Etapa ${etapa + 1} de 3', style: const TextStyle(color: ciano)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
              value: (etapa + 1) / 3, color: dourado, backgroundColor: cartao),
          const SizedBox(height: 20),
          aviso(),
          const SizedBox(height: 24),
          if (etapa == 0) ...[
            TextField(controller: nome,
                decoration: const InputDecoration(labelText: 'Nome (fictício)')),
            const SizedBox(height: 16),
            TextField(controller: usuario,
                decoration: const InputDecoration(labelText: 'Usuário (fictício)')),
            const SizedBox(height: 16),
            TextField(controller: senha, obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Crie uma senha de teste',
                    helperText: 'Mínimo 8, com letra, número e símbolo')),
          ],
          if (etapa == 1) ...[
            TextField(
              controller: cep,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 8,
              decoration: const InputDecoration(
                  labelText: 'CEP', hintText: 'Só números, o resto preenche sozinho'),
              onChanged: (v) {
                if (v.length == 8) buscarCep();
              },
            ),
            if (buscando) const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Buscando endereço…', style: TextStyle(color: suave))),
            if (enderecoBuscado.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(enderecoBuscado, style: const TextStyle(color: texto, fontSize: 16)),
              const SizedBox(height: 16),
              TextField(controller: numero, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Número da residência')),
              const SizedBox(height: 16),
              TextField(controller: complemento,
                  decoration: const InputDecoration(labelText: 'Complemento (se tiver)')),
            ],
          ],
          if (etapa == 2) ...[
            const Text('Escolhe o estilo do cartão (simulado):',
                style: TextStyle(color: texto, fontSize: 17)),
            const SizedBox(height: 16),
            for (final estilo in ['Nebulosa', 'Eclipse', 'Órbita'])
              RadioListTile<String>(
                value: estilo,
                groupValue: conta.estiloCartao,
                activeColor: dourado,
                title: Text(estilo, style: const TextStyle(color: texto)),
                onChanged: (v) => setState(() => conta.estiloCartao = v!),
              ),
            const SizedBox(height: 12),
            Text('Resumo: ${nome.text} • @${usuario.text}\n$enderecoBuscado, nº ${numero.text}',
                style: const TextStyle(color: suave, height: 1.4)),
          ],
          if (erro != null) ...[
            const SizedBox(height: 16),
            Text(erro!, style: const TextStyle(color: Color(0xFFFF8A80))),
          ],
          const SizedBox(height: 28),
          FilledButton(
              onPressed: continuar,
              child: Text(etapa == 2 ? 'Finalizar e entrar' : 'Continuar')),
          if (etapa > 0)
            TextButton(
                onPressed: () => setState(() => etapa--),
                child: const Text('Voltar', style: TextStyle(color: suave))),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool mostrarSaldo = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            cabecalho('Olá, ${conta.nome.isEmpty ? 'viajante' : conta.nome}'),
            const SizedBox(height: 20),
            aviso(),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: cartao, borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Text('Saldo simulado', style: TextStyle(color: suave)),
                  IconButton(
                    icon: Icon(mostrarSaldo ? Icons.visibility : Icons.visibility_off,
                        color: ciano),
                    onPressed: () => setState(() => mostrarSaldo = !mostrarSaldo),
                  ),
                ]),
                Text(mostrarSaldo ? 'R\$ 1.000,00' : 'R\$ ••••••',
                    style: const TextStyle(
                        fontSize: 34, fontWeight: FontWeight.bold, color: texto)),
                const Text('Valor fictício, só pra testar a tela.',
                    style: TextStyle(color: suave)),
              ]),
            ),
            const SizedBox(height: 20),
            Container(
              height: 190,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                    colors: [Color(0xFF0B1E4B), Color(0xFF123B6D), Color(0xFF3A2A05)]),
                border: Border.all(color: dourado),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('GALAXY PAY',
                    style: TextStyle(color: ciano, letterSpacing: 3, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(conta.estiloCartao,
                    style: const TextStyle(fontSize: 26, color: dourado, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('•••• 0000  •  cartão simulado', style: TextStyle(color: texto)),
                Text(conta.nome.isEmpty ? '' : conta.nome.toUpperCase(),
                    style: const TextStyle(color: suave)),
              ]),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AjudaPage())),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52), foregroundColor: ciano),
              icon: const Icon(Icons.help_outline),
              label: const Text('Ajuda'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginPage())),
              child: const Text('Sair', style: TextStyle(color: suave)),
            ),
          ],
        ),
      ),
    );
  }
}

class AjudaPage extends StatefulWidget {
  const AjudaPage({super.key});
  @override
  State<AjudaPage> createState() => _AjudaPageState();
}

class _AjudaPageState extends State<AjudaPage> {
  final mensagens = <String>[
    'Bot: Oi! Sou o bot de teste do Galaxy Pay. Pergunta aí.',
  ];
  final campo = TextEditingController();

  void enviar() {
    final q = campo.text.trim();
    if (q.isEmpty) return;
    campo.clear();
    final lower = q.toLowerCase();
    String resposta;
    if (lower.contains('senha')) {
      resposta = 'Bot: Nunca passe senha pra ninguém. Neste teste, use só senha fictícia.';
    } else if (lower.contains('saldo') || lower.contains('dinheiro')) {
      resposta = 'Bot: O saldo é simulado, não é dinheiro de verdade e nada é cobrado.';
    } else if (lower.contains('cep') || lower.contains('endere')) {
      resposta = 'Bot: No cadastro, digite o CEP que o endereço preenche sozinho.';
    } else {
      resposta = 'Bot: Anotado! Se travar em alguma tela, me conta onde foi.';
    }
    setState(() {
      mensagens.add('Você: $q');
      mensagens.add(resposta);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: fundo, title: const Text('Ajuda')),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: mensagens.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(mensagens[i],
                  style: TextStyle(
                      color: mensagens[i].startsWith('Bot') ? texto : ciano, height: 1.4)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: TextField(
                  controller: campo,
                  decoration: const InputDecoration(labelText: 'Escreve aqui'),
                  onSubmitted: (_) => enviar()),
            ),
            IconButton(
                onPressed: enviar, icon: const Icon(Icons.send, color: dourado)),
          ]),
        ),
      ]),
    );
  }
}
