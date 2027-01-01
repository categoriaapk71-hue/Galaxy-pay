import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_pay/main.dart';

void main() {
  test('senha valida exige 8, letra, numero e simbolo', () {
    expect(senhaValida('teste123!'), isTrue);
    expect(senhaValida('curta1!'), isFalse);
    expect(senhaValida('semnumero!'), isFalse);
    expect(senhaValida('semsimbolo1'), isFalse);
  });
  test('cep valido tem 8 digitos', () {
    expect(cepValido('21061700'), isTrue);
    expect(cepValido('21061-700'), isTrue);
    expect(cepValido('123'), isFalse);
  });
  testWidgets('abre na tela de login com aviso de prototipo', (tester) async {
    await tester.pumpWidget(const GalaxyPayApp());
    expect(find.text('Entrar'), findsWidgets);
    expect(find.textContaining('Protótipo de teste'), findsOneWidget);
    expect(find.textContaining('Cobrar'), findsNothing);
  });
}
