
import 'package:decimal/decimal.dart';

import '../models/money.dart';
import '../models/pricing_quote.dart';

class PricingInput {
  /// Base box/board cost per box before printing and GST.
  final Decimal boxBaseCostPerBox;
  final int quantity;
  /// Number of printed sides/faces (0-4).
  final int printedSides;
  /// Admin-managed rate per printed side (default 2.00 INR).
  final Decimal printRatePerSide;
  final Decimal gstPercent;
  final bool applyGstToShipping;
  /// Shipping/Porter total for the order (not per box).
  final Decimal shippingOrPorterTotal;
  /// Weight per box in kg (exact/Decimal).
  final Decimal weightPerBoxKg;

  const PricingInput({
    required this.boxBaseCostPerBox,
    required this.quantity,
    required this.printedSides,
    required this.printRatePerSide,
    required this.gstPercent,
    required this.applyGstToShipping,
    required this.shippingOrPorterTotal,
    required this.weightPerBoxKg,
  });
}

class PricingEngine {
  static final Decimal defaultPrintRatePerSide = Decimal.parse('2.00');

  /// Computes a quote using exact Decimal math.
  ///
  /// Printing rule: printedSides * printRatePerSide * quantity.
  /// GST is applied to box+print subtotal and optionally to shipping/porter.
  static PricingQuote quote(PricingInput input) {
    if (input.quantity < 0) {
      throw ArgumentError('quantity cannot be negative');
    }
    if (input.printedSides < 0 || input.printedSides > 4) {
      throw ArgumentError('printedSides must be between 0 and 4');
    }
    if (input.printRatePerSide < Money.zero) {
      throw ArgumentError('printRatePerSide cannot be negative');
    }
    if (input.gstPercent < Money.zero) {
      throw ArgumentError('gstPercent cannot be negative');
    }
    if (input.boxBaseCostPerBox < Money.zero) {
      throw ArgumentError('boxBaseCostPerBox cannot be negative');
    }
    if (input.shippingOrPorterTotal < Money.zero) {
      throw ArgumentError('shippingOrPorterTotal cannot be negative');
    }
    if (input.weightPerBoxKg < Money.zero) {
      throw ArgumentError('weightPerBoxKg cannot be negative');
    }

    final qty = Decimal.fromInt(input.quantity);
    final sides = Decimal.fromInt(input.printedSides);
    final boxSubtotal = input.boxBaseCostPerBox * qty;
    final printTotal = sides * input.printRatePerSide * qty;
    final taxable = boxSubtotal + printTotal;
    final gstOnGoods = Money.percentOf(taxable, input.gstPercent);
    final gstOnShipping = input.applyGstToShipping
        ? Money.percentOf(input.shippingOrPorterTotal, input.gstPercent)
        : Money.zero;
    final gstTotal = gstOnGoods + gstOnShipping;
    final total = taxable + input.shippingOrPorterTotal + gstTotal;
    final weightKg = input.weightPerBoxKg * qty;

    return PricingQuote(
      boxPriceBeforeGst: Money.round(boxSubtotal, scale: 2),
      printCostTotal: Money.round(printTotal, scale: 2),
      shippingOrPorter: Money.round(input.shippingOrPorterTotal, scale: 2),
      gstAmount: Money.round(gstTotal, scale: 2),
      total: Money.round(total, scale: 2),
      weightKg: Money.round(weightKg, scale: 3),
      quantity: input.quantity,
      printedSides: input.printedSides,
      printRatePerSide: Money.round(input.printRatePerSide, scale: 2),
    );
  }
}
