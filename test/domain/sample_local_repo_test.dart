
import 'package:boxtrack/data/local/sample_local_repo.dart';
import 'package:boxtrack/domain/models/enums.dart';
import 'package:boxtrack/domain/models/money.dart';
import 'package:boxtrack/domain/models/sample_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves and lists sample requests', () async {
    final repo = SampleLocalRepo();
    final req = SampleRequest(
      id: 's1',
      name: 'A',
      phone: '9999999999',
      address: 'Delhi',
      ply: 3,
      quality: 'Standard',
      paperType: PaperType.brown,
      lengthIn: 12,
      widthIn: 10,
      heightIn: 8,
      shippingOrPorterCharge: Money.dec(50),
      status: SampleStatus.requested,
      createdAt: DateTime(2026, 1, 1),
    );
    await repo.save(req);

    final items = await repo.list();
    expect(items.length, 1);
    expect(items.first.id, 's1');
    expect(items.first.paperType, PaperType.brown);
    expect(items.first.shippingOrPorterCharge, Money.dec(50));
  });

  test('updates status by saving same id', () async {
    final repo = SampleLocalRepo();
    final req = SampleRequest(
      id: 's2',
      name: 'B',
      phone: '8888888888',
      address: 'Noida',
      ply: 5,
      quality: 'Premium',
      paperType: PaperType.white,
      lengthIn: 22,
      widthIn: 22,
      heightIn: 22,
      shippingOrPorterCharge: Money.dec(0),
      status: SampleStatus.requested,
      createdAt: DateTime(2026, 1, 2),
    );
    await repo.save(req);
    await repo.save(req.copyWith(status: SampleStatus.approved));

    final loaded = await repo.getById('s2');
    expect(loaded?.status, SampleStatus.approved);
  });
}
