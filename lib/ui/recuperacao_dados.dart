// Recuperação de senha/acesso e dados da conta (protótipo simulado).
// Código aparece na tela só nesta versão de teste: nada é enviado
// de verdade, nenhum documento/selfie real é coletado e a Galaxy
// Pay nunca pede senha ou código fora do app.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/validacao.dart';
import '../data/conta.dart';
import 'tema.dart';

String _gerarCodigo() =>
    (100000 + Random().nextInt(900000)).toString();

Widget _erro(String? erro) => erro == null
    ? const SizedBox.shrink()
    : Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: const Color(0xFF3A1210),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CoresGalaxy.erro)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.error_outline,
                color: CoresGalaxy.erro, size: 22),
            const SizedBox(width: 12),
            Expanded(
                child: Text(erro,
                    style: const TextStyle(
                        color: CoresGalaxy.erro, height: 1.4))),
          ]),
        ));

Widget _avisoSimulado(String texto) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: CoresGalaxy.superficie,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CoresGalaxy.dourado)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.science_outlined, color: CoresGalaxy.dourado),
        const SizedBox(width: 12),
        Expanded(
            child: Text(texto,
                style: const TextStyle(
                    color: CoresGalaxy.suave, height: 1.45))),
      ]),
    );

class _CampoSenha extends StatefulWidget {
  const _CampoSenha({required this.controller, required this.label, this.helper});
  final TextEditingController controller;
  final String label;
  final String? helper;
  @override
  State<_CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<_CampoSenha> {
  bool mostrar = false;
  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        obscureText: !mostrar,
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          prefixIcon:
              const Icon(Icons.lock_outline, color: CoresGalaxy.suave),
          suffixIcon: IconButton(
            tooltip: mostrar ? 'Ocultar senha' : 'Mostrar senha',
            icon: Icon(mostrar ? Icons.visibility_off : Icons.visibility,
                color: CoresGalaxy.ciano),
            onPressed: () => setState(() => mostrar = !mostrar),
          ),
        ),
      );
}

Scaffold _tela(String titulo, List<Widget> filhos) => Scaffold(
      appBar: AppBar(
        backgroundColor: CoresGalaxy.fundoEscuro,
        title: Text(titulo),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: filhos,
        ),
      ),
    );

Text _titulo(String t) => Text(t,
    style: const TextStyle(
        fontSize: 28,
        height: 1.15,
        fontWeight: FontWeight.bold,
        color: CoresGalaxy.texto));

Text _sub(String t) => Text(t,
    style: const TextStyle(
        color: CoresGalaxy.suave, fontSize: 16, height: 1.45));

/// Esqueci minha senha / perdi o acesso.
class RecuperacaoAcessoPage extends StatefulWidget {
  const RecuperacaoAcessoPage({super.key});
  @override
  State<RecuperacaoAcessoPage> createState() => _RecuperacaoAcessoPageState();
}

class _RecuperacaoAcessoPageState extends State<RecuperacaoAcessoPage> {
  final cpf = TextEditingController();
  final codigo = TextEditingController();
  final novaSenha = TextEditingController();
  final confirmarSenha = TextEditingController();
  int etapa = 0; // 0 CPF, 1 canal, 2 código, 3 nova senha, 4 sucesso, 5 sem acesso
  String canal = 'email';
  String codigoSimulado = '';
  bool cpfConfere = false;
  bool docSimulado = false;
  bool selfieSimulada = false;
  bool atendimentoPedido = false;
  String? erro;

  @override
  void dispose() {
    cpf.dispose();
    codigo.dispose();
    novaSenha.dispose();
    confirmarSenha.dispose();
    super.dispose();
  }

  String get destinoMascarado {
    if (!cpfConfere) {
      return canal == 'email'
          ? 'e-mail cadastrado •••'
          : 'telefone cadastrado •••';
    }
    return canal == 'email'
        ? mascararEmail(conta.email)
        : mascararTelefone(conta.celular);
  }

  void continuarCpf() {
    if (!cpfValido(cpf.text)) {
      setState(() => erro =
          'CPF inválido. Usa o CPF de teste gerado na abertura da conta — não digita teu CPF real.');
      return;
    }
    final digitos = cpf.text.replaceAll(RegExp(r'\D'), '');
    setState(() {
      // Resposta genérica: a tela não confirma se o CPF tem conta.
      cpfConfere = conta.cpfTeste.isNotEmpty && conta.cpfTeste == digitos;
      erro = null;
      etapa = 1;
    });
  }

  void enviarCodigo() {
    setState(() {
      codigoSimulado = _gerarCodigo();
      codigo.clear();
      erro = null;
      etapa = 2;
    });
  }

  void validarCodigo() {
    if (codigo.text.trim() != codigoSimulado) {
      setState(() => erro = 'Código não confere. Confere os 6 números e tenta de novo.');
      return;
    }
    setState(() {
      erro = null;
      etapa = 3;
    });
  }

  void salvarNovaSenha() {
    if (!senhaValida(novaSenha.text)) {
      setState(() => erro = regraSenhaTexto);
      return;
    }
    if (confirmarSenha.text != novaSenha.text) {
      setState(() => erro = 'As senhas não conferem. Digita de novo.');
      return;
    }
    if (cpfConfere) conta.trocarSenhaHash(hashSimples(novaSenha.text));
    setState(() {
      erro = null;
      etapa = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filhos = <Widget>[];
    switch (etapa) {
      case 0:
        filhos.addAll([
          _titulo('Recuperar acesso'),
          const SizedBox(height: 8),
          _sub('Sem pressa: a gente confirma que é você e você cria uma senha nova aqui no app.'),
          const SizedBox(height: 24),
          TextField(
            controller: cpf,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            decoration: const InputDecoration(
              labelText: 'CPF de teste',
              hintText: 'Só números',
              helperText: 'Não digita teu CPF real nesta versão.',
              prefixIcon: Icon(Icons.badge_outlined, color: CoresGalaxy.suave),
            ),
          ),
          if (erro != null) ...[const SizedBox(height: 16), _erro(erro)],
          const SizedBox(height: 24),
          FilledButton(onPressed: continuarCpf, child: const Text('Continuar')),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => setState(() {
              erro = null;
              etapa = 5;
            }),
            child: const Text('Perdi acesso ao e-mail e ao telefone'),
          ),
        ]);
      case 1:
        filhos.addAll([
          _titulo('Onde mandamos o código?'),
          const SizedBox(height: 8),
          _sub('Se os dados conferirem, o código vai para um contato já cadastrado. Escolhe o canal:'),
          const SizedBox(height: 20),
          RadioListTile<String>(
            value: 'email',
            groupValue: canal,
            onChanged: (v) => setState(() => canal = v ?? 'email'),
            activeColor: CoresGalaxy.dourado,
            secondary: const Icon(Icons.mail_outline, color: CoresGalaxy.ciano),
            title: const Text('E-mail cadastrado',
                style: TextStyle(color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
            subtitle: Text(cpfConfere ? mascararEmail(conta.email) : 'e-mail cadastrado •••',
                style: const TextStyle(color: CoresGalaxy.suave)),
          ),
          RadioListTile<String>(
            value: 'telefone',
            groupValue: canal,
            onChanged: (v) => setState(() => canal = v ?? 'telefone'),
            activeColor: CoresGalaxy.dourado,
            secondary: const Icon(Icons.phone_iphone_outlined, color: CoresGalaxy.ciano),
            title: const Text('Telefone / WhatsApp cadastrado',
                style: TextStyle(color: CoresGalaxy.texto, fontWeight: FontWeight.w600)),
            subtitle: Text(cpfConfere ? mascararTelefone(conta.celular) : 'telefone cadastrado •••',
                style: const TextStyle(color: CoresGalaxy.suave)),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: enviarCodigo, child: const Text('Enviar código')),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => setState(() {
              erro = null;
              etapa = 5;
            }),
            child: const Text('Perdi acesso ao e-mail e ao telefone'),
          ),
        ]);
      case 2:
        filhos.addAll([
          _titulo('Digita o código'),
          const SizedBox(height: 8),
          _sub('Código de 6 números para $destinoMascarado.'),
          const SizedBox(height: 20),
          _avisoSimulado(
              'Simulação: nenhum e-mail, SMS ou WhatsApp real foi enviado. Nesta versão de teste, teu código é $codigoSimulado.'),
          const SizedBox(height: 20),
          TextField(
            controller: codigo,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: const InputDecoration(
              labelText: 'Código de 6 números',
              prefixIcon: Icon(Icons.pin_outlined, color: CoresGalaxy.suave),
            ),
          ),
          if (erro != null) ...[const SizedBox(height: 16), _erro(erro)],
          const SizedBox(height: 24),
          FilledButton(onPressed: validarCodigo, child: const Text('Confirmar código')),
          const SizedBox(height: 12),
          TextButton(onPressed: enviarCodigo, child: const Text('Enviar outro código')),
        ]);
      case 3:
        filhos.addAll([
          _titulo('Crie sua nova senha'),
          const SizedBox(height: 8),
          _sub('A senha antiga para de valer assim que você salvar.'),
          const SizedBox(height: 24),
          _CampoSenha(controller: novaSenha, label: 'Nova senha', helper: regraSenhaTexto),
          const SizedBox(height: 16),
          _CampoSenha(controller: confirmarSenha, label: 'Confirma a nova senha'),
          if (erro != null) ...[const SizedBox(height: 16), _erro(erro)],
          const SizedBox(height: 24),
          FilledButton(onPressed: salvarNovaSenha, child: const Text('Salvar nova senha')),
        ]);
      case 4:
        filhos.addAll([
          const Icon(Icons.check_circle, color: CoresGalaxy.dourado, size: 64),
          const SizedBox(height: 16),
          _titulo('Senha trocada!'),
          const SizedBox(height: 8),
          _sub('Se os dados conferiam, tua senha nova já vale. Volta ao login e entra com ela. Nunca passa senha ou código pra ninguém: a Galaxy Pay não pede isso fora do app.'),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Voltar ao login'),
          ),
        ]);
      default:
        filhos.addAll([
          _titulo('Sem acesso aos contatos?'),
          const SizedBox(height: 8),
          _sub('Acontece. Na conta real, a gente confirma tua identidade com documento e selfie e uma pessoa do atendimento ajuda a trocar e-mail e telefone. Nesta versão é simulação: nenhum documento ou selfie real é pedido, coletado ou enviado.'),
          const SizedBox(height: 20),
          CheckboxListTile(
            value: docSimulado,
            activeColor: CoresGalaxy.dourado,
            checkColor: CoresGalaxy.fundoEscuro,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Simular: documento de identidade',
                style: TextStyle(color: CoresGalaxy.texto)),
            onChanged: (v) => setState(() => docSimulado = v ?? false),
          ),
          CheckboxListTile(
            value: selfieSimulada,
            activeColor: CoresGalaxy.dourado,
            checkColor: CoresGalaxy.fundoEscuro,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Simular: selfie pra confirmar que é você',
                style: TextStyle(color: CoresGalaxy.texto)),
            onChanged: (v) => setState(() => selfieSimulada = v ?? false),
          ),
          if (erro != null) ...[const SizedBox(height: 16), _erro(erro)],
          if (atendimentoPedido) ...[
            const SizedBox(height: 20),
            _avisoSimulado(
                'Pedido registrado na simulação. Protocolo de teste: GP-RECUPERA. Na conta real, o atendimento humano chamaria você pelo canal seguro do app, sem pedir senha ou código.'),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              if (!docSimulado || !selfieSimulada) {
                setState(() => erro = 'Simula documento e selfie pra continuar.');
                return;
              }
              setState(() {
                erro = null;
                atendimentoPedido = true;
              });
            },
            child: const Text('Solicitar atendimento humano'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => setState(() {
              erro = null;
              etapa = 0;
            }),
            child: const Text('Voltar e tentar pelo código'),
          ),
        ]);
    }
    filhos.addAll([
      const SizedBox(height: 28),
      const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.shield_outlined, color: CoresGalaxy.suave, size: 18),
        SizedBox(width: 8),
        Flexible(
            child: Text('Nunca pedimos senha ou código fora do app.',
                style: TextStyle(color: CoresGalaxy.suave, fontSize: 13))),
      ]),
    ]);
    return _tela('Recuperar acesso', filhos);
  }
}

/// Trocar senha já logado.
class TrocarSenhaPage extends StatefulWidget {
  const TrocarSenhaPage({super.key});
  @override
  State<TrocarSenhaPage> createState() => _TrocarSenhaPageState();
}

class _TrocarSenhaPageState extends State<TrocarSenhaPage> {
  final atual = TextEditingController();
  final nova = TextEditingController();
  final confirmar = TextEditingController();
  String? erro;
  bool pronto = false;

  @override
  void dispose() {
    atual.dispose();
    nova.dispose();
    confirmar.dispose();
    super.dispose();
  }

  void salvar() {
    if (conta.senhaHash.isNotEmpty &&
        conta.senhaHash != hashSimples(atual.text)) {
      setState(() => erro = 'Senha atual não confere. Confere e tenta de novo.');
      return;
    }
    if (!senhaValida(nova.text)) {
      setState(() => erro = regraSenhaTexto);
      return;
    }
    if (confirmar.text != nova.text) {
      setState(() => erro = 'As senhas novas não conferem. Digita de novo.');
      return;
    }
    conta.trocarSenhaHash(hashSimples(nova.text));
    setState(() {
      erro = null;
      pronto = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (pronto) {
      return _tela('Trocar senha', [
        const Icon(Icons.check_circle, color: CoresGalaxy.dourado, size: 64),
        const SizedBox(height: 16),
        _titulo('Senha trocada!'),
        const SizedBox(height: 8),
        _sub('No próximo login, usa a senha nova.'),
        const SizedBox(height: 24),
        FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Voltar')),
      ]);
    }
    return _tela('Trocar senha', [
      _titulo('Trocar senha'),
      const SizedBox(height: 8),
      _sub('Confirma a senha atual e cria uma nova.'),
      const SizedBox(height: 24),
      _CampoSenha(controller: atual, label: 'Senha atual'),
      const SizedBox(height: 16),
      _CampoSenha(controller: nova, label: 'Nova senha', helper: regraSenhaTexto),
      const SizedBox(height: 16),
      _CampoSenha(controller: confirmar, label: 'Confirma a nova senha'),
      if (erro != null) ...[const SizedBox(height: 16), _erro(erro)],
      const SizedBox(height: 24),
      FilledButton(onPressed: salvar, child: const Text('Salvar nova senha')),
    ]);
  }
}

/// Dados da conta: telefone, e-mail e data de nascimento.
class DadosContaPage extends StatefulWidget {
  const DadosContaPage({super.key});
  @override
  State<DadosContaPage> createState() => _DadosContaPageState();
}

class _DadosContaPageState extends State<DadosContaPage> {
  final novoTelefone = TextEditingController();
  final codigoTelefone = TextEditingController();
  final novoEmail = TextEditingController();
  final codigoEmail = TextEditingController();
  final nascimento = TextEditingController();
  final senhaAtual = TextEditingController();
  String codigoTelefoneSimulado = '';
  String codigoEmailSimulado = '';
  String? erro;
  String? sucesso;

  @override
  void dispose() {
    novoTelefone.dispose();
    codigoTelefone.dispose();
    novoEmail.dispose();
    codigoEmail.dispose();
    nascimento.dispose();
    senhaAtual.dispose();
    super.dispose();
  }

  void _falha(String mensagem) => setState(() {
        erro = mensagem;
        sucesso = null;
      });

  void _ok(String mensagem) => setState(() {
        erro = null;
        sucesso = mensagem;
      });

  Widget _secao(String titulo, String atual, List<Widget> filhos) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: CoresGalaxy.superficie,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CoresGalaxy.borda)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo,
              style: const TextStyle(
                  color: CoresGalaxy.texto,
                  fontWeight: FontWeight.bold,
                  fontSize: 17)),
          const SizedBox(height: 4),
          Text('Atual: $atual',
              style: const TextStyle(color: CoresGalaxy.suave)),
          const SizedBox(height: 16),
          ...filhos,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return _tela('Dados da conta', [
      _titulo('Dados da conta'),
      const SizedBox(height: 8),
      _sub('Telefone e e-mail novos só salvam depois do código de confirmação. Nesta versão o código aparece na tela e nada é enviado de verdade.'),
      if (erro != null) ...[const SizedBox(height: 16), _erro(erro)],
      if (sucesso != null) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: CoresGalaxy.superficie,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CoresGalaxy.verde)),
          child: Row(children: [
            const Icon(Icons.check_circle, color: CoresGalaxy.verde),
            const SizedBox(width: 12),
            Expanded(
                child: Text(sucesso!,
                    style: const TextStyle(
                        color: CoresGalaxy.texto, height: 1.4))),
          ]),
        ),
      ],
      const SizedBox(height: 24),
      _secao('Telefone / WhatsApp', mascararTelefone(conta.celular), [
        TextField(
          controller: novoTelefone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Novo telefone com DDD',
            hintText: '(21) 99999-9999',
            prefixIcon: Icon(Icons.phone_iphone_outlined, color: CoresGalaxy.suave),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () {
            if (!celularValido(novoTelefone.text)) {
              _falha('Telefone inválido. Digita DDD + número, ex.: (21) 99999-9999.');
              return;
            }
            setState(() {
              codigoTelefoneSimulado = _gerarCodigo();
              codigoTelefone.clear();
              erro = null;
              sucesso =
                  'Simulação: código do novo telefone é $codigoTelefoneSimulado. Nada foi enviado de verdade.';
            });
          },
          child: const Text('Enviar código pro novo telefone'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: codigoTelefone,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(labelText: 'Código do telefone'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            if (codigoTelefoneSimulado.isEmpty ||
                codigoTelefone.text.trim() != codigoTelefoneSimulado) {
              _falha('Código do telefone não confere. Envia um código novo e tenta de novo.');
              return;
            }
            conta.atualizarCelular(formatarCelular(novoTelefone.text));
            codigoTelefoneSimulado = '';
            _ok('Telefone atualizado para ${mascararTelefone(conta.celular)}.');
          },
          child: const Text('Salvar novo telefone'),
        ),
      ]),
      const SizedBox(height: 20),
      _secao('E-mail', mascararEmail(conta.email), [
        TextField(
          controller: novoEmail,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Novo e-mail',
            hintText: 'voce@exemplo.com',
            prefixIcon: Icon(Icons.mail_outline, color: CoresGalaxy.suave),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () {
            if (!emailValido(novoEmail.text)) {
              _falha('E-mail inválido. Confere se tem @ e final, ex.: voce@exemplo.com.');
              return;
            }
            setState(() {
              codigoEmailSimulado = _gerarCodigo();
              codigoEmail.clear();
              erro = null;
              sucesso =
                  'Simulação: código do novo e-mail é $codigoEmailSimulado. Nada foi enviado de verdade.';
            });
          },
          child: const Text('Enviar código pro novo e-mail'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: codigoEmail,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(labelText: 'Código do e-mail'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            if (codigoEmailSimulado.isEmpty ||
                codigoEmail.text.trim() != codigoEmailSimulado) {
              _falha('Código do e-mail não confere. Envia um código novo e tenta de novo.');
              return;
            }
            conta.atualizarEmail(novoEmail.text.trim());
            codigoEmailSimulado = '';
            _ok('E-mail atualizado para ${mascararEmail(conta.email)}.');
          },
          child: const Text('Salvar novo e-mail'),
        ),
      ]),
      const SizedBox(height: 20),
      _secao(
          'Data de nascimento',
          conta.dataNascimento == null
              ? 'não informada neste teste'
              : formatarData(conta.dataNascimento!), [
        const Text(
            'Data de nascimento é dado de identidade. Nesta versão de teste você altera confirmando a senha atual; na conta real pode ser pedido documento. Ela fica só na memória e não entra no cache do aparelho.',
            style: TextStyle(color: CoresGalaxy.suave, height: 1.45)),
        const SizedBox(height: 16),
        TextField(
          controller: nascimento,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nova data de nascimento',
            hintText: '15/06/2000',
            helperText: 'Dia/mês/ano. Precisa ter 18 anos ou mais.',
            prefixIcon: Icon(Icons.cake_outlined, color: CoresGalaxy.suave),
          ),
        ),
        const SizedBox(height: 12),
        _CampoSenha(controller: senhaAtual, label: 'Senha atual pra confirmar'),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            final data = lerDataNascimento(nascimento.text);
            final problema = erroDataNascimento(data);
            if (problema != null) {
              _falha(problema);
              return;
            }
            if (conta.senhaHash.isNotEmpty &&
                conta.senhaHash != hashSimples(senhaAtual.text)) {
              _falha('Senha atual não confere. Confere e tenta de novo.');
              return;
            }
            conta.atualizarDataNascimento(data!);
            _ok('Data de nascimento atualizada para ${formatarData(data)} neste teste.');
          },
          child: const Text('Salvar data de nascimento'),
        ),
      ]),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TrocarSenhaPage())),
        icon: const Icon(Icons.lock_outline),
        label: const Text('Trocar senha'),
      ),
    ]);
  }
}
