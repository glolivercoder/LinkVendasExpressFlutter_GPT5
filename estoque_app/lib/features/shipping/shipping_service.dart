import 'dart:math';

class ShippingQuote {
  ShippingQuote({required this.provider, required this.price, required this.deadlineDays});
  final String provider;
  final double price;
  final int deadlineDays;
}

abstract class ShippingService {
  Future<ShippingQuote> getQuote({required double weightKg, required double lengthCm, required String postalCode});
}

class CorreiosService implements ShippingService {
  @override
  Future<ShippingQuote> getQuote({required double weightKg, required double lengthCm, required String postalCode}) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final base = 12.9 + weightKg * 4 + max(0, lengthCm - 20) * 0.1;
    return ShippingQuote(provider: 'Correios', price: double.parse(base.toStringAsFixed(2)), deadlineDays: 5 + (weightKg > 5 ? 2 : 0));
  }
}

class MelhorEnvioService implements ShippingService {
  @override
  Future<ShippingQuote> getQuote({required double weightKg, required double lengthCm, required String postalCode}) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final base = 10.5 + weightKg * 4.5 + max(0, lengthCm - 18) * 0.12;
    return ShippingQuote(provider: 'MelhorEnvio', price: double.parse(base.toStringAsFixed(2)), deadlineDays: 4 + (lengthCm > 50 ? 2 : 0));
  }
}


