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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.surface,
        title: const Text('Reset all settings?'),
        content: const Text(
          'Every rate, factor and allowance returns to its default value.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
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
          theme: buildTheme(),
          home: Scaffold(
            body: SafeArea(child: _body()),
            bottomNavigationBar: _navigation(),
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
      default:
        return SettingsScreen(
          settings: _store.settings,
          onChanged: (next) => _store.save(next),
          onReset: _confirmReset,
          storageError: _store.loadError,
        );
    }
  }

  Widget _navigation() {
    return BottomNavigationBar(
      currentIndex: _tab,
      onTap: (index) => setState(() {
        _tab = index;
        if (index == 0) _comingNext = null;
      }),
      backgroundColor: AppPalette.surface,
      selectedItemColor: AppPalette.gold,
      unselectedItemColor: AppPalette.muted,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_outlined),
          label: 'Catalog',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calculate_outlined),
          label: 'Calculate',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings_outlined),
          label: 'Settings',
        ),
      ],
    );
  }
}
