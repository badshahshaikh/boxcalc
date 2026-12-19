
import '../../domain/models/enums.dart';

/// Tolerant, non-destructive migration helpers for legacy local data.
/// Never throws on unknown/legacy values; maps to safe defaults.
class LegacyMigration {
  /// Maps legacy paper/color names to the supported domain paper types.
  /// Legacy "red" -> "brown".
  static String migratePaperName(String? raw) {
    return PaperTypeX.fromLegacyName(raw).name;
  }

  /// Migrates a stored box-spec-like map in place (returns a new map).
  /// - color/paperType "red" -> "brown"
  /// - removes unknown printing-method-era fields are left intact (non-destructive)
  static Map<String, dynamic> migrateBoxSpecMap(Map<String, dynamic> input) {
    final out = Map<String, dynamic>.from(input);
    final rawColor = (out['paperType'] ?? out['color']) as String?;
    final migrated = migratePaperName(rawColor);
    if (out.containsKey('color')) out['color'] = migrated;
    if (out.containsKey('paperType')) out['paperType'] = migrated;

    // Normalize print faces/sides field naming.
    if (!out.containsKey('printedSides') && out.containsKey('printFaces')) {
      final faces = out['printFaces'];
      if (faces is num) out['printedSides'] = faces.toInt().clamp(0, 4);
    }
    return out;
  }

  /// Migrates a paper-rates/settings map to remove legacy red keys while
  /// preserving white/brown/kraft values.
  static Map<String, dynamic> migratePaperRatesMap(Map<String, dynamic> input) {
    final out = Map<String, dynamic>.from(input);
    // Common legacy shapes.
    out.remove('redLiner');
    out.remove('red');
    // Nested maps
    for (final key in ['paperRates', 'paper', 'rates']) {
      final v = out[key];
      if (v is Map) {
        final nested = Map<String, dynamic>.from(v.map((k, val) => MapEntry(k.toString(), val)));
        nested.remove('redLiner');
        nested.remove('red');
        // if keyed by color names
        if (nested.containsKey('brown') || nested.containsKey('white') || nested.containsKey('red')) {
          nested.remove('red');
        }
        out[key] = nested;
      }
    }
    return out;
  }

  /// Migrates a full settings JSON map (tolerant). Keeps unknown keys.
  static Map<String, dynamic> migrateSettingsMap(Map<String, dynamic> input) {
    var out = Map<String, dynamic>.from(input);
    out = migratePaperRatesMap(out);

    // migrate default spec if present
    final spec = out['defaultSpec'] ?? out['boxSpec'];
    if (spec is Map) {
      final migratedSpec = migrateBoxSpecMap(spec.map((k, v) => MapEntry(k.toString(), v)));
      if (out.containsKey('defaultSpec')) out['defaultSpec'] = migratedSpec;
      if (out.containsKey('boxSpec')) out['boxSpec'] = migratedSpec;
    }

    // migrate any stored order/sample line items
    for (final listKey in ['orders', 'samples', 'history']) {
      final list = out[listKey];
      if (list is List) {
        out[listKey] = list.map((item) {
          if (item is! Map) return item;
          final m = item.map((k, v) => MapEntry(k.toString(), v));
          final innerSpec = m['spec'] ?? m['boxSpec'] ?? m['line'];
          if (innerSpec is Map) {
            final migrated = migrateBoxSpecMap(innerSpec.map((k, v) => MapEntry(k.toString(), v)));
            if (m.containsKey('spec')) m['spec'] = migrated;
            if (m.containsKey('boxSpec')) m['boxSpec'] = migrated;
            if (m.containsKey('line')) m['line'] = migrated;
          }
          if (m['paperType'] is String) m['paperType'] = migratePaperName(m['paperType'] as String);
          return m;
        }).toList();
      }
    }

    return out;
  }
}
