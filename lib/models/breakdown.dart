import 'package:intl/intl.dart';
import 'box_spec.dart';
import 'enums.dart';
import 'settings.dart';

/// One paper/adhesive layer of the board. [effectiveGsm] already includes the
/// flute take-up factor where applicable.
class MaterialLayer {
  final String name;
  final double nominalGsm;
  final double effectiveGsm;
  final double weightKg;
  final double ratePerKg;

  const MaterialLayer({
    required this.name,
    required this.nominalGsm,
    required this.effectiveGsm,
    required this.weightKg,
    required this.ratePerKg,
  });

  double get cost => weightKg * ratePerKg;
}

class BreakdownLine {
  final String label;
  final String detail;
  final String value;

  const BreakdownLine(this.label, this.detail, this.value);
}

class BreakdownSection {
  final String title;
  final List<BreakdownLine> lines;

  const BreakdownSection(this.title, this.lines);
}

/// Every intermediate value is kept so the result card can show the full trail.
class CalculationResult {
  final BoxSpec spec;

  final double lengthMm;
  final double widthMm;
  final double heightMm;
  final double blankLengthMm;
  final double blankWidthMm;
  final double areaM2;

  final double boardGsm;
  final List<MaterialLayer> layers;
  final double weightPerBoxKg;

  final double materialCost;
  final WastageSlab wastageSlab;
  final double wastageFraction;
  final double wastageAmount;
  final double materialAfterWastage;

  final ConversionMode conversionMode;
  final String conversionBasis;
  final double conversionRate;
  final double conversionCost;

  final String packingBasis;
  final double packingCost;
  final String overheadBasis;
  final double overheadCost;
  final double setupPerBox;
  final double printPerPieceCharge;
  final double printSetupPerBox;
  final double printCostPerBox;
  final bool printBelowMinimum;
  final int printMinimumQuantity;
  final double printSmallOrderPremiumPercent;
  final double costPerBox;

  final PricingMode pricingMode;
  final double pricingPercent;
  final bool markupAppliedToPrinting;
  final double pricingAdjustment;
  final double priceBeforeGst;

  final double actualWeightKg;
  final double volumetricWeightKg;
  final double chargeableWeightKg;
  final bool volumetricUsed;
  final String city;
  final double cityRate;
  final double shippingPerBox;

  final bool gstShippingApplied;
  final double gstPercent;
  final double gstOnBox;
  final double gstOnShipping;
  final double gstTotal;
  final double priceWithGst;

  final double orderTotal;

  const CalculationResult({
    required this.spec,
    required this.lengthMm,
    required this.widthMm,
    required this.heightMm,
    required this.blankLengthMm,
    required this.blankWidthMm,
    required this.areaM2,
    required this.boardGsm,
    required this.layers,
    required this.weightPerBoxKg,
    required this.materialCost,
    required this.wastageSlab,
    required this.wastageFraction,
    required this.wastageAmount,
    required this.materialAfterWastage,
    required this.conversionMode,
    required this.conversionBasis,
    required this.conversionRate,
    required this.conversionCost,
    required this.packingBasis,
    required this.packingCost,
    required this.overheadBasis,
    required this.overheadCost,
    required this.setupPerBox,
    required this.printPerPieceCharge,
    required this.printSetupPerBox,
    required this.printCostPerBox,
    required this.printBelowMinimum,
    required this.printMinimumQuantity,
    required this.printSmallOrderPremiumPercent,
    required this.costPerBox,
    required this.pricingMode,
    required this.pricingPercent,
    required this.markupAppliedToPrinting,
    required this.pricingAdjustment,
    required this.priceBeforeGst,
    required this.actualWeightKg,
    required this.volumetricWeightKg,
    required this.chargeableWeightKg,
    required this.volumetricUsed,
    required this.city,
    required this.cityRate,
    required this.shippingPerBox,
    required this.gstShippingApplied,
    required this.gstPercent,
    required this.gstOnBox,
    required this.gstOnShipping,
    required this.gstTotal,
    required this.priceWithGst,
    required this.orderTotal,
  });

  List<BreakdownSection> get sections => [
        BreakdownSection('Blank & area', [
          BreakdownLine(
            'Internal size (mm)',
            '${q(lengthMm)} × ${q(widthMm)} × ${q(heightMm)} mm',
            'L × W × H',
          ),
          BreakdownLine(
            'Blank length',
            '2 × (L + W) + glue flap + ${spec.grade.plyCount}-ply creases',
            '${q(blankLengthMm)} mm',
          ),
          BreakdownLine(
            'Blank width',
            'H + W + width allowance (outer flaps = W/2 each)',
            '${q(blankWidthMm)} mm',
          ),
          BreakdownLine(
            'Sheet area',
            '${q(blankLengthMm)} × ${q(blankWidthMm)} / area divisor',
            '${q4(areaM2)} m²',
          ),
        ]),
        BreakdownSection('Board composition', [
          ...layers.map(
            (layer) => BreakdownLine(
              layer.name,
              '${q(layer.nominalGsm)} gsm'
                  '${layer.effectiveGsm == layer.nominalGsm ? '' : ' × take-up = ${q(layer.effectiveGsm)} gsm'}'
                  ' · ${q4(layer.weightKg)} kg × ${money(layer.ratePerKg)}/kg',
              money(layer.cost),
            ),
          ),
          BreakdownLine(
            'Board GSM',
            'sum of effective layer GSM',
            '${q(boardGsm)} gsm',
          ),
          BreakdownLine(
            'Weight per box',
            'area × effective GSM / gram divisor, summed over layers',
            '${q4(weightPerBoxKg)} kg',
          ),
        ]),
        BreakdownSection('Material & wastage', [
          BreakdownLine(
            'Material cost',
            'sum of layer weight × layer rate',
            money(materialCost),
          ),
          BreakdownLine(
            'Wastage slab',
            'quantity ${wastageSlab.rangeLabel}',
            '${q(wastageSlab.percent)}%',
          ),
          BreakdownLine(
            'Wastage amount',
            'material / (1 − ${q4(wastageFraction)}) − material',
            money(wastageAmount),
          ),
          BreakdownLine(
            'Material after wastage',
            'material / (1 − ${q4(wastageFraction)})',
            money(materialAfterWastage),
          ),
        ]),
        BreakdownSection('Cost build-up', [
          BreakdownLine(
            'Conversion (${conversionMode.label})',
            conversionBasis,
            money(conversionCost),
          ),
          BreakdownLine('Packing', packingBasis, money(packingCost)),
          BreakdownLine('Overhead', overheadBasis, money(overheadCost)),
          BreakdownLine(
            'Setup per box',
            'order setup / $quantity boxes',
            money(setupPerBox),
          ),
          BreakdownLine(
            'Print per box',
            spec.printMethod == PrintMethod.none
                ? 'No printing'
                : '${spec.printMethod.label}, ${spec.printColours} colour(s), ${spec.printCoverage.label} coverage, ${spec.printFaces} face(s)',
            money(printCostPerBox),
          ),
          BreakdownLine(
            'Cost per box',
            'material + conversion + packing + overhead + setup + print',
            money(costPerBox),
          ),
        ]),
        BreakdownSection('Printing', [
          BreakdownLine('Method', spec.printMethod.label, spec.printMethod.name),
          BreakdownLine(
            'Colours / coverage / faces',
            spec.printMethod == PrintMethod.none ? 'n/a' : 'as selected',
            spec.printMethod == PrintMethod.none
                ? '-'
                : '${spec.printColours} / ${spec.printCoverage.label} / ${spec.printFaces}',
          ),
          BreakdownLine(
            'Per-piece print charge',
            spec.printMethod == PrintMethod.none
                ? 'No printing'
                : 'before setup spread${printBelowMinimum ? ' (small-order premium applied)' : ''}',
            money(printPerPieceCharge),
          ),
          BreakdownLine(
            'Setup spread per box',
            spec.printMethod == PrintMethod.none
                ? 'No printing'
                : 'plate/setup cost spread over quantity',
            money(printSetupPerBox),
          ),
          BreakdownLine(
            'Total print per box',
            'per-piece charge + setup spread',
            money(printCostPerBox),
          ),
        ]),
        BreakdownSection('Price & GST', [
          BreakdownLine(
            pricingMode == PricingMode.markup ? 'Markup' : 'Gross margin',
            pricingMode == PricingMode.markup
                ? 'cost × (1 + ${q(pricingPercent)}%)'
                : 'cost ÷ (1 − ${q(pricingPercent)}%)',
            money(pricingAdjustment),
          ),
          BreakdownLine(
            'Price per box before GST',
            'cost adjusted by pricing mode',
            money(priceBeforeGst),
          ),
          BreakdownLine(
            'GST on box',
            '${q(gstPercent)}% × price before GST',
            money(gstOnBox),
          ),
          BreakdownLine(
            'GST on shipping',
            !gstShippingApplied
                ? 'not applied (settings switch is off)'
                : '${q(gstPercent)}% × shipping per box',
            money(gstOnShipping),
          ),
          BreakdownLine(
            'Total GST per box',
            'GST on box + GST on shipping',
            money(gstTotal),
          ),
          BreakdownLine(
            'Price per box with GST',
            'price before GST + total GST (shipping charged separately)',
            money(priceWithGst),
          ),
        ]),
        BreakdownSection('Shipping & order', [
          BreakdownLine(
            'Actual weight',
            'board weight per box',
            '${q4(actualWeightKg)} kg',
          ),
          BreakdownLine(
            'Volumetric weight',
            'volume / cubic divisor / volumetric divisor',
            '${q4(volumetricWeightKg)} kg',
          ),
          BreakdownLine(
            'Chargeable weight',
            volumetricUsed ? 'volumetric (switch is on)' : 'actual weight',
            '${q4(chargeableWeightKg)} kg',
          ),
          BreakdownLine(
            'City rate · $city',
            'chargeable weight × rate per kg',
            '${money(cityRate)}/kg',
          ),
          BreakdownLine(
            'Shipping per box',
            '${q4(chargeableWeightKg)} kg × ${money(cityRate)}/kg',
            money(shippingPerBox),
          ),
          BreakdownLine(
            'Order total',
            '(price with GST + shipping per box) × $quantity boxes',
            money(orderTotal),
          ),
        ]),
      ];

  int get quantity => spec.quantity;
}


final NumberFormat _inr = NumberFormat.currency(locale: 'en_IN', symbol: '\u20B9', decimalDigits: 2);
final NumberFormat _num2 = NumberFormat.decimalPattern('en_IN')..minimumFractionDigits = 0..maximumFractionDigits = 2;
final NumberFormat _num4 = NumberFormat.decimalPattern('en_IN')..minimumFractionDigits = 0..maximumFractionDigits = 4;

String money(double value) => _inr.format(value);

String q(double value) => _num2.format(value);

String q4(double value) => _num4.format(value);
