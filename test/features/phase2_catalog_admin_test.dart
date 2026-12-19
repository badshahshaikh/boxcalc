
import 'package:boxtrack/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('catalog shows standard sizes and WhatsApp/demo onboarding', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BoxmanApp());
    await tester.pumpAndSettle();

    expect(find.text('How it works'), findsOneWidget);
    expect(find.textContaining('WhatsApp support'), findsWidgets);
    expect(find.text('22x22x22 in'), findsOneWidget);
    expect(find.text('24x24x24 in'), findsOneWidget);
    expect(find.text('36x36x36 in'), findsOneWidget);
    expect(find.text('Fast dispatch'), findsWidgets);
  });

  testWidgets('selecting standard size prefills calculator dimensions', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BoxmanApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('preset-std-22x22x22')));
    await tester.pumpAndSettle();

    expect(find.text('Calculate price'), findsOneWidget);
    // 22x22x22 preset should prefill L/W/H.
    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    final values = fields.map((f) => f.controller?.text ?? '').toList();
    expect(values.where((v) => v == '22' || v == '22.0').length, greaterThanOrEqualTo(3));
  });

  testWidgets('calculator shows white/brown only and printed-sides pricing', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BoxmanApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Universal Box'));
    await tester.pumpAndSettle();

    expect(find.text('White'), findsOneWidget);
    expect(find.text('Brown'), findsOneWidget);
    expect(find.text('Red'), findsNothing);
    expect(find.text('Printing'), findsOneWidget);
    expect(find.textContaining('per printed side'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    expect(find.text('4'), findsWidgets);
  });

  testWidgets('admin tab is gated for customer and editable for admin role', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BoxmanApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Customer view'), findsOneWidget);
    expect(find.textContaining('Rates and pricing are managed by admin'), findsOneWidget);
    expect(find.text('Admin rates & catalog'), findsNothing);

    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin / Seller').last);
    await tester.pumpAndSettle();

    expect(find.text('Admin rates & catalog'), findsOneWidget);
    expect(find.text('Rates & GST'), findsOneWidget);
    expect(find.text('Print rate per printed side'), findsOneWidget);
    expect(find.text('Standard sizes'), findsWidgets);
  });
}
