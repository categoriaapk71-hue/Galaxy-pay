// Core: validação pura, sem UI (flutter-architecting-apps: lógica fora dos widgets).
import 'dart:math';

/// Regra obrigatória da senha Galaxy Pay:
/// primeira letra maiúscula, resto das letras minúsculo,
/// pelo menos um número e um símbolo, mínimo 8 caracteres.
/// Ex.: Galaxy123!
bool senhaValida(String s) {
  if (s.length < 8) return false;
  if (!RegExp(r'^[A-ZÀ-ÖØ-Þ]').hasMatch(s)) return false;
  final resto = s.substring(1);
  if (RegExp(r'[A-ZÀ-ÖØ-Þ]').hasMatch(resto)) return false;
  return RegExp(r'[a-zà-öø-ÿ]').hasMatch(resto) &&
      RegExp(r'[0-9]').hasMatch(s) &&
      RegExp(r'[^A-Za-zÀ-ÖØ-öø-ÿ0-9]').hasMatch(s);
}

const regraSenhaTexto =
    'Senha: primeira letra maiúscula, resto minúsculo, com número e símbolo. Ex.: Galaxy123!';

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

bool emailValido(String s) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(s.trim());

/// Celular brasileiro com DDD: 11 dígitos, DDD válido e 9 na frente
/// do número. Aceita também fixo de 10 dígitos pra contato.
bool celularValido(String s) {
  final d = s.replaceAll(RegExp(r'\D'), '');
  if (d.length != 10 && d.length != 11) return false;
  final ddd = int.tryParse(d.substring(0, 2)) ?? 0;
  if (ddd < 11 || ddd > 99) return false;
  if (d.length == 11 && d[2] != '9') return false;
  return !RegExp(r'^(\d)\1+$').hasMatch(d);
}

String formatarCelular(String s) {
  final d = s.replaceAll(RegExp(r'\D'), '');
  if (d.length == 11) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
  }
  if (d.length == 10) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
  }
  return s.trim();
}

String mascararEmail(String? v) {
  final t = (v ?? '').trim();
  if (!t.contains('@')) return 'e-mail cadastrado •••';
  final partes = t.split('@');
  final inicio = partes.first.isEmpty ? '•' : partes.first[0];
  return '$inicio•••@${partes.last}';
}

String mascararTelefone(String? v) {
  final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
  if (d.length < 10) return 'telefone cadastrado •••';
  return '(${d.substring(0, 2)}) •••••-${d.substring(d.length - 4)}';
}

/// Lê dd/mm/aaaa de verdade (31/02 não passa).
DateTime? lerDataNascimento(String s) {
  final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(s.trim());
  if (m == null) return null;
  final dia = int.parse(m.group(1)!);
  final mes = int.parse(m.group(2)!);
  final ano = int.parse(m.group(3)!);
  final data = DateTime(ano, mes, dia);
  if (data.year != ano || data.month != mes || data.day != dia) return null;
  return data;
}

String? erroDataNascimento(DateTime? data, {DateTime? hoje}) {
  if (data == null) return 'Digita a data no formato dia/mês/ano. Ex.: 15/06/2000.';
  final agora = hoje ?? DateTime.now();
  final hojeSemHora = DateTime(agora.year, agora.month, agora.day);
  if (data.isAfter(hojeSemHora)) {
    return 'Data de nascimento não pode ser no futuro.';
  }
  var idade = hojeSemHora.year - data.year;
  if (hojeSemHora.month < data.month ||
      (hojeSemHora.month == data.month && hojeSemHora.day < data.day)) {
    idade--;
  }
  if (idade < 18) return 'Pra abrir conta na Galaxy Pay precisa ter 18 anos ou mais.';
  if (idade > 120) return 'Confere o ano de nascimento e tenta de novo.';
  return null;
}

String formatarData(DateTime d) {
  String dois(int v) => v.toString().padLeft(2, '0');
  return '${dois(d.day)}/${dois(d.month)}/${d.year}';
}
