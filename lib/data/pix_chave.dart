// Autodetectação de chave Pix (simulada nesta versão de teste).
//
// Digitou/colou a chave -> detecta o tipo (CPF, CNPJ, e-mail,
// telefone ou aleatória), valida o formato/dígito verificador e,
// se a chave estiver no diretório FICTÍCIO de exemplos abaixo,
// mostra quem recebe (nome, CPF/CNPJ mascarado e instituição)
// antes de confirmar.
//
// No produto real, essa consulta é feita no DICT (diretório de
// identificadores do Pix) pelo parceiro autorizado, no servidor —
// nunca inventando destinatário no aparelho. Chave válida mas
// desconhecida aqui NÃO ganha nome inventado: a tela avisa pra
// conferir e deixa preencher nome/instituição manualmente.

class DestinatarioPix {
  const DestinatarioPix(this.nome, this.docMascarado, this.instituicao);
  final String nome;
  final String docMascarado;
  final String instituicao;
}

class DeteccaoPix {
  const DeteccaoPix({
    required this.tipo,
    required this.valida,
    this.erro = '',
    this.destinatario,
  });

  /// 'CPF', 'CNPJ', 'E-mail', 'Telefone', 'Aleatória' ou '' (vazia).
  final String tipo;
  final bool valida;
  final String erro;

  /// Só vem preenchido se a chave está no diretório fictício.
  final DestinatarioPix? destinatario;

  bool get conhecida => destinatario != null;
  String get rotulo => tipo.isEmpty ? 'Chave Pix' : 'Chave $tipo';
}

// Diretório fictício de exemplos, só pra testar a detecção.
// Nenhuma pessoa/empresa real: nomes e instituições de exemplo,
// documentos de teste com dígito verificador válido.
const _diretorioFicticio = <String, DestinatarioPix>{
  '11144477735': DestinatarioPix(
      'Maria Exemplo', '***.444.777-**', 'Banco Exemplo S.A. (fictício)'),
  '11222333000181': DestinatarioPix(
      'Loja Exemplo LTDA', '**.***.333/****-**', 'Banco Exemplo S.A. (fictício)'),
  'maria.exemplo@teste.com': DestinatarioPix(
      'Maria Exemplo', '***.444.777-**', 'Banco Exemplo S.A. (fictício)'),
  '21999990000': DestinatarioPix(
      'João Exemplo', '***.123.456-**', 'Banco Exemplo S.A. (fictício)'),
  '123e4567-e89b-12d3-a456-426614174000': DestinatarioPix(
      'Ana Exemplo', '***.654.321-**', 'Banco Exemplo S.A. (fictício)'),
};

/// Chaves de exemplo mostradas na tela pra testar a detecção.
const exemplosChavePix =
    'Testa a detecção com: maria.exemplo@teste.com, (21) 99999-0000 '
    'ou o CPF de teste 111.444.777-35.';

bool _cpfOk(String d) {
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

bool _cnpjOk(String d) {
  if (d.length != 14 || RegExp(r'^(\d)\1{13}$').hasMatch(d)) return false;
  int dv(List<int> pesos) {
    var soma = 0;
    for (var i = 0; i < pesos.length; i++) {
      soma += int.parse(d[i]) * pesos[i];
    }
    final resto = soma % 11;
    return resto < 2 ? 0 : 11 - resto;
  }

  return dv(const [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]) == int.parse(d[12]) &&
      dv(const [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]) == int.parse(d[13]);
}

bool _telefoneOk(String d) {
  // d sem o 55: DDD (11-99) + 9 + 8 dígitos (celular) ou 8 (fixo).
  if (d.length != 10 && d.length != 11) return false;
  final ddd = int.parse(d.substring(0, 2));
  if (ddd < 11 || ddd > 99) return false;
  if (d.length == 11 && d[2] != '9') return false;
  return true;
}

DeteccaoPix detectarChavePix(String entrada) {
  final t = entrada.trim();
  if (t.isEmpty) return const DeteccaoPix(tipo: '', valida: false);
  final minuscula = t.toLowerCase();

  // E-mail
  if (t.contains('@')) {
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(t);
    return DeteccaoPix(
      tipo: 'E-mail',
      valida: ok,
      erro: ok ? '' : 'Esse e-mail parece incompleto. Confere a chave.',
      destinatario: ok ? _diretorioFicticio[minuscula] : null,
    );
  }

  // Aleatória (UUID)
  if (RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')
      .hasMatch(t)) {
    return DeteccaoPix(
      tipo: 'Aleatória',
      valida: true,
      destinatario: _diretorioFicticio[minuscula],
    );
  }

  final d = t.replaceAll(RegExp(r'\D'), '');
  final formatadoTelefone = t.contains('(') || t.startsWith('+');

  // Telefone com código do país: +55 DDD número
  if ((d.length == 12 || d.length == 13) && d.startsWith('55')) {
    final nacional = d.substring(2);
    final ok = _telefoneOk(nacional);
    return DeteccaoPix(
      tipo: 'Telefone',
      valida: ok,
      erro: ok ? '' : 'Telefone inválido: confere DDD e número.',
      destinatario: ok ? _diretorioFicticio[nacional] : null,
    );
  }

  // CNPJ: 14 dígitos
  if (d.length == 14) {
    final ok = _cnpjOk(d);
    return DeteccaoPix(
      tipo: 'CNPJ',
      valida: ok,
      erro: ok ? '' : 'CNPJ inválido: confere os números da chave.',
      destinatario: ok ? _diretorioFicticio[d] : null,
    );
  }

  // 11 dígitos: CPF ou celular. Formatado como telefone ou
  // padrão DDD+9 sem CPF válido -> telefone; CPF válido -> CPF.
  if (d.length == 11) {
    if (!formatadoTelefone && _cpfOk(d)) {
      return DeteccaoPix(
          tipo: 'CPF', valida: true, destinatario: _diretorioFicticio[d]);
    }
    if (_telefoneOk(d)) {
      return DeteccaoPix(
          tipo: 'Telefone',
          valida: true,
          destinatario: _diretorioFicticio[d]);
    }
    return const DeteccaoPix(
        tipo: 'CPF',
        valida: false,
        erro: 'Chave inválida: não é um CPF nem um telefone válido. '
            'Confere os números.');
  }

  // 10 dígitos: telefone fixo com DDD
  if (d.length == 10) {
    final ok = _telefoneOk(d);
    return DeteccaoPix(
      tipo: 'Telefone',
      valida: ok,
      erro: ok ? '' : 'Telefone inválido: confere o DDD.',
      destinatario: ok ? _diretorioFicticio[d] : null,
    );
  }

  return const DeteccaoPix(
      tipo: '',
      valida: false,
      erro: 'Não reconheci essa chave. Usa CPF, CNPJ, e-mail, '
          'telefone com DDD ou chave aleatória.');
}

/// Documento mascarado pra chave quando não há destinatário
/// detectado/manual: CPF/CNPJ da própria chave, mascarado.
String docMascaradoDaChave(String entrada) {
  final d = entrada.replaceAll(RegExp(r'\D'), '');
  if (d.length == 11) return '***.${d.substring(3, 6)}.${d.substring(6, 9)}-**';
  if (d.length == 14) return '**.***.${d.substring(5, 8)}/****-**';
  return '***.***.***-**';
}
