
import 'package:boxtrack/app.dart';
import 'package:boxtrack/data/local/sample_local_repo.dart';
import 'package:boxtrack/data/local/sample_store.dart';
import 'package:boxtrack/domain/models/enums.dart';
import 'package:boxtrack/domain/models/money.dart';
import 'package:boxtrack/domain/models/sample_request.dart';
import 'package:boxtrack/features/samples/admin_samples_screen.dart';
import 'package:flutter/material.dart';
import 'package:boxtrack/widgets/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('sample booking form validates required fields', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BoxmanApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('catalog-book-sample')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('submit-sample-booking')));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Phone is required'), findsOneWidget);
    expect(find.text('Address is required'), findsOneWidget);
  });

  testWidgets('preset book sample pre-fills size and submits confirmation', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BoxmanApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('preset-book-sample-std-22x22x22')));
    await tester.pumpAndSettle();

    expect(find.textContaining('22x22x22 in'), findsWidgets);

    await tester.enterText(find.byKey(const Key('sample-name')), 'Rahul');
    await tester.enterText(find.byKey(const Key('sample-phone')), '9876543210');
    await tester.enterText(find.byKey(const Key('sample-address')), 'Plot 1, Delhi');
    await tester.tap(find.byKey(const Key('submit-sample-booking')));
    await tester.pumpAndSettle();

    expect(find.text('Sample booked'), findsOneWidget);
    expect(find.text('Rahul'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.textContaining('WhatsApp support'), findsWidgets);
    expect(find.text('Requested'), findsOneWidget);
  });

  testWidgets('calculator book sample pre-fills selected spec', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BoxmanApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Universal Box'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();

    final btn = find.byKey(const Key('calculator-book-sample'));
    await tester.scrollUntilVisible(btn, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(btn);
    await tester.pumpAndSettle();

    expect(find.text('Book sample'), findsWidgets);
    expect(find.text('White'), findsWidgets);
  });

  testWidgets('admin samples screen is gated and allows status updates', (tester) async {
    final repo = SampleLocalRepo();
    await repo.save(SampleRequest(
      id: 's1',
      name: 'Test User',
      phone: '9999999999',
      address: 'Delhi',
      ply: 3,
      quality: 'Standard',
      paperType: PaperType.brown,
      lengthIn: 12, widthIn: 12, heightIn: 12,
      shippingOrPorterCharge: Money.dec(0),
      status: SampleStatus.requested,
      createdAt: DateTime(2026, 1, 1),
    ));
    final store = SampleStore(repo: repo);
    await store.load();

    await tester.pumpWidget(MaterialApp(theme: buildLightTheme(), home: AdminSamplesScreen(role: UserRole.customer, store: store)));
    expect(find.textContaining('Admin/Seller access required'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(theme: buildLightTheme(), home: AdminSamplesScreen(role: UserRole.adminSeller, store: store)));
    await tester.pumpAndSettle();
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('Requested'), findsWidgets);

    await tester.tap(find.byKey(const Key('sample-status-s1-approved')));
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsWidgets);
  });
}
