
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/sample_request.dart';
import '../../domain/repositories/sample_repo.dart';
import 'legacy_migration.dart';

class SampleLocalRepo implements SampleRepo {
  static const storageKey = 'boxtrack.samples.v1';

  @override
  Future<void> save(SampleRequest request) async {
    final items = await _loadAll();
    final idx = items.indexWhere((e) => e.id == request.id);
    if (idx >= 0) {
      items[idx] = request;
    } else {
      items.insert(0, request);
    }
    await _saveAll(items);
  }

  @override
  Future<SampleRequest?> getById(String id) async {
    final items = await _loadAll();
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<SampleRequest>> list({String? phone, SampleStatus? status}) async {
    var items = await _loadAll();
    if (phone != null && phone.isNotEmpty) {
      items = items.where((e) => e.phone == phone).toList();
    }
    if (status != null) {
      items = items.where((e) => e.status == status).toList();
    }
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<List<SampleRequest>> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return <SampleRequest>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <SampleRequest>[];
      final out = <SampleRequest>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final map = item.map((k, v) => MapEntry(k.toString(), v));
        final migrated = LegacyMigration.migrateSettingsMap({'samples': [map]});
        final migratedList = migrated['samples'];
        final migratedMap = (migratedList is List && migratedList.isNotEmpty && migratedList.first is Map)
            ? (migratedList.first as Map).cast<String, dynamic>()
            : map.cast<String, dynamic>();
        // also migrate direct paperType on sample record
        if (migratedMap['paperType'] is String) {
          migratedMap['paperType'] = LegacyMigration.migratePaperName(migratedMap['paperType'] as String);
        }
        out.add(SampleRequest.fromJson(migratedMap));
      }
      return out;
    } catch (_) {
      return <SampleRequest>[];
    }
  }

  Future<void> _saveAll(List<SampleRequest> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }
}
