
import 'package:flutter/material.dart';

import 'engine/calculation_exception.dart';
import 'engine/calculator.dart';
import 'models/box_spec.dart';
import 'models/breakdown.dart';
import 'models/enums.dart';
import 'screens/catalog_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/universal_box_screen.dart';
import 'settings/settings_store.dart';
import 'widgets/app_theme.dart';
import 'widgets/ui_kit.dart';

class BoxmanApp extends StatefulWidget {
  const BoxmanApp({super.key});

  @override
  State<BoxmanApp> createState() => _BoxmanAppState();
}

class _BoxmanAppState extends State<BoxmanApp> {
  final SettingsStore _store = SettingsStore();

  int _tab = 0;
  String? _comingNext;
  BoxSpec _spec = const BoxSpec(
    length: 12,
    width: 12,
    height: 12,
    unit: DimensionUnit.inch,
    grade: BoardGrade.ply3,
    color: BoxColor.brown,
    shape: CartonShape.rsc,
    quality: Quality.economy,
    city: 'Delhi/NCR',
    quantity: 500,
  );
  CalculationResult? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onSettingsChanged);
    _store.load();
  }

  @override
  void dispose() {
    _store.removeListener(_onSettingsChanged);
    _store.dispose();
    super.dispose();
  }

  void _onSettingsChanged() {
    final cities = _store.settings.shipping.cities;
    if (cities.isNotEmpty && !cities.any((c) => c.name == _spec.city)) {
      _spec = _spec.copyWith(city: cities.first.name);
    }
    if (cities.isEmpty && _spec.city.isNotEmpty) {
      _spec = _spec.copyWith(city: '');
    }
    _result = null;
    _error = null;
    if (mounted) setState(() {});
  }

  void _updateSpec(BoxSpec next) {
    setState(() {
      _spec = next;
      _result = null;
      _error = null;
    });
  }

  void _calculate() {
    try {
      final result = calculate(_spec, _store.settings);
      setState(() {
        _result = result;
        _error = null;
      });
    } on CalculationException catch (e) {
      setState(() {
        _result = null;
        _error = e.message;
      });
    }
  }

  Future<void> _confirmReset() async {
    final c = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.surface,
        title: Text('Reset all settings?', style: TextStyle(color: c.text)),
        content: Text(
          'Every rate, factor and allowance returns to its default value.',
          style: TextStyle(color: c.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.danger, foregroundColor: c.onAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _store.reset();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Boxman',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: ThemeMode.system,
          home: Builder(
            builder: (context) {
              final c = context.colors;
              return Scaffold(
                backgroundColor: c.background,
                body: SafeArea(child: _body()),
                bottomNavigationBar: _navigation(context),
              );
            },
          ),
        );
      },
    );
  }

  Widget _body() {
    if (_store.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_tab == 0 && _comingNext != null) {
      return ComingNextScreen(
        name: _comingNext!,
        onBack: () => setState(() => _comingNext = null),
      );
    }
    switch (_tab) {
      case 0:
        return CatalogScreen(
          onOpen: (id) {
            if (id == 'universal') {
              setState(() {
                _comingNext = null;
                _tab = 1;
              });
            } else {
              setState(() => _comingNext = switch (id) {
                    'lock' => 'Lock Bottom',
                    'paper' => 'Paper',
                    'sheet' => 'Sheet',
                    _ => 'Coming next',
                  });
            }
          },
        );
      case 1:
        return UniversalBoxScreen(
          spec: _spec,
          onSpecChanged: _updateSpec,
          settings: _store.settings,
          result: _result,
          error: _error,
          onCalculate: _calculate,
          onBack: () => setState(() => _tab = 0),
        );
      case 2:
        return const _HistoryEmptyState();
      default:
        return SettingsScreen(
          settings: _store.settings,
          onChanged: (next) => _store.save(next),
          onReset: _confirmReset,
          storageError: _store.loadError,
        );
    }
  }

  Widget _navigation(BuildContext context) {
    final c = context.colors;
    Widget icon(IconData outlined, IconData filled, bool selected) {
      return AnimatedContainer(
        duration: AppMotion.duration(context),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Icon(selected ? filled : outlined, size: 22),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (index) => setState(() {
            _tab = index;
            if (index == 0) _comingNext = null;
          }),
          backgroundColor: c.surface,
          selectedItemColor: c.accent,
          unselectedItemColor: c.muted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: icon(Icons.grid_view_outlined, Icons.grid_view_rounded, _tab == 0),
              label: 'Catalog',
            ),
            BottomNavigationBarItem(
              icon: icon(Icons.calculate_outlined, Icons.calculate, _tab == 1),
              label: 'Calculate',
            ),
            BottomNavigationBarItem(
              icon: icon(Icons.history_outlined, Icons.history, _tab == 2),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: icon(Icons.settings_outlined, Icons.settings, _tab == 3),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryEmptyState extends StatelessWidget {
  const _HistoryEmptyState();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        const AppPage(
          child: AppHeader(
            title: 'History',
            subtitle: 'Your recent calculations will appear here.',
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: c.surface2,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(color: c.line),
              ),
              child: Icon(Icons.history, color: c.muted, size: 32),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.x16),
          child: Center(
            child: Text(
              'No calculations yet.\nRun a calculation to see it here later.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.muted, fontSize: 14, height: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
