
import 'package:boxtrack/data/local/legacy_migration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LegacyMigration', () {
    test('maps legacy red paper/color to brown', () {
      expect(LegacyMigration.migratePaperName('red'), 'brown');
      expect(LegacyMigration.migratePaperName('white'), 'white');
      expect(LegacyMigration.migratePaperName('brown'), 'brown');
      expect(LegacyMigration.migratePaperName('unknown'), 'brown');
    });

    test('migrates box spec map color and preserves other fields', () {
      final migrated = LegacyMigration.migrateBoxSpecMap({
        'color': 'red',
        'length': 12,
        'width': 10,
        'height': 8,
        'printFaces': 2,
      });

      expect(migrated['color'], 'brown');
      expect(migrated['length'], 12);
      expect(migrated['printFaces'], 2);
      expect(migrated['printedSides'], 2);
    });

    test('drops legacy red rate keys but preserves others', () {
      final migrated = LegacyMigration.migratePaperRatesMap({
        'paper': {
          'kraftLiner': 36,
          'whiteLiner': 57,
          'redLiner': 60,
          'fluting': 30,
        },
        'other': true,
      });

      final paper = migrated['paper'] as Map;
      expect(paper.containsKey('redLiner'), isFalse);
      expect(paper['whiteLiner'], 57);
      expect(paper['kraftLiner'], 36);
      expect(migrated['other'], true);
    });

    test('migrates nested settings map safely', () {
      final migrated = LegacyMigration.migrateSettingsMap({
        'paper': {'redLiner': 60, 'whiteLiner': 57, 'kraftLiner': 36},
        'defaultSpec': {'color': 'red', 'quantity': 100},
        'orders': [
          {
            'spec': {'paperType': 'red', 'ply': 5},
            'customer': {'name': 'A'},
          }
        ],
      });

      expect((migrated['paper'] as Map).containsKey('redLiner'), isFalse);
      expect(((migrated['defaultSpec'] as Map)['color']), 'brown');
      final order = (migrated['orders'] as List).first as Map;
      expect(((order['spec'] as Map)['paperType']), 'brown');
      expect(((order['customer'] as Map)['name']), 'A');
    });
  });
}
