import 'package:boxtrack/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/shared_preferences');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getAll') return <String, Object>{};
      return true;
    });
  });

  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, null));

  testWidgets('catalog opens and a calculation renders end to end', (tester) async {
    await tester.pumpWidget(const BoxmanApp());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Universal Box'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.calculate_outlined));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Board grade'), findsOneWidget);

    final calc = find.byKey(const Key('calculate-button'));
    await tester.scrollUntilVisible(calc, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(calc, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final resultCard = find.byKey(const Key('result-card'));
    await tester.scrollUntilVisible(resultCard, 300, scrollable: find.byType(Scrollable).first);
    expect(resultCard, findsOneWidget);
    expect(find.text('Calculation result'), findsOneWidget);
    expect(find.textContaining('ORDER TOTAL'), findsWidgets);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Paper prices (per kg)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Reset everything to defaults'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Reset everything to defaults'), findsOneWidget);
  });
}
