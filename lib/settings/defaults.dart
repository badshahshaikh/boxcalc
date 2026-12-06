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
      gstPercent: 5,
      applyGstToShipping: true,
      paper: PaperRates(
        kraftLiner: 36,
        whiteLiner: 57,
        redLiner: 60,
        fluting: 30,
        adhesive: 25,
        kraftByQuality: {
          Quality.economy: 36,
          Quality.standard: 40,
          Quality.premium: 47,
        },
      ),
      mono: MonoSettings(gsm: 300, ratePerKg: 40),
      qualityProfiles: {
        Quality.economy: QualityProfile(
          linerGsm: 100,
          flutingGsm: 100,
          adhesiveGsm: 8,
          fluteType: FluteType.b,
        ),
        Quality.standard: QualityProfile(
          linerGsm: 120,
          flutingGsm: 120,
          adhesiveGsm: 8,
          fluteType: FluteType.b,
        ),
        Quality.premium: QualityProfile(
          linerGsm: 150,
          flutingGsm: 150,
          adhesiveGsm: 8,
          fluteType: FluteType.b,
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
        WastageSlab(minQty: 1, maxQty: 199, percent: 12),
        WastageSlab(minQty: 200, maxQty: 999, percent: 8),
        WastageSlab(minQty: 1000, maxQty: 4999, percent: 6),
        WastageSlab(minQty: 5000, maxQty: null, percent: 4),
      ],
      conversion: ConversionSettings(
        mode: ConversionMode.perKg,
        perKgRate: 5,
        perSheetRate: 1.5,
        perBoxRate: 1.5,
      ),
      packing: PercentOrAmount(
        mode: CostMode.amount,
        amountPerBox: 0,
        percent: 2,
      ),
      overhead: PercentOrAmount(
        mode: CostMode.percent,
        amountPerBox: 0.5,
        percent: 5,
      ),
      setupCostPerOrder: 0,
      pricing: PricingSettings(
        mode: PricingMode.markup,
        markupPercent: 10,
        grossMarginPercent: 18,
      ),
      shipping: ShippingSettings(
        cities: [
          CityRate(name: 'Delhi/NCR', ratePerKg: 0),
          CityRate(name: 'Mumbai', ratePerKg: 0),
          CityRate(name: 'Bengaluru', ratePerKg: 0),
          CityRate(name: 'Kolkata', ratePerKg: 0),
          CityRate(name: 'Chennai', ratePerKg: 0),
          CityRate(name: 'Pickup (no shipping)', ratePerKg: 0),
        ],
        volumetricEnabled: true,
        volumetricDivisorCm3PerKg: 5000,
      ),
      printing: PrintSettings(
        methods: {
          PrintMethod.none: PrintMethodSettings(
            enabled: true,
            basePerPiece: 0,
            extraPerColour: 0,
            plateCostPerColour: 0,
            minimumQuantity: 1,
            smallOrderPremiumPercent: 0,
          ),
          PrintMethod.flexo: PrintMethodSettings(
            enabled: true,
            basePerPiece: 4,
            extraPerColour: 3,
            plateCostPerColour: 400,
            minimumQuantity: 500,
            smallOrderPremiumPercent: 40,
          ),
          PrintMethod.offsetLitho: PrintMethodSettings(
            enabled: true,
            basePerPiece: 0,
            extraPerColour: 0,
            plateCostPerColour: 0,
            minimumQuantity: 1,
            smallOrderPremiumPercent: 0,
          ),
          PrintMethod.digital: PrintMethodSettings(
            enabled: true,
            basePerPiece: 0,
            extraPerColour: 0,
            plateCostPerColour: 0,
            minimumQuantity: 1,
            smallOrderPremiumPercent: 0,
          ),
        },
        coverageMultipliers: {
          PrintCoverage.light: 0.8,
          PrintCoverage.medium: 1.0,
          PrintCoverage.heavy: 1.3,
        },
        chargePerFace: true,
      ),
      applyMarkupToPrinting: true,
      showDetailedBreakdown: false,
    );
