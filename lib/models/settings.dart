import 'enums.dart';

/// Every number the engine uses lives here. There are no business rates,
/// factors, percentages, divisors or allowances anywhere in lib/engine.
class AppSettings {
  final UnitsSettings units;
  final double gstPercent;
  final bool applyGstToShipping;
  final PaperRates paper;
  final MonoSettings mono;
  final Map<Quality, QualityProfile> qualityProfiles;
  final Map<FluteType, double> fluteTakeUp;
  final RscAllowances rsc;
  final List<WastageSlab> wastageSlabs;
  final ConversionSettings conversion;
  final PercentOrAmount packing;
  final PercentOrAmount overhead;
  final double setupCostPerOrder;
  final PricingSettings pricing;
  final ShippingSettings shipping;

  const AppSettings({
    required this.units,
    required this.gstPercent,
    required this.applyGstToShipping,
    required this.paper,
    required this.mono,
    required this.qualityProfiles,
    required this.fluteTakeUp,
    required this.rsc,
    required this.wastageSlabs,
    required this.conversion,
    required this.packing,
    required this.overhead,
    required this.setupCostPerOrder,
    required this.pricing,
    required this.shipping,
  });

  AppSettings copyWith({
    UnitsSettings? units,
    double? gstPercent,
    bool? applyGstToShipping,
    PaperRates? paper,
    MonoSettings? mono,
    Map<Quality, QualityProfile>? qualityProfiles,
    Map<FluteType, double>? fluteTakeUp,
    RscAllowances? rsc,
    List<WastageSlab>? wastageSlabs,
    ConversionSettings? conversion,
    PercentOrAmount? packing,
    PercentOrAmount? overhead,
    double? setupCostPerOrder,
    PricingSettings? pricing,
    ShippingSettings? shipping,
  }) {
    return AppSettings(
      units: units ?? this.units,
      gstPercent: gstPercent ?? this.gstPercent,
      applyGstToShipping: applyGstToShipping ?? this.applyGstToShipping,
      paper: paper ?? this.paper,
      mono: mono ?? this.mono,
      qualityProfiles: qualityProfiles ?? this.qualityProfiles,
      fluteTakeUp: fluteTakeUp ?? this.fluteTakeUp,
      rsc: rsc ?? this.rsc,
      wastageSlabs: wastageSlabs ?? this.wastageSlabs,
      conversion: conversion ?? this.conversion,
      packing: packing ?? this.packing,
      overhead: overhead ?? this.overhead,
      setupCostPerOrder: setupCostPerOrder ?? this.setupCostPerOrder,
      pricing: pricing ?? this.pricing,
      shipping: shipping ?? this.shipping,
    );
  }

  /// Returns the slab that applies to [quantity], or null if the table has a
  /// gap. Validation reports gaps to the user instead of silently guessing.
  WastageSlab? wastageFor(int quantity) {
    for (final slab in wastageSlabs) {
      if (quantity >= slab.minQty &&
          (slab.maxQty == null || quantity <= slab.maxQty!)) {
        return slab;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'units': units.toJson(),
        'gstPercent': gstPercent,
        'applyGstToShipping': applyGstToShipping,
        'paper': paper.toJson(),
        'mono': mono.toJson(),
        'qualityProfiles':
            qualityProfiles.map((key, value) => MapEntry(key.name, value.toJson())),
        'fluteTakeUp': fluteTakeUp.map((key, value) => MapEntry(key.name, value)),
        'rsc': rsc.toJson(),
        'wastageSlabs': wastageSlabs.map((s) => s.toJson()).toList(),
        'conversion': conversion.toJson(),
        'packing': packing.toJson(),
        'overhead': overhead.toJson(),
        'setupCostPerOrder': setupCostPerOrder,
        'pricing': pricing.toJson(),
        'shipping': shipping.toJson(),
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      units: UnitsSettings.fromJson(_map(json, 'units')),
      gstPercent: _n(json, 'gstPercent'),
      applyGstToShipping: _b(json, 'applyGstToShipping'),
      paper: PaperRates.fromJson(_map(json, 'paper')),
      mono: MonoSettings.fromJson(_map(json, 'mono')),
      qualityProfiles: (_map(json, 'qualityProfiles')).map(
        (key, value) => MapEntry(
          parseEnum(Quality.values, key, Quality.economy),
          QualityProfile.fromJson(_asMap(value)),
        ),
      ),
      fluteTakeUp: (_map(json, 'fluteTakeUp')).map(
        (key, value) => MapEntry(
          parseEnum(FluteType.values, key, FluteType.b),
          (value as num).toDouble(),
        ),
      ),
      rsc: RscAllowances.fromJson(_map(json, 'rsc')),
      wastageSlabs: (json['wastageSlabs'] as List<dynamic>)
          .map((e) => WastageSlab.fromJson(_asMap(e)))
          .toList(),
      conversion: ConversionSettings.fromJson(_map(json, 'conversion')),
      packing: PercentOrAmount.fromJson(_map(json, 'packing')),
      overhead: PercentOrAmount.fromJson(_map(json, 'overhead')),
      setupCostPerOrder: _n(json, 'setupCostPerOrder'),
      pricing: PricingSettings.fromJson(_map(json, 'pricing')),
      shipping: ShippingSettings.fromJson(_map(json, 'shipping')),
    );
  }
}

/// Unit conversions are settings too, so the engine contains no rate literals.
class UnitsSettings {
  final double mmPerInch;
  final double sqMmPerSqM;
  final double gramsPerKg;
  final double cubicMmPerCubicCm;
  final double percentDivisor;

  const UnitsSettings({
    required this.mmPerInch,
    required this.sqMmPerSqM,
    required this.gramsPerKg,
    required this.cubicMmPerCubicCm,
    required this.percentDivisor,
  });

  UnitsSettings copyWith({
    double? mmPerInch,
    double? sqMmPerSqM,
    double? gramsPerKg,
    double? cubicMmPerCubicCm,
    double? percentDivisor,
  }) {
    return UnitsSettings(
      mmPerInch: mmPerInch ?? this.mmPerInch,
      sqMmPerSqM: sqMmPerSqM ?? this.sqMmPerSqM,
      gramsPerKg: gramsPerKg ?? this.gramsPerKg,
      cubicMmPerCubicCm: cubicMmPerCubicCm ?? this.cubicMmPerCubicCm,
      percentDivisor: percentDivisor ?? this.percentDivisor,
    );
  }

  Map<String, dynamic> toJson() => {
        'mmPerInch': mmPerInch,
        'sqMmPerSqM': sqMmPerSqM,
        'gramsPerKg': gramsPerKg,
        'cubicMmPerCubicCm': cubicMmPerCubicCm,
        'percentDivisor': percentDivisor,
      };

  factory UnitsSettings.fromJson(Map<String, dynamic> json) => UnitsSettings(
        mmPerInch: _n(json, 'mmPerInch'),
        sqMmPerSqM: _n(json, 'sqMmPerSqM'),
        gramsPerKg: _n(json, 'gramsPerKg'),
        cubicMmPerCubicCm: _n(json, 'cubicMmPerCubicCm'),
        percentDivisor: _n(json, 'percentDivisor'),
      );
}

/// Paper prices per kg. Brown outer liner uses kraft; inner liners always use
/// kraft. White and red rates apply to the outer liner of that colour.
class PaperRates {
  final double kraftLiner;
  final double whiteLiner;
  final double redLiner;
  final double fluting;
  final double adhesive;

  const PaperRates({
    required this.kraftLiner,
    required this.whiteLiner,
    required this.redLiner,
    required this.fluting,
    required this.adhesive,
  });

  double rateFor(BoxColor colour) => switch (colour) {
        BoxColor.brown => kraftLiner,
        BoxColor.white => whiteLiner,
        BoxColor.red => redLiner,
      };

  PaperRates copyWith({
    double? kraftLiner,
    double? whiteLiner,
    double? redLiner,
    double? fluting,
    double? adhesive,
  }) {
    return PaperRates(
      kraftLiner: kraftLiner ?? this.kraftLiner,
      whiteLiner: whiteLiner ?? this.whiteLiner,
      redLiner: redLiner ?? this.redLiner,
      fluting: fluting ?? this.fluting,
      adhesive: adhesive ?? this.adhesive,
    );
  }

  Map<String, dynamic> toJson() => {
        'kraftLiner': kraftLiner,
        'whiteLiner': whiteLiner,
        'redLiner': redLiner,
        'fluting': fluting,
        'adhesive': adhesive,
      };

  factory PaperRates.fromJson(Map<String, dynamic> json) => PaperRates(
        kraftLiner: _n(json, 'kraftLiner'),
        whiteLiner: _n(json, 'whiteLiner'),
        redLiner: _n(json, 'redLiner'),
        fluting: _n(json, 'fluting'),
        adhesive: _n(json, 'adhesive'),
      );
}

class MonoSettings {
  final double gsm;
  final double ratePerKg;

  const MonoSettings({required this.gsm, required this.ratePerKg});

  MonoSettings copyWith({double? gsm, double? ratePerKg}) => MonoSettings(
        gsm: gsm ?? this.gsm,
        ratePerKg: ratePerKg ?? this.ratePerKg,
      );

  Map<String, dynamic> toJson() => {'gsm': gsm, 'ratePerKg': ratePerKg};

  factory MonoSettings.fromJson(Map<String, dynamic> json) => MonoSettings(
        gsm: _n(json, 'gsm'),
        ratePerKg: _n(json, 'ratePerKg'),
      );
}

class QualityProfile {
  final double linerGsm;
  final double flutingGsm;
  final double adhesiveGsm;
  final FluteType fluteType;

  const QualityProfile({
    required this.linerGsm,
    required this.flutingGsm,
    required this.adhesiveGsm,
    required this.fluteType,
  });

  QualityProfile copyWith({
    double? linerGsm,
    double? flutingGsm,
    double? adhesiveGsm,
    FluteType? fluteType,
  }) {
    return QualityProfile(
      linerGsm: linerGsm ?? this.linerGsm,
      flutingGsm: flutingGsm ?? this.flutingGsm,
      adhesiveGsm: adhesiveGsm ?? this.adhesiveGsm,
      fluteType: fluteType ?? this.fluteType,
    );
  }

  Map<String, dynamic> toJson() => {
        'linerGsm': linerGsm,
        'flutingGsm': flutingGsm,
        'adhesiveGsm': adhesiveGsm,
        'fluteType': fluteType.name,
      };

  factory QualityProfile.fromJson(Map<String, dynamic> json) => QualityProfile(
        linerGsm: _n(json, 'linerGsm'),
        flutingGsm: _n(json, 'flutingGsm'),
        adhesiveGsm: _n(json, 'adhesiveGsm'),
        fluteType: parseEnum(FluteType.values, json['fluteType'], FluteType.b),
      );
}

class RscAllowances {
  final double glueFlapMonoMm;
  final double glueFlap3PlyMm;
  final double glueFlap5PlyMm;
  final double glueFlap7PlyMm;
  final double creaseAllowancePerCreaseMm;
  final int lengthCreaseCount;
  final double widthAllowanceMm;

  const RscAllowances({
    required this.glueFlapMonoMm,
    required this.glueFlap3PlyMm,
    required this.glueFlap5PlyMm,
    required this.glueFlap7PlyMm,
    required this.creaseAllowancePerCreaseMm,
    required this.lengthCreaseCount,
    required this.widthAllowanceMm,
  });

  double glueFlapFor(BoardGrade grade) => switch (grade) {
        BoardGrade.mono => glueFlapMonoMm,
        BoardGrade.ply3 => glueFlap3PlyMm,
        BoardGrade.ply5 => glueFlap5PlyMm,
        BoardGrade.ply7 => glueFlap7PlyMm,
      };

  RscAllowances copyWith({
    double? glueFlapMonoMm,
    double? glueFlap3PlyMm,
    double? glueFlap5PlyMm,
    double? glueFlap7PlyMm,
    double? creaseAllowancePerCreaseMm,
    int? lengthCreaseCount,
    double? widthAllowanceMm,
  }) {
    return RscAllowances(
      glueFlapMonoMm: glueFlapMonoMm ?? this.glueFlapMonoMm,
      glueFlap3PlyMm: glueFlap3PlyMm ?? this.glueFlap3PlyMm,
      glueFlap5PlyMm: glueFlap5PlyMm ?? this.glueFlap5PlyMm,
      glueFlap7PlyMm: glueFlap7PlyMm ?? this.glueFlap7PlyMm,
      creaseAllowancePerCreaseMm:
          creaseAllowancePerCreaseMm ?? this.creaseAllowancePerCreaseMm,
      lengthCreaseCount: lengthCreaseCount ?? this.lengthCreaseCount,
      widthAllowanceMm: widthAllowanceMm ?? this.widthAllowanceMm,
    );
  }

  Map<String, dynamic> toJson() => {
        'glueFlapMonoMm': glueFlapMonoMm,
        'glueFlap3PlyMm': glueFlap3PlyMm,
        'glueFlap5PlyMm': glueFlap5PlyMm,
        'glueFlap7PlyMm': glueFlap7PlyMm,
        'creaseAllowancePerCreaseMm': creaseAllowancePerCreaseMm,
        'lengthCreaseCount': lengthCreaseCount,
        'widthAllowanceMm': widthAllowanceMm,
      };

  factory RscAllowances.fromJson(Map<String, dynamic> json) => RscAllowances(
        glueFlapMonoMm: _n(json, 'glueFlapMonoMm'),
        glueFlap3PlyMm: _n(json, 'glueFlap3PlyMm'),
        glueFlap5PlyMm: _n(json, 'glueFlap5PlyMm'),
        glueFlap7PlyMm: _n(json, 'glueFlap7PlyMm'),
        creaseAllowancePerCreaseMm: _n(json, 'creaseAllowancePerCreaseMm'),
        lengthCreaseCount: _i(json, 'lengthCreaseCount'),
        widthAllowanceMm: _n(json, 'widthAllowanceMm'),
      );
}

class WastageSlab {
  final int minQty;
  final int? maxQty;
  final double percent;

  const WastageSlab({required this.minQty, required this.maxQty, required this.percent});

  WastageSlab copyWith({int? minQty, int? maxQty, bool clearMaxQty = false, double? percent}) {
    return WastageSlab(
      minQty: minQty ?? this.minQty,
      maxQty: clearMaxQty ? null : maxQty ?? this.maxQty,
      percent: percent ?? this.percent,
    );
  }

  String get rangeLabel => maxQty == null ? '$minQty+' : '$minQty – $maxQty';

  Map<String, dynamic> toJson() => {
        'minQty': minQty,
        'maxQty': maxQty,
        'percent': percent,
      };

  factory WastageSlab.fromJson(Map<String, dynamic> json) => WastageSlab(
        minQty: _i(json, 'minQty'),
        maxQty: json['maxQty'] == null ? null : _i(json, 'maxQty'),
        percent: _n(json, 'percent'),
      );
}

class ConversionSettings {
  final ConversionMode mode;
  final double perKgRate;
  final double perSheetRate;
  final double perBoxRate;

  const ConversionSettings({
    required this.mode,
    required this.perKgRate,
    required this.perSheetRate,
    required this.perBoxRate,
  });

  ConversionSettings copyWith({
    ConversionMode? mode,
    double? perKgRate,
    double? perSheetRate,
    double? perBoxRate,
  }) {
    return ConversionSettings(
      mode: mode ?? this.mode,
      perKgRate: perKgRate ?? this.perKgRate,
      perSheetRate: perSheetRate ?? this.perSheetRate,
      perBoxRate: perBoxRate ?? this.perBoxRate,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'perKgRate': perKgRate,
        'perSheetRate': perSheetRate,
        'perBoxRate': perBoxRate,
      };

  factory ConversionSettings.fromJson(Map<String, dynamic> json) =>
      ConversionSettings(
        mode: parseEnum(ConversionMode.values, json['mode'], ConversionMode.perKg),
        perKgRate: _n(json, 'perKgRate'),
        perSheetRate: _n(json, 'perSheetRate'),
        perBoxRate: _n(json, 'perBoxRate'),
      );
}

/// Used for both packing and overhead: a flat amount per box or a percentage
/// of material cost after wastage.
class PercentOrAmount {
  final CostMode mode;
  final double amountPerBox;
  final double percent;

  const PercentOrAmount({
    required this.mode,
    required this.amountPerBox,
    required this.percent,
  });

  PercentOrAmount copyWith({CostMode? mode, double? amountPerBox, double? percent}) {
    return PercentOrAmount(
      mode: mode ?? this.mode,
      amountPerBox: amountPerBox ?? this.amountPerBox,
      percent: percent ?? this.percent,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'amountPerBox': amountPerBox,
        'percent': percent,
      };

  factory PercentOrAmount.fromJson(Map<String, dynamic> json) => PercentOrAmount(
        mode: parseEnum(CostMode.values, json['mode'], CostMode.amount),
        amountPerBox: _n(json, 'amountPerBox'),
        percent: _n(json, 'percent'),
      );
}

class PricingSettings {
  final PricingMode mode;
  final double markupPercent;
  final double grossMarginPercent;

  const PricingSettings({
    required this.mode,
    required this.markupPercent,
    required this.grossMarginPercent,
  });

  PricingSettings copyWith({
    PricingMode? mode,
    double? markupPercent,
    double? grossMarginPercent,
  }) {
    return PricingSettings(
      mode: mode ?? this.mode,
      markupPercent: markupPercent ?? this.markupPercent,
      grossMarginPercent: grossMarginPercent ?? this.grossMarginPercent,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'markupPercent': markupPercent,
        'grossMarginPercent': grossMarginPercent,
      };

  factory PricingSettings.fromJson(Map<String, dynamic> json) => PricingSettings(
        mode: parseEnum(PricingMode.values, json['mode'], PricingMode.markup),
        markupPercent: _n(json, 'markupPercent'),
        grossMarginPercent: _n(json, 'grossMarginPercent'),
      );
}

class CityRate {
  final String name;
  final double ratePerKg;

  const CityRate({required this.name, required this.ratePerKg});

  CityRate copyWith({String? name, double? ratePerKg}) => CityRate(
        name: name ?? this.name,
        ratePerKg: ratePerKg ?? this.ratePerKg,
      );

  Map<String, dynamic> toJson() => {'name': name, 'ratePerKg': ratePerKg};

  factory CityRate.fromJson(Map<String, dynamic> json) => CityRate(
        name: _s(json, 'name'),
        ratePerKg: _n(json, 'ratePerKg'),
      );
}

class ShippingSettings {
  final List<CityRate> cities;
  final bool volumetricEnabled;
  final double volumetricDivisorCm3PerKg;

  const ShippingSettings({
    required this.cities,
    required this.volumetricEnabled,
    required this.volumetricDivisorCm3PerKg,
  });

  ShippingSettings copyWith({
    List<CityRate>? cities,
    bool? volumetricEnabled,
    double? volumetricDivisorCm3PerKg,
  }) {
    return ShippingSettings(
      cities: cities ?? this.cities,
      volumetricEnabled: volumetricEnabled ?? this.volumetricEnabled,
      volumetricDivisorCm3PerKg:
          volumetricDivisorCm3PerKg ?? this.volumetricDivisorCm3PerKg,
    );
  }

  Map<String, dynamic> toJson() => {
        'cities': cities.map((c) => c.toJson()).toList(),
        'volumetricEnabled': volumetricEnabled,
        'volumetricDivisorCm3PerKg': volumetricDivisorCm3PerKg,
      };

  factory ShippingSettings.fromJson(Map<String, dynamic> json) => ShippingSettings(
        cities: (json['cities'] as List<dynamic>)
            .map((e) => CityRate.fromJson(_asMap(e)))
            .toList(),
        volumetricEnabled: _b(json, 'volumetricEnabled'),
        volumetricDivisorCm3PerKg: _n(json, 'volumetricDivisorCm3PerKg'),
      );
}

Map<String, dynamic> _map(Map<String, dynamic> json, String key) =>
    _asMap(json[key]);

Map<String, dynamic> _asMap(Object? value) =>
    (value as Map).map((key, v) => MapEntry(key.toString(), v));

double _n(Map<String, dynamic> json, String key) =>
    (json[key] as num).toDouble();

int _i(Map<String, dynamic> json, String key) => (json[key] as num).toInt();

bool _b(Map<String, dynamic> json, String key) => json[key] as bool;

String _s(Map<String, dynamic> json, String key) => json[key] as String;
