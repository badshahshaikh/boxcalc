import 'dart:math';

import 'package:boxtrack/engine/calculation_exception.dart';
import 'package:boxtrack/engine/calculator.dart';
import 'package:boxtrack/models/box_spec.dart';
import 'package:boxtrack/models/enums.dart';
import 'package:boxtrack/models/settings.dart';
import 'package:boxtrack/settings/defaults.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final settings = defaultSettings();

  BoxSpec spec({
    double length = 12,
    double width = 12,
    double height = 12,
    DimensionUnit unit = DimensionUnit.inch,
    BoardGrade grade = BoardGrade.ply3,
    BoxColor color = BoxColor.brown,
    CartonShape shape = CartonShape.rsc,
    Quality quality = Quality.economy,
    String city = 'Delhi/NCR',
    int quantity = 100,
  }) {
    return BoxSpec(
      length: length,
      width: width,
      height: height,
      unit: unit,
      grade: grade,
      color: color,
      shape: shape,
      quality: quality,
      city: city,
      quantity: quantity,
    );
  }

  group('board grades and layer composition', () {
    test('3 ply = 2 liners + 1 flute + adhesive', () {
      final result = calculate(spec(grade: BoardGrade.ply3), settings);
      expect(result.layers.length, 4);
      expect(
        result.layers.map((layer) => layer.name).where((n) => n.startsWith('Inner')).length,
        1,
      );
      expect(result.layers.where((l) => l.name.startsWith('Flute')).length, 1);
      expect(result.boardGsm, closeTo(result.layers.fold(0.0, (s, l) => s + l.effectiveGsm), 1e-9));
      expect(result.weightPerBoxKg,
          closeTo(result.layers.fold(0.0, (s, l) => s + l.weightKg), 1e-9));
      expect(result.materialCost,
          closeTo(result.layers.fold(0.0, (s, l) => s + l.cost), 1e-9));
    });

    test('5 ply = 3 liners + 2 flutes + adhesive', () {
      final result = calculate(spec(grade: BoardGrade.ply5), settings);
      expect(result.layers.length, 6);
      expect(result.layers.where((l) => l.name.startsWith('Inner')).length, 2);
      expect(result.layers.where((l) => l.name.startsWith('Flute')).length, 2);
      expect(result.blankLengthMm,
          closeTo(2 * (304.8 + 304.8) + settings.rsc.glueFlap5PlyMm +
              settings.rsc.creaseAllowancePerCreaseMm * settings.rsc.lengthCreaseCount, 1e-9));
    });

    test('7 ply = 4 liners + 3 flutes + adhesive', () {
      final result = calculate(spec(grade: BoardGrade.ply7), settings);
      expect(result.layers.length, 8);
      expect(result.layers.where((l) => l.name.startsWith('Inner')).length, 3);
      expect(result.layers.where((l) => l.name.startsWith('Flute')).length, 3);
      expect(result.blankLengthMm,
          closeTo(2 * (304.8 + 304.8) + settings.rsc.glueFlap7PlyMm +
              settings.rsc.creaseAllowancePerCreaseMm * settings.rsc.lengthCreaseCount, 1e-9));
    });

    test('mono uses its own GSM and rate, with no flute or adhesive', () {
      final result = calculate(spec(grade: BoardGrade.mono), settings);
      expect(result.layers.length, 1);
      expect(result.layers.single.effectiveGsm, settings.mono.gsm);
      expect(result.layers.single.ratePerKg, settings.mono.ratePerKg);
      expect(result.boardGsm, settings.mono.gsm);
      expect(result.blankLengthMm,
          closeTo(2 * (304.8 + 304.8) + settings.rsc.glueFlapMonoMm +
              settings.rsc.creaseAllowancePerCreaseMm * settings.rsc.lengthCreaseCount, 1e-9));
    });

    test('flute take-up multiplies effective fluting GSM only', () {
      final result = calculate(spec(quality: Quality.standard), settings);
      final profile = settings.qualityProfiles[Quality.standard]!;
      final takeUp = settings.fluteTakeUp[profile.fluteType]!;
      final flute = result.layers.firstWhere((l) => l.name.startsWith('Flute'));
      expect(flute.nominalGsm, profile.flutingGsm);
      expect(flute.effectiveGsm, closeTo(profile.flutingGsm * takeUp, 1e-9));
      expect(flute.weightKg,
          closeTo(result.areaM2 * flute.effectiveGsm / settings.units.gramsPerKg, 1e-9));
    });
  });

  group('outer liner colour rates', () {
    for (final color in BoxColor.values) {
      test('${color.label} outer liner uses the matching setting', () {
        final result = calculate(spec(color: color), settings);
        final outer = result.layers.first;
        expect(outer.name, contains(color.label));
        expect(outer.ratePerKg, settings.paper.rateFor(color));
        expect(result.layers[1].ratePerKg, settings.paper.kraftLiner);
      });
    }
  });

  group('wastage slabs', () {
    for (final slab in settings.wastageSlabs) {
      test('quantity ${slab.rangeLabel} selects ${slab.percent}%', () {
        final qty = slab.maxQty == null
            ? slab.minQty + 10
            : min(slab.maxQty!, slab.minQty + 10);
        final result = calculate(spec(quantity: qty), settings);
        expect(result.wastageSlab.percent, slab.percent);
        expect(result.wastageFraction, closeTo(slab.percent / 100, 1e-9));
        expect(result.materialAfterWastage,
            closeTo(result.materialCost / (1 - result.wastageFraction), 1e-9));
        expect(result.wastageAmount,
            closeTo(result.materialAfterWastage - result.materialCost, 1e-9));
      });
    }
  });

  group('pricing modes', () {
    test('markup multiplies cost', () {
      final value = settings.pricing.markupPercent;
      final result = calculate(
        spec(),
        settings.copyWith(
          pricing: settings.pricing.copyWith(mode: PricingMode.markup),
        ),
      );
      expect(result.pricingMode, PricingMode.markup);
      expect(result.priceBeforeGst,
          closeTo(result.costPerBox * (1 + value / 100), 1e-9));
      expect(result.pricingAdjustment,
          closeTo(result.priceBeforeGst - result.costPerBox, 1e-9));
    });

    test('gross margin divides cost by (1 - margin)', () {
      final value = settings.pricing.grossMarginPercent;
      final result = calculate(
        spec(),
        settings.copyWith(
          pricing: settings.pricing.copyWith(mode: PricingMode.grossMargin),
        ),
      );
      expect(result.pricingMode, PricingMode.grossMargin);
      expect(result.priceBeforeGst,
          closeTo(result.costPerBox / (1 - value / 100), 1e-9));
    });
  });

  group('GST and shipping', () {
    test('GST on shipping switch off', () {
      final result = calculate(
        spec(),
        settings.copyWith(applyGstToShipping: false),
      );
      expect(result.gstOnShipping, 0);
      expect(result.gstOnBox,
          closeTo(result.priceBeforeGst * settings.gstPercent / 100, 1e-9));
      expect(result.gstTotal, closeTo(result.gstOnBox, 1e-9));
      expect(result.priceWithGst,
          closeTo(result.priceBeforeGst + result.gstTotal, 1e-9));
      expect(result.orderTotal,
          closeTo((result.priceWithGst + result.shippingPerBox) * 100, 1e-9));
    });

    test('GST on shipping switch on', () {
      final result = calculate(
        spec(),
        settings.copyWith(applyGstToShipping: true),
      );
      expect(result.shippingPerBox, greaterThan(0));
      expect(result.gstOnShipping,
          closeTo(result.shippingPerBox * settings.gstPercent / 100, 1e-9));
      expect(result.gstTotal,
          closeTo(result.gstOnBox + result.gstOnShipping, 1e-9));
    });

    test('voluminous shipments can use volumetric weight', () {
      final result = calculate(spec(), settings);
      final expected = (result.lengthMm * result.widthMm * result.heightMm /
              settings.units.cubicMmPerCubicCm) /
          settings.shipping.volumetricDivisorCm3PerKg;
      expect(result.volumetricUsed, isTrue);
      expect(result.volumetricWeightKg, closeTo(expected, 1e-9));
      expect(result.chargeableWeightKg, result.volumetricWeightKg);
      expect(result.shippingPerBox,
          closeTo(result.chargeableWeightKg * result.cityRate, 1e-9));
    });

    test('when volumetric is off, actual board weight is charged', () {
      final result = calculate(
        spec(),
        settings.copyWith(
          shipping: settings.shipping.copyWith(volumetricEnabled: false),
        ),
      );
      expect(result.volumetricUsed, isFalse);
      expect(result.chargeableWeightKg, result.actualWeightKg);
    });
  });

  group('inch / mm conversion', () {
    test('same physical box gives the same numbers in either unit', () {
      final inInches = calculate(
        spec(length: 10, width: 8, height: 6, unit: DimensionUnit.inch),
        settings,
      );
      final inMm = calculate(
        spec(
          length: 10 * settings.units.mmPerInch,
          width: 8 * settings.units.mmPerInch,
          height: 6 * settings.units.mmPerInch,
          unit: DimensionUnit.mm,
        ),
        settings,
      );
      expect(inMm.lengthMm, closeTo(inInches.lengthMm, 1e-9));
      expect(inMm.blankLengthMm, closeTo(inInches.blankLengthMm, 1e-9));
      expect(inMm.areaM2, closeTo(inInches.areaM2, 1e-9));
      expect(inMm.priceBeforeGst, closeTo(inInches.priceBeforeGst, 1e-9));
      expect(inMm.orderTotal, closeTo(inInches.orderTotal, 1e-9));
    });

    test('blank width = H + W + width allowance', () {
      final result = calculate(
        spec(length: 20, width: 10, height: 5, unit: DimensionUnit.mm),
        settings,
      );
      expect(result.lengthMm, 20);
      expect(result.widthMm, 10);
      expect(result.heightMm, 5);
      expect(result.blankWidthMm,
          5 + 10 + settings.rsc.widthAllowanceMm);
      expect(result.areaM2,
          closeTo(result.blankLengthMm * result.blankWidthMm / 1000000, 1e-9));
    });
  });

  group('conversion cost modes', () {
    for (final mode in ConversionMode.values) {
      test('${mode.label} uses its own editable rate', () {
        final updated = settings.conversion.copyWith(mode: mode);
        final result = calculate(
          spec(),
          settings.copyWith(conversion: updated),
        );
        final expected = switch (mode) {
          ConversionMode.perKg => result.weightPerBoxKg * updated.perKgRate,
          ConversionMode.perSheet => updated.perSheetRate,
          ConversionMode.perBox => updated.perBoxRate,
        };
        expect(result.conversionCost, closeTo(expected, 1e-9));
      });
    }
  });

  group('validation', () {
    test('quantity below 1 is rejected', () {
      expect(
        () => calculate(spec(quantity: 0), settings),
        throwsA(isA<CalculationException>().having(
          (e) => e.message,
          'message',
          contains('Quantity must be at least 1'),
        )),
      );
    });

    test('negative dimension is rejected', () {
      expect(
        () => calculate(spec(width: -1), settings),
        throwsA(isA<CalculationException>().having(
          (e) => e.message,
          'message',
          contains('Width must be a positive number'),
        )),
      );
    });

    test('non-RSC shape is rejected with a coming-next message', () {
      expect(
        () => calculate(spec(shape: CartonShape.tray), settings),
        throwsA(isA<CalculationException>().having(
          (e) => e.message,
          'message',
          contains('Only RSC'),
        )),
      );
    });

    test('unknown city is rejected', () {
      expect(
        () => calculate(spec(city: 'Atlantis'), settings),
        throwsA(isA<CalculationException>().having(
          (e) => e.message,
          'message',
          contains('not in Settings'),
        )),
      );
    });

    test('margin of 100 percent is rejected', () {
      final changed = settings.copyWith(
        pricing: settings.pricing.copyWith(
          mode: PricingMode.grossMargin,
          grossMarginPercent: 100,
        ),
      );
      expect(
        () => calculate(spec(), changed),
        throwsA(isA<CalculationException>().having(
          (e) => e.message,
          'message',
          contains('Gross margin must be below'),
        )),
      );
    });

    test('a gap in the wastage table is rejected', () {
      final changed = settings.copyWith(wastageSlabs: [
        const WastageSlab(minQty: 7000, maxQty: null, percent: 2),
      ]);
      expect(
        () => calculate(spec(), changed),
        throwsA(isA<CalculationException>().having(
          (e) => e.message,
          'message',
          contains('No wastage slab covers quantity'),
        )),
      );
    });
  });
}
