import '../models/enums.dart';
import '../models/settings.dart';

/// The ONLY file with literal seed values. Used on first launch and by
/// "Reset to defaults". Nothing in lib/engine reads literals from here.
AppSettings defaultSettings() => const AppSettings(
      units: UnitsSettings(
        mmPerInch: 25.4,
        sqMmPerSqM: 1000000,
        gramsPerKg: 1000,
        cubicMmPerCubicCm: 1000,
        percentDivisor: 100,
      ),
      gstPercent: 18,
      applyGstToShipping: true,
      paper: PaperRates(
        kraftLiner: 62,
        whiteLiner: 78,
        redLiner: 85,
        fluting: 48,
        adhesive: 30,
      ),
      mono: MonoSettings(gsm: 300, ratePerKg: 78),
      qualityProfiles: {
        Quality.economy: QualityProfile(
          linerGsm: 125,
          flutingGsm: 110,
          adhesiveGsm: 24,
          fluteType: FluteType.c,
        ),
        Quality.standard: QualityProfile(
          linerGsm: 150,
          flutingGsm: 125,
          adhesiveGsm: 28,
          fluteType: FluteType.b,
        ),
        Quality.premium: QualityProfile(
          linerGsm: 175,
          flutingGsm: 140,
          adhesiveGsm: 32,
          fluteType: FluteType.a,
        ),
      },
      fluteTakeUp: {
        FluteType.a: 1.18,
        FluteType.b: 1.12,
        FluteType.c: 1.15,
        FluteType.e: 1.08,
        FluteType.f: 1.06,
      },
      rsc: RscAllowances(
        glueFlapMonoMm: 0,
        glueFlap3PlyMm: 10,
        glueFlap5PlyMm: 14,
        glueFlap7PlyMm: 18,
        creaseAllowancePerCreaseMm: 2,
        lengthCreaseCount: 4,
        widthAllowanceMm: 6,
      ),
      wastageSlabs: [
        WastageSlab(minQty: 1, maxQty: 499, percent: 8),
        WastageSlab(minQty: 500, maxQty: 1999, percent: 5),
        WastageSlab(minQty: 2000, maxQty: 4999, percent: 3),
        WastageSlab(minQty: 5000, maxQty: null, percent: 2),
      ],
      conversion: ConversionSettings(
        mode: ConversionMode.perKg,
        perKgRate: 8,
        perSheetRate: 1.5,
        perBoxRate: 1.5,
      ),
      packing: PercentOrAmount(
        mode: CostMode.amount,
        amountPerBox: 0.75,
        percent: 2,
      ),
      overhead: PercentOrAmount(
        mode: CostMode.amount,
        amountPerBox: 0.5,
        percent: 1.5,
      ),
      setupCostPerOrder: 500,
      pricing: PricingSettings(
        mode: PricingMode.markup,
        markupPercent: 12,
        grossMarginPercent: 18,
      ),
      shipping: ShippingSettings(
        cities: [
          CityRate(name: 'Delhi/NCR', ratePerKg: 3.5),
          CityRate(name: 'Mumbai', ratePerKg: 4.2),
          CityRate(name: 'Bengaluru', ratePerKg: 4),
          CityRate(name: 'Kolkata', ratePerKg: 4.5),
          CityRate(name: 'Chennai', ratePerKg: 4.3),
          CityRate(name: 'Pickup (no shipping)', ratePerKg: 0),
        ],
        volumetricEnabled: true,
        volumetricDivisorCm3PerKg: 5000,
      ),
    );
