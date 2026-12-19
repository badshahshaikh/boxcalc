
import 'package:decimal/decimal.dart';
import 'money.dart';

class PricingQuote {
  final Decimal boxPriceBeforeGst;
  final Decimal printCostTotal;
  final Decimal shippingOrPorter;
  final Decimal gstAmount;
  final Decimal total;
  final Decimal weightKg;
  final int quantity;
  final int printedSides;
  final Decimal printRatePerSide;

  const PricingQuote({
    required this.boxPriceBeforeGst,
    required this.printCostTotal,
    required this.shippingOrPorter,
    required this.gstAmount,
    required this.total,
    required this.weightKg,
    required this.quantity,
    required this.printedSides,
    required this.printRatePerSide,
  });

  Decimal get unitPriceBeforeGst =>
      quantity == 0 ? Money.zero : Money.round(Money.divide(boxPriceBeforeGst, Decimal.fromInt(quantity)), scale: 4);
  Decimal get unitTotal => quantity == 0 ? Money.zero : Money.round(Money.divide(total, Decimal.fromInt(quantity)), scale: 4);

  PricingQuote rounded({int moneyScale = 2, int weightScale = 3}) {
    return PricingQuote(
      boxPriceBeforeGst: Money.round(boxPriceBeforeGst, scale: moneyScale),
      printCostTotal: Money.round(printCostTotal, scale: moneyScale),
      shippingOrPorter: Money.round(shippingOrPorter, scale: moneyScale),
      gstAmount: Money.round(gstAmount, scale: moneyScale),
      total: Money.round(total, scale: moneyScale),
      weightKg: Money.round(weightKg, scale: weightScale),
      quantity: quantity,
      printedSides: printedSides,
      printRatePerSide: Money.round(printRatePerSide, scale: moneyScale),
    );
  }

  Map<String, dynamic> toJson() => {
        'boxPriceBeforeGst': boxPriceBeforeGst.toString(),
        'printCostTotal': printCostTotal.toString(),
        'shippingOrPorter': shippingOrPorter.toString(),
        'gstAmount': gstAmount.toString(),
        'total': total.toString(),
        'weightKg': weightKg.toString(),
        'quantity': quantity,
        'printedSides': printedSides,
        'printRatePerSide': printRatePerSide.toString(),
      };

  factory PricingQuote.fromJson(Map<String, dynamic> json) {
    return PricingQuote(
      boxPriceBeforeGst: Money.dec(json['boxPriceBeforeGst'] ?? 0),
      printCostTotal: Money.dec(json['printCostTotal'] ?? 0),
      shippingOrPorter: Money.dec(json['shippingOrPorter'] ?? 0),
      gstAmount: Money.dec(json['gstAmount'] ?? 0),
      total: Money.dec(json['total'] ?? 0),
      weightKg: Money.dec(json['weightKg'] ?? 0),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      printedSides: (json['printedSides'] as num?)?.toInt() ?? 0,
      printRatePerSide: Money.dec(json['printRatePerSide'] ?? 0),
    );
  }
}
