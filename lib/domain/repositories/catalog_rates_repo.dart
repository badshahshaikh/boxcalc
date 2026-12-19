
import '../models/ply_option.dart';
import '../models/standard_size_preset.dart';

abstract class CatalogRatesRepo {
  Future<List<PlyOption>> getPlyOptions();
  Future<void> savePlyOptions(List<PlyOption> options);

  Future<List<StandardSizePreset>> getStandardSizes();
  Future<void> saveStandardSizes(List<StandardSizePreset> presets);

  /// Admin-managed print rate per printed side (INR).
  Future<DecimalRate> getPrintRatePerSide();
  Future<void> savePrintRatePerSide(DecimalRate rate);

  /// Paper rates by paper type key (white/brown) in INR/kg.
  Future<Map<String, DecimalRate>> getPaperRates();
  Future<void> savePaperRates(Map<String, DecimalRate> rates);
}

/// Small value object to avoid importing Decimal in every consumer signature.
class DecimalRate {
  final String value;
  const DecimalRate(this.value);
  @override
  String toString() => value;
}
