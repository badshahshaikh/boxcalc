
import 'dart:convert';

import '../data/local/legacy_migration.dart';
import '../models/settings.dart';
import 'defaults.dart';

/// The browser key used by shared_preferences.
const String settingsStorageKey = 'boxtrack.settings.v1';

String encodeSettings(AppSettings settings) => jsonEncode(settings.toJson());

/// Saved settings are merged over defaults, so a value added in a later
/// version always has a valid seed without losing the user's other edits.
AppSettings decodeSettings(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    throw const FormatException('Stored settings are not a JSON object.');
  }
  final migrated = LegacyMigration.migrateSettingsMap(_stringifyKeys(decoded));
  final merged = deepMerge(defaultSettings().toJson(), migrated);
  return AppSettings.fromJson(merged);
}

Map<String, dynamic> deepMerge(
  Map<String, dynamic> base,
  Map<String, dynamic> override,
) {
  final result = <String, dynamic>{...base};
  for (final entry in override.entries) {
    final baseValue = base[entry.key];
    if (baseValue is Map<String, dynamic> && entry.value is Map) {
      result[entry.key] = deepMerge(baseValue, _stringifyKeys(entry.value));
    } else {
      result[entry.key] = entry.value;
    }
  }
  return result;
}

Map<String, dynamic> _stringifyKeys(Map raw) => raw.map(
      (key, value) => MapEntry(key.toString(), value),
    );
