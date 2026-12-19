
import 'package:flutter/material.dart';

import 'data/local/auth_local_repo.dart';
import 'data/local/catalog_config_store.dart';
import 'data/local/sample_store.dart';
import 'domain/auth/permission.dart';
import 'domain/models/enums.dart';
import 'domain/models/standard_size_preset.dart';
import 'engine/calculation_exception.dart';
import 'engine/calculator.dart';
import 'features/admin/admin_rates_screen.dart';
import 'features/samples/admin_samples_screen.dart';
import 'features/samples/sample_booking_screen.dart';
import 'models/box_spec.dart';
import 'models/breakdown.dart';
import 'models/enums.dart';
import 'screens/catalog_screen.dart';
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
  final CatalogConfigStore _catalogStore = CatalogConfigStore();
  final AuthLocalRepo _authRepo = AuthLocalRepo();
  final SampleStore _sampleStore = SampleStore();
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  UserRole _role = UserRole.customer;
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
    _catalogStore.addListener(_onCatalogChanged);
    _store.load();
    _catalogStore.load();
    _sampleStore.load();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final session = await _authRepo.currentSession();
    if (!mounted) return;
    setState(() => _role = session?.role ?? UserRole.customer);
  }

  @override
  void dispose() {
    _store.removeListener(_onSettingsChanged);
    _catalogStore.removeListener(_onCatalogChanged);
    _store.dispose();
    _catalogStore.dispose();
    _sampleStore.dispose();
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

  void _onCatalogChanged() {
    if (mounted) setState(() {});
  }

  void _updateSpec(BoxSpec next) {
    setState(() {
      _spec = next;
      _result = null;
      _error = null;
    });
  }

  void _applyPreset(StandardSizePreset preset) {
    _updateSpec(_spec.copyWith(
      length: preset.lengthIn,
      width: preset.widthIn,
      height: preset.heightIn,
      unit: DimensionUnit.inch,
      color: preset.defaultPaper == PaperType.white ? BoxColor.white : BoxColor.brown,
      grade: switch (preset.defaultPly) { 5 => BoardGrade.ply5, 7 => BoardGrade.ply7, _ => BoardGrade.ply3 },
    ));
    setState(() {
      _tab = 1;
      _comingNext = null;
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

  Future<void> _setRole(UserRole role) async {
    await _authRepo.signInAsRole(role);
    if (!mounted) return;
    setState(() => _role = role);
  }

  void _openBookSample({SampleBookingPrefill? prefill}) {
    _navKey.currentState?.push(MaterialPageRoute(
      builder: (_) => SampleBookingScreen(config: _catalogStore.config, store: _sampleStore, prefill: prefill),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_store, _catalogStore]),
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navKey,
          title: 'Boxman',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: ThemeMode.system,
          home: Builder(builder: (context) {
            final c = context.colors;
            return Scaffold(
              backgroundColor: c.background,
              body: SafeArea(child: _body()),
              bottomNavigationBar: _navigation(context),
            );
          }),
        );
      },
    );
  }

  Widget _body() {
    if (_store.loading || _catalogStore.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_tab == 0 && _comingNext != null) {
      return ComingNextScreen(name: _comingNext!, onBack: () => setState(() => _comingNext = null));
    }
    final config = _catalogStore.config;
    switch (_tab) {
      case 0:
        return CatalogScreen(
          config: config,
          role: _role,
          onRoleChanged: _setRole,
          onOpen: (id) {
            if (id == 'universal') {
              setState(() { _comingNext = null; _tab = 1; });
            } else {
              setState(() => _comingNext = switch (id) { 'lock' => 'Lock Bottom', 'paper' => 'Paper', 'sheet' => 'Sheet', _ => 'Coming next' });
            }
          },
          onSelectPreset: _applyPreset,
          onDismissDemo: () => _catalogStore.save(config.copyWith(showDemoOnboarding: false)),
          onBookSample: () => _openBookSample(),
          onBookSamplePreset: (preset) => _openBookSample(prefill: SampleBookingPrefill(
            standardSizeId: preset.id,
            lengthIn: preset.lengthIn,
            widthIn: preset.widthIn,
            heightIn: preset.heightIn,
            ply: preset.defaultPly,
            paperType: preset.defaultPaper,
          )),
        );
      case 1:
        return UniversalBoxScreen(
          spec: _spec,
          onSpecChanged: _updateSpec,
          settings: _store.settings,
          catalogConfig: config,
          result: _result,
          error: _error,
          onCalculate: _calculate,
          onBack: () => setState(() => _tab = 0),
          onBookSample: () => _openBookSample(prefill: SampleBookingPrefill(
            lengthIn: _spec.length,
            widthIn: _spec.width,
            heightIn: _spec.height,
            ply: switch (_spec.grade) { BoardGrade.mono => 1, BoardGrade.ply3 => 3, BoardGrade.ply5 => 5, BoardGrade.ply7 => 7 },
            paperType: _spec.color == BoxColor.white ? PaperType.white : PaperType.brown,
            quality: _spec.quality,
          )),
        );
      case 2:
        return const _HistoryEmptyState();
      default:
        return AdminRatesScreen(
          role: _role,
          store: _catalogStore,
          onRoleChanged: _setRole,
          onOpenSamples: () => _navKey.currentState?.push(MaterialPageRoute(
            builder: (_) => AdminSamplesScreen(role: _role, store: _sampleStore),
          )),
        );
    }
  }

  Widget _navigation(BuildContext context) {
    final c = context.colors;
    final isAdmin = RbacPolicy.can(_role, Permission.manageRatesAndPresets);
    Widget icon(IconData outlined, IconData filled, bool selected) {
      return AnimatedContainer(
        duration: AppMotion.duration(context),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: selected ? c.accentSoft : Colors.transparent, borderRadius: BorderRadius.circular(AppRadius.chip)),
        child: Icon(selected ? filled : outlined, size: 22),
      );
    }

    return Container(
      decoration: BoxDecoration(color: c.surface, border: Border(top: BorderSide(color: c.line))),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (index) => setState(() { _tab = index; if (index == 0) _comingNext = null; }),
          backgroundColor: c.surface,
          selectedItemColor: c.accent,
          unselectedItemColor: c.muted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(icon: icon(Icons.grid_view_outlined, Icons.grid_view_rounded, _tab == 0), label: 'Catalog'),
            BottomNavigationBarItem(icon: icon(Icons.calculate_outlined, Icons.calculate, _tab == 1), label: 'Calculate'),
            BottomNavigationBarItem(icon: icon(Icons.history_outlined, Icons.history, _tab == 2), label: 'History'),
            BottomNavigationBarItem(icon: icon(isAdmin ? Icons.admin_panel_settings_outlined : Icons.settings_outlined, isAdmin ? Icons.admin_panel_settings : Icons.settings, _tab == 3), label: isAdmin ? 'Admin' : 'Settings'),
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
        const AppPage(child: AppHeader(title: 'History', subtitle: 'Your recent calculations will appear here.')),
        Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Center(
            child: Container(
              width: 72, height: 72,
              decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(AppRadius.card), border: Border.all(color: c.line)),
              child: Icon(Icons.history, color: c.muted, size: 32),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.x16),
          child: Center(child: Text('No calculations yet.\nRun a calculation to see it here later.', textAlign: TextAlign.center, style: TextStyle(color: c.muted, fontSize: 14, height: 1.5))),
        ),
      ],
    );
  }
}
