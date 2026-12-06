import '../models/box_spec.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import 'calculation_exception.dart';

/// Checks input and settings before any arithmetic happens. Messages are
/// written to be shown verbatim in the UI.
void validateCalculation(BoxSpec spec, AppSettings settings) {
  _positive(spec.length, 'Length');
  _positive(spec.width, 'Width');
  _positive(spec.height, 'Height');

  if (spec.quantity < 1) {
    throw const CalculationException('Quantity must be at least 1 box.');
  }

  if (spec.shape != CartonShape.rsc) {
    throw CalculationException(
      'Only RSC (Regular) shape is available in v1. "${spec.shape.label}" is coming next.',
    );
  }

  if (!settings.shipping.cities.any((c) => c.name == spec.city)) {
    throw CalculationException(
      'City "${spec.city}" is not in Settings → Shipping cities. Add it there first.',
    );
  }

  final units = settings.units;
  _positive(units.mmPerInch, 'Settings → Units → mm per inch');
  _positive(units.sqMmPerSqM, 'Settings → Units → square mm per square metre');
  _positive(units.gramsPerKg, 'Settings → Units → grams per kg');
  _positive(units.cubicMmPerCubicCm, 'Settings → Units → cubic mm per cubic cm');
  _positive(units.percentDivisor, 'Settings → Units → percent divisor');

  if (settings.gstPercent < 0) {
    throw const CalculationException('GST percent cannot be negative.');
  }

  if (settings.pricing.mode == PricingMode.grossMargin &&
      settings.pricing.grossMarginPercent >= units.percentDivisor) {
    throw CalculationException(
      'Gross margin must be below ${_q(settings.units.percentDivisor)}%.',
    );
  }

  if (settings.shipping.volumetricEnabled &&
      settings.shipping.volumetricDivisorCm3PerKg <= 0) {
    throw const CalculationException(
      'Volumetric divisor must be greater than 0 when volumetric shipping is enabled.',
    );
  }

  final slab = settings.wastageFor(spec.quantity);
  if (slab == null) {
    throw CalculationException(
      'No wastage slab covers quantity ${spec.quantity}. Edit Settings → Wastage slabs.',
    );
  }
  if (slab.percent >= units.percentDivisor || slab.percent < 0) {
    throw CalculationException(
      'Wastage for slab ${slab.rangeLabel} must be between 0 and '
      '${_q(units.percentDivisor)}%.',
    );
  }

  final rates = settings.conversion;
  final rate = switch (rates.mode) {
    ConversionMode.perKg => rates.perKgRate,
    ConversionMode.perSheet => rates.perSheetRate,
    ConversionMode.perBox => rates.perBoxRate,
  };
  if (rate < 0) {
    throw const CalculationException('Conversion rate cannot be negative.');
  }
  if (settings.packing.amountPerBox < 0 ||
      settings.packing.percent < 0 ||
      settings.overhead.amountPerBox < 0 ||
      settings.overhead.percent < 0 ||
      settings.setupCostPerOrder < 0) {
    throw const CalculationException('Packing, overhead and setup costs cannot be negative.');
  }

  if (spec.printFaces < 1 || spec.printFaces > 4) {
    throw const CalculationException('Printed faces must be between 1 and 4.');
  }
  if (spec.printColours < 1 || spec.printColours > 4) {
    throw const CalculationException('Print colours must be between 1 and 4.');
  }
  if (spec.printMethod != PrintMethod.none) {
    final pm = settings.printing.methods[spec.printMethod];
    if (pm == null) {
      throw CalculationException(
        'Print method "${spec.printMethod.label}" has no settings. Edit Settings > Printing.',
      );
    }
    if (!pm.enabled) {
      throw CalculationException(
        '${spec.printMethod.label} printing is disabled in Settings > Printing.',
      );
    }
    if (pm.basePerPiece < 0 ||
        pm.extraPerColour < 0 ||
        pm.plateCostPerColour < 0 ||
        pm.smallOrderPremiumPercent < 0 ||
        pm.minimumQuantity < 0) {
      throw CalculationException(
        '${spec.printMethod.label} print settings cannot be negative.',
      );
    }
    final cov = settings.printing.coverageMultipliers[spec.printCoverage];
    if (cov == null || cov < 0) {
      throw CalculationException(
        'Coverage "${spec.printCoverage.label}" has no valid multiplier in Settings > Printing.',
      );
    }
  }

  if (spec.grade != BoardGrade.mono) {
    final profile = settings.qualityProfiles[spec.quality];
    if (profile == null || !settings.fluteTakeUp.containsKey(profile.fluteType)) {
      throw CalculationException(
        'Quality ${spec.quality.label} has no complete profile in Settings.',
      );
    }
  } else if (settings.mono.gsm <= 0) {
    throw const CalculationException('Mono GSM must be greater than 0 in Settings.');
  }
}

void _positive(double value, String label) {
  if (!value.isFinite || value <= 0) {
    throw CalculationException('$label must be a positive number.');
  }
}

String _q(double value) => value.toStringAsFixed(0);
