/// All value sets used by the calculator. Pure Dart, no UI imports.
library;

enum DimensionUnit { inch, mm }

enum BoardGrade { mono, ply3, ply5, ply7 }

enum BoxColor { brown, white, red }

enum CartonShape { rsc, tray, flat }

enum Quality { economy, standard, premium }

enum FluteType { a, b, c, e, f }

enum ConversionMode { perKg, perSheet, perBox }

enum CostMode { amount, percent }

enum PricingMode { markup, grossMargin }

enum PrintMethod { none, flexo, offsetLitho, digital }

enum PrintCoverage { light, medium, heavy }

/// Tolerant enum parsing so that a stale value in browser storage cannot crash
/// the app. [fallback] must come from defaults.dart, never from engine code.
T parseEnum<T extends Enum>(Iterable<T> values, Object? raw, T fallback) {
  if (raw is String) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
  }
  return fallback;
}

extension DimensionUnitX on DimensionUnit {
  String get label => switch (this) {
        DimensionUnit.inch => 'inch',
        DimensionUnit.mm => 'mm',
      };
}

extension BoardGradeX on BoardGrade {
  String get label => switch (this) {
        BoardGrade.mono => 'Mono Carton',
        BoardGrade.ply3 => 'Single Wall · 3 ply',
        BoardGrade.ply5 => 'Double Wall · 5 ply',
        BoardGrade.ply7 => 'Triple Wall · 7 ply',
      };

  String get shortLabel => switch (this) {
        BoardGrade.mono => 'Mono',
        BoardGrade.ply3 => '3 ply',
        BoardGrade.ply5 => '5 ply',
        BoardGrade.ply7 => '7 ply',
      };

  int get plyCount => switch (this) {
        BoardGrade.mono => 1,
        BoardGrade.ply3 => 3,
        BoardGrade.ply5 => 5,
        BoardGrade.ply7 => 7,
      };
}

extension BoxColorX on BoxColor {
  String get label => switch (this) {
        BoxColor.brown => 'Brown',
        BoxColor.white => 'White',
        BoxColor.red => 'Red',
      };
}

extension CartonShapeX on CartonShape {
  String get label => switch (this) {
        CartonShape.rsc => 'Regular (RSC)',
        CartonShape.tray => 'Tray',
        CartonShape.flat => 'Flat sheet',
      };
}

extension QualityX on Quality {
  String get label => switch (this) {
        Quality.economy => 'Economy',
        Quality.standard => 'Standard',
        Quality.premium => 'Premium',
      };

  String get shortLabel => switch (this) {
        Quality.economy => 'Eco',
        Quality.standard => 'Std',
        Quality.premium => 'Prem',
      };
}

extension FluteTypeX on FluteType {
  String get label => name.toUpperCase();
}

extension ConversionModeX on ConversionMode {
  String get label => switch (this) {
        ConversionMode.perKg => 'Per kg',
        ConversionMode.perSheet => 'Per sheet',
        ConversionMode.perBox => 'Per box',
      };
}

extension CostModeX on CostMode {
  String get label => switch (this) {
        CostMode.amount => 'Amount per box',
        CostMode.percent => 'Percent of material',
      };
}

extension PricingModeX on PricingMode {
  String get label => switch (this) {
        PricingMode.markup => 'Markup %',
        PricingMode.grossMargin => 'Gross margin %',
      };
}

extension PrintMethodX on PrintMethod {
  String get label => switch (this) {
        PrintMethod.none => 'No printing',
        PrintMethod.flexo => 'Flexo',
        PrintMethod.offsetLitho => 'Offset/Litho lamination',
        PrintMethod.digital => 'Digital',
      };

  bool get usesColours => this == PrintMethod.flexo;
  bool get fullColour => this == PrintMethod.offsetLitho || this == PrintMethod.digital;
}

extension PrintCoverageX on PrintCoverage {
  String get label => switch (this) {
        PrintCoverage.light => 'Light',
        PrintCoverage.medium => 'Medium',
        PrintCoverage.heavy => 'Heavy',
      };
}
