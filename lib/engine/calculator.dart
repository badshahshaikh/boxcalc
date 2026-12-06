import '../models/box_spec.dart';
import '../models/breakdown.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import 'validation.dart';

/// Pure calculation engine. Every rate, factor, percentage, divisor and
/// allowance is read from [settings]; there are no business literals here.
CalculationResult calculate(BoxSpec spec, AppSettings settings) {
  validateCalculation(spec, settings);

  final units = settings.units;
  final scale = spec.unit == DimensionUnit.inch ? units.mmPerInch : 1.0;
  final lengthMm = spec.length * scale;
  final widthMm = spec.width * scale;
  final heightMm = spec.height * scale;

  final allowed = settings.rsc;
  final glueFlap = allowed.glueFlapFor(spec.grade);
  final creaseAllowance =
      allowed.creaseAllowancePerCreaseMm * allowed.lengthCreaseCount;
  final blankLengthMm = 2 * (lengthMm + widthMm) + glueFlap + creaseAllowance;
  final blankWidthMm = heightMm + widthMm + allowed.widthAllowanceMm;
  final areaM2 = blankLengthMm * blankWidthMm / units.sqMmPerSqM;

  final layers = _layers(spec, settings, areaM2, units);
  final boardGsm =
      layers.fold<double>(0, (sum, layer) => sum + layer.effectiveGsm);
  final weightPerBoxKg =
      layers.fold<double>(0, (sum, layer) => sum + layer.weightKg);
  final materialCost = layers.fold<double>(0, (sum, layer) => sum + layer.cost);

  final slab = settings.wastageFor(spec.quantity)!;
  final wastageFraction = slab.percent / units.percentDivisor;
  final materialAfterWastage = materialCost / (1 - wastageFraction);
  final wastageAmount = materialAfterWastage - materialCost;

  final conversion = _conversion(settings, weightPerBoxKg);
  final packing = _percentOrAmount(settings.packing, materialAfterWastage, units);
  final overhead =
      _percentOrAmount(settings.overhead, materialAfterWastage, units);
  final setupPerBox = settings.setupCostPerOrder / spec.quantity;
  final printing = _printing(spec, settings);
  final costPerBox = materialAfterWastage +
      conversion.cost +
      packing.cost +
      overhead.cost +
      setupPerBox +
      printing.totalPerBox;

  final pricing = settings.pricing;
  final pricingPercent = pricing.mode == PricingMode.markup
      ? pricing.markupPercent
      : pricing.grossMarginPercent;
  final pricingBase = settings.applyMarkupToPrinting
      ? costPerBox
      : costPerBox - printing.totalPerBox;
  final pricedBase = pricing.mode == PricingMode.markup
      ? pricingBase * (1 + pricingPercent / units.percentDivisor)
      : pricingBase / (1 - pricingPercent / units.percentDivisor);
  final priceBeforeGst = settings.applyMarkupToPrinting
      ? pricedBase
      : pricedBase + printing.totalPerBox;
  final pricingAdjustment = priceBeforeGst - costPerBox;

  final shipping = settings.shipping;
  final volumetricWeightKg = (lengthMm * widthMm * heightMm /
          units.cubicMmPerCubicCm) /
      shipping.volumetricDivisorCm3PerKg;
  final chargeableWeightKg =
      shipping.volumetricEnabled ? volumetricWeightKg : weightPerBoxKg;
  final city = shipping.cities.firstWhere((c) => c.name == spec.city);
  final shippingPerBox = chargeableWeightKg * city.ratePerKg;

  final gstRate = settings.gstPercent / units.percentDivisor;
  final gstOnBox = priceBeforeGst * gstRate;
  final gstOnShipping =
      settings.applyGstToShipping ? shippingPerBox * gstRate : 0.0;
  final gstTotal = gstOnBox + gstOnShipping;
  final priceWithGst = priceBeforeGst + gstTotal;
  final orderTotal = (priceWithGst + shippingPerBox) * spec.quantity;

  return CalculationResult(
    spec: spec,
    lengthMm: lengthMm,
    widthMm: widthMm,
    heightMm: heightMm,
    blankLengthMm: blankLengthMm,
    blankWidthMm: blankWidthMm,
    areaM2: areaM2,
    boardGsm: boardGsm,
    layers: layers,
    weightPerBoxKg: weightPerBoxKg,
    materialCost: materialCost,
    wastageSlab: slab,
    wastageFraction: wastageFraction,
    wastageAmount: wastageAmount,
    materialAfterWastage: materialAfterWastage,
    conversionMode: settings.conversion.mode,
    conversionBasis: conversion.basis,
    conversionRate: conversion.rate,
    conversionCost: conversion.cost,
    packingBasis: packing.basis,
    packingCost: packing.cost,
    overheadBasis: overhead.basis,
    overheadCost: overhead.cost,
    setupPerBox: setupPerBox,
    printPerPieceCharge: printing.perPieceCharge,
    printSetupPerBox: printing.setupPerBox,
    printCostPerBox: printing.totalPerBox,
    printBelowMinimum: printing.belowMinimum,
    printMinimumQuantity: printing.minimumQuantity,
    printSmallOrderPremiumPercent: printing.smallOrderPremiumPercent,
    costPerBox: costPerBox,
    pricingMode: pricing.mode,
    pricingPercent: pricingPercent,
    markupAppliedToPrinting: settings.applyMarkupToPrinting,
    pricingAdjustment: pricingAdjustment,
    priceBeforeGst: priceBeforeGst,
    actualWeightKg: weightPerBoxKg,
    volumetricWeightKg: volumetricWeightKg,
    chargeableWeightKg: chargeableWeightKg,
    volumetricUsed: shipping.volumetricEnabled,
    city: city.name,
    cityRate: city.ratePerKg,
    shippingPerBox: shippingPerBox,
    gstShippingApplied: settings.applyGstToShipping,
    gstPercent: settings.gstPercent,
    gstOnBox: gstOnBox,
    gstOnShipping: gstOnShipping,
    gstTotal: gstTotal,
    priceWithGst: priceWithGst,
    orderTotal: orderTotal,
  );
}

List<MaterialLayer> _layers(
  BoxSpec spec,
  AppSettings settings,
  double areaM2,
  UnitsSettings units,
) {
  final layers = <MaterialLayer>[];

  void add(String name, double nominalGsm, double effectiveGsm, double rate) {
    layers.add(
      MaterialLayer(
        name: name,
        nominalGsm: nominalGsm,
        effectiveGsm: effectiveGsm,
        weightKg: areaM2 * effectiveGsm / units.gramsPerKg,
        ratePerKg: rate,
      ),
    );
  }

  if (spec.grade == BoardGrade.mono) {
    add('Mono layer', settings.mono.gsm, settings.mono.gsm, settings.mono.ratePerKg);
    return layers;
  }

  final profile = settings.qualityProfiles[spec.quality]!;
  final takeUp = settings.fluteTakeUp[profile.fluteType]!;
  final linerCount = (spec.grade.plyCount + 1) ~/ 2;
  final fluteCount = (spec.grade.plyCount - 1) ~/ 2;
  final outerRate = settings.paper.rateFor(spec.color, quality: spec.quality);
  final innerRate = settings.paper.kraftRateFor(spec.quality);

  for (var index = 0; index < linerCount; index++) {
    final isOuter = index == 0;
    add(
      isOuter ? 'Outer liner (${spec.color.label})' : 'Inner liner $index',
      profile.linerGsm,
      profile.linerGsm,
      isOuter ? outerRate : innerRate,
    );
  }
  for (var index = 0; index < fluteCount; index++) {
    add(
      'Flute ${index + 1} (${profile.fluteType.label})',
      profile.flutingGsm,
      profile.flutingGsm * takeUp,
      settings.paper.fluting,
    );
  }
  add('Adhesive', profile.adhesiveGsm, profile.adhesiveGsm, settings.paper.adhesive);
  return layers;
}

({String basis, double rate, double cost}) _conversion(
  AppSettings settings,
  double weightPerBoxKg,
) {
  final conversion = settings.conversion;
  return switch (conversion.mode) {
    ConversionMode.perKg => (
        basis: '${q4(weightPerBoxKg)} kg × ${money(conversion.perKgRate)}/kg',
        rate: conversion.perKgRate,
        cost: weightPerBoxKg * conversion.perKgRate,
      ),
    ConversionMode.perSheet => (
        basis: 'one blank sheet × ${money(conversion.perSheetRate)}',
        rate: conversion.perSheetRate,
        cost: conversion.perSheetRate,
      ),
    ConversionMode.perBox => (
        basis: 'one box × ${money(conversion.perBoxRate)}',
        rate: conversion.perBoxRate,
        cost: conversion.perBoxRate,
      ),
  };
}

({String basis, double cost}) _percentOrAmount(
  PercentOrAmount value,
  double materialAfterWastage,
  UnitsSettings units,
) {
  if (value.mode == CostMode.amount) {
    return (
      basis: 'flat ${money(value.amountPerBox)} per box',
      cost: value.amountPerBox,
    );
  }
  return (
    basis: '${q(value.percent)}% of material after wastage '
        '(${money(materialAfterWastage)})',
    cost: materialAfterWastage * value.percent / units.percentDivisor,
  );
}

({
  double perPieceCharge,
  double setupPerBox,
  double totalPerBox,
  bool belowMinimum,
  int minimumQuantity,
  double smallOrderPremiumPercent,
}) _printing(BoxSpec spec, AppSettings settings) {
  if (spec.printMethod == PrintMethod.none) {
    return (
      perPieceCharge: 0.0,
      setupPerBox: 0.0,
      totalPerBox: 0.0,
      belowMinimum: false,
      minimumQuantity: 0,
      smallOrderPremiumPercent: 0.0,
    );
  }

  final method = settings.printing.method(spec.printMethod);
  final coverage = settings.printing.coverageMultiplier(spec.printCoverage);
  final colours = spec.printMethod.usesColours ? spec.printColours : 1;
  final faces = settings.printing.chargePerFace ? spec.printFaces : 1;

  var perPieceCharge =
      (method.basePerPiece + method.extraPerColour * (colours - 1)) *
          coverage *
          faces;
  final belowMinimum =
      method.minimumQuantity > 0 && spec.quantity < method.minimumQuantity;
  if (belowMinimum) {
    perPieceCharge *=
        1 + method.smallOrderPremiumPercent / settings.units.percentDivisor;
  }
  final setupPerBox = (method.plateCostPerColour * colours) / spec.quantity;

  return (
    perPieceCharge: perPieceCharge,
    setupPerBox: setupPerBox,
    totalPerBox: perPieceCharge + setupPerBox,
    belowMinimum: belowMinimum,
    minimumQuantity: method.minimumQuantity,
    smallOrderPremiumPercent: method.smallOrderPremiumPercent,
  );
}
