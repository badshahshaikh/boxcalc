
import 'package:boxtrack/domain/pricing/pricing_engine.dart';
import 'package:boxtrack/domain/models/money.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PricingEngine', () {
    test('calculates print cost as printedSides * ratePerSide * quantity', () {
      final quote = PricingEngine.quote(PricingInput(
        boxBaseCostPerBox: Decimal.parse('100'),
        quantity: 100,
        printedSides: 2,
        printRatePerSide: Decimal.parse('2.00'),
        gstPercent: Decimal.parse('5'),
        applyGstToShipping: false,
        shippingOrPorterTotal: Decimal.zero,
        weightPerBoxKg: Decimal.parse('0.5'),
      ));

      expect(quote.printCostTotal, Decimal.parse('400.00')); // 2 * 2 * 100
      expect(quote.boxPriceBeforeGst, Decimal.parse('10000.00'));
      expect(quote.gstAmount, Decimal.parse('520.00')); // 5% of 10400
      expect(quote.total, Decimal.parse('10920.00'));
      expect(quote.weightKg, Decimal.parse('50.000'));
    });

    test('uses admin-managed print rate per side', () {
      final quote = PricingEngine.quote(PricingInput(
        boxBaseCostPerBox: Decimal.parse('10'),
        quantity: 10,
        printedSides: 1,
        printRatePerSide: Decimal.parse('3.50'),
        gstPercent: Decimal.zero,
        applyGstToShipping: false,
        shippingOrPorterTotal: Decimal.zero,
        weightPerBoxKg: Decimal.zero,
      ));

      expect(quote.printCostTotal, Decimal.parse('35.00'));
      expect(quote.total, Decimal.parse('135.00'));
    });

    test('applies GST to shipping/porter when enabled', () {
      final quote = PricingEngine.quote(PricingInput(
        boxBaseCostPerBox: Decimal.parse('100'),
        quantity: 1,
        printedSides: 0,
        printRatePerSide: Decimal.parse('2.00'),
        gstPercent: Decimal.parse('18'),
        applyGstToShipping: true,
        shippingOrPorterTotal: Decimal.parse('50'),
        weightPerBoxKg: Decimal.one,
      ));

      expect(quote.gstAmount, Decimal.parse('27.00')); // 18 on box + 9 on shipping
      expect(quote.total, Decimal.parse('177.00'));
    });

    test('rejects invalid printed sides', () {
      expect(
        () => PricingEngine.quote(PricingInput(
          boxBaseCostPerBox: Decimal.one,
          quantity: 1,
          printedSides: 5,
          printRatePerSide: Decimal.parse('2.00'),
          gstPercent: Decimal.zero,
          applyGstToShipping: false,
          shippingOrPorterTotal: Decimal.zero,
          weightPerBoxKg: Decimal.zero,
        )),
        throwsArgumentError,
      );
    });

    test('Money.round uses half-up rounding', () {
      expect(Money.round(Decimal.parse('1.005'), scale: 2), Decimal.parse('1.01'));
      expect(Money.round(Decimal.parse('1.004'), scale: 2), Decimal.parse('1.00'));
    });
  });
}
