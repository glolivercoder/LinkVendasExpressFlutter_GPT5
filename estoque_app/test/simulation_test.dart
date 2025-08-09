import 'package:flutter_test/flutter_test.dart';
import 'package:estoque_app/features/shipping/shipping_service.dart';

void main() {
  test('Simulação de fretes retorna dentro de faixas esperadas', () async {
    final correios = CorreiosService();
    final melhorEnvio = MelhorEnvioService();

    final q1 = await correios.getQuote(weightKg: 2.0, lengthCm: 30, postalCode: '01001-000');
    final q2 = await melhorEnvio.getQuote(weightKg: 2.0, lengthCm: 30, postalCode: '01001-000');

    expect(q1.price, greaterThan(10));
    expect(q2.price, greaterThan(9));
    expect(q1.deadlineDays, inInclusiveRange(3, 12));
    expect(q2.deadlineDays, inInclusiveRange(3, 12));
  });
}


