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
