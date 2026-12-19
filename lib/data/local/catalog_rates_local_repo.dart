
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/catalog_config.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/money.dart';
import '../../domain/models/ply_option.dart';
import '../../domain/models/standard_size_preset.dart';
import '../../domain/repositories/catalog_rates_repo.dart';
import 'legacy_migration.dart';

class CatalogRatesLocalRepo implements CatalogRatesRepo {
  static const _key = 'boxtrack.catalog_config.v1';
  CatalogConfig? _cache;

  static CatalogConfig seed() {
    return CatalogConfig(
      standardSizes: const [
        StandardSizePreset(id: 'std-8x8x8', name: '8 x 8 x 8', lengthIn: 8, widthIn: 8, heightIn: 8, defaultPly: 3, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-10x10x10', name: '10 x 10 x 10', lengthIn: 10, widthIn: 10, heightIn: 10, defaultPly: 3, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-12x12x12', name: '12 x 12 x 12', lengthIn: 12, widthIn: 12, heightIn: 12, defaultPly: 3, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-14x14x14', name: '14 x 14 x 14', lengthIn: 14, widthIn: 14, heightIn: 14, defaultPly: 5, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-16x16x16', name: '16 x 16 x 16', lengthIn: 16, widthIn: 16, heightIn: 16, defaultPly: 5, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-18x18x18', name: '18 x 18 x 18', lengthIn: 18, widthIn: 18, heightIn: 18, defaultPly: 5, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-20x20x20', name: '20 x 20 x 20', lengthIn: 20, widthIn: 20, heightIn: 20, defaultPly: 5, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-22x22x22', name: '22 x 22 x 22', lengthIn: 22, widthIn: 22, heightIn: 22, defaultPly: 5, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-24x24x24', name: '24 x 24 x 24', lengthIn: 24, widthIn: 24, heightIn: 24, defaultPly: 7, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-28x28x28', name: '28 x 28 x 28', lengthIn: 28, widthIn: 28, heightIn: 28, defaultPly: 7, defaultPaper: PaperType.brown, fastDispatch: false, enabled: true),
        StandardSizePreset(id: 'std-30x30x30', name: '30 x 30 x 30', lengthIn: 30, widthIn: 30, heightIn: 30, defaultPly: 7, defaultPaper: PaperType.brown, fastDispatch: false, enabled: true),
        StandardSizePreset(id: 'std-36x36x36', name: '36 x 36 x 36', lengthIn: 36, widthIn: 36, heightIn: 36, defaultPly: 7, defaultPaper: PaperType.brown, fastDispatch: false, enabled: true),
        StandardSizePreset(id: 'std-18x12x12', name: '18 x 12 x 12', lengthIn: 18, widthIn: 12, heightIn: 12, defaultPly: 3, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-24x18x18', name: '24 x 18 x 18', lengthIn: 24, widthIn: 18, heightIn: 18, defaultPly: 5, defaultPaper: PaperType.brown, fastDispatch: true, enabled: true),
        StandardSizePreset(id: 'std-12x9x6', name: '12 x 9 x 6', lengthIn: 12, widthIn: 9, heightIn: 6, defaultPly: 3, defaultPaper: PaperType.white, fastDispatch: true, enabled: true),
      ],
      plyOptions: [
        PlyOption(id: 'ply3', label: '3 ply', plyCount: 3, enabled: true, baseRatePerKg: Money.dec(36)),
        PlyOption(id: 'ply5', label: '5 ply', plyCount: 5, enabled: true, baseRatePerKg: Money.dec(40)),
        PlyOption(id: 'ply7', label: '7 ply', plyCount: 7, enabled: true, baseRatePerKg: Money.dec(47)),
      ],
      printRatePerSide: const DecimalRateValue('2.00'),
      whitePaperRatePerKg: const DecimalRateValue('57'),
      brownPaperRatePerKg: const DecimalRateValue('36'),
      gstPercent: const DecimalRateValue('5'),
      applyGstToShipping: false,
      defaultShippingOrPorter: const DecimalRateValue('0'),
      whatsappNumber: '919999999999',
      whatsappDefaultMessage: 'Hi, I want to order corrugated boxes. Please share details.',
      showDemoOnboarding: true,
    );
  }

  Future<CatalogConfig> load() async {
    if (_cache != null) return _cache!;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      _cache = seed();
      await save(_cache!);
      return _cache!;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) throw const FormatException('Invalid config');
      final migrated = LegacyMigration.migrateSettingsMap(decoded.cast<String, dynamic>());
      final merged = <String, dynamic>{...seed().toJson(), ...migrated};
      _cache = CatalogConfig.fromJson(merged);
    } catch (_) {
      _cache = seed();
    }
    return _cache!;
  }

  Future<void> save(CatalogConfig config) async {
    _cache = config;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(config.toJson()));
  }

  @override
  Future<List<PlyOption>> getPlyOptions() async => (await load()).plyOptions;

  @override
  Future<void> savePlyOptions(List<PlyOption> options) async {
    final current = await load();
    await save(current.copyWith(plyOptions: options));
  }

  @override
  Future<List<StandardSizePreset>> getStandardSizes() async => (await load()).standardSizes;

  @override
  Future<void> saveStandardSizes(List<StandardSizePreset> presets) async {
    final current = await load();
    await save(current.copyWith(standardSizes: presets));
  }

  @override
  Future<DecimalRate> getPrintRatePerSide() async => DecimalRate((await load()).printRatePerSide.value);

  @override
  Future<void> savePrintRatePerSide(DecimalRate rate) async {
    final current = await load();
    await save(current.copyWith(printRatePerSide: DecimalRateValue(rate.value)));
  }

  @override
  Future<Map<String, DecimalRate>> getPaperRates() async {
    final c = await load();
    return {
      'white': DecimalRate(c.whitePaperRatePerKg.value),
      'brown': DecimalRate(c.brownPaperRatePerKg.value),
    };
  }

  @override
  Future<void> savePaperRates(Map<String, DecimalRate> rates) async {
    final current = await load();
    await save(current.copyWith(
      whitePaperRatePerKg: DecimalRateValue((rates['white'] ?? DecimalRate(current.whitePaperRatePerKg.value)).value),
      brownPaperRatePerKg: DecimalRateValue((rates['brown'] ?? DecimalRate(current.brownPaperRatePerKg.value)).value),
    ));
  }
}
