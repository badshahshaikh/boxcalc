import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/settings.dart';
import '../widgets/app_theme.dart';
import '../widgets/number_field.dart';
import '../widgets/ui_kit.dart';
import '../settings/defaults.dart';

class SettingsScreen extends StatelessWidget {
  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;
  final VoidCallback onReset;
  final String? storageError;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.onReset,
    this.storageError,
  });

  @override
  Widget build(BuildContext context) {
    final issues = settingsIssues(settings);
    final d = defaultSettings();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
      children: [
        const AppHeader(
          title: 'Settings',
          subtitle: 'Change rates and costs. Saved in this browser automatically.',
        ),
        if (storageError != null) ErrorBanner(message: storageError!),
        if (issues.isNotEmpty)
          ErrorBanner(message: issues.take(3).join('\n')),
        _topSwitch(
          'Show detailed breakdown',
          'Show the full cost breakdown on the result card.',
          settings.showDetailedBreakdown,
          (v) => onChanged(settings.copyWith(showDetailedBreakdown: v)),
        ),
        const SizedBox(height: 8),
        _Group(
          title: 'Paper prices (per kg)',
          subtitle: 'What you pay for paper and glue. Indicative - replace with your supplier quote.',
          initiallyExpanded: true,
          onReset: () => onChanged(settings.copyWith(paper: d.paper)),
          children: [
            _moneyField(
              label: 'Brown paper (kraft) - Economy',
              hint: 'Typical in India: Rs 32 to 45 per kg',
              value: settings.paper.kraftByQuality[Quality.economy] ?? settings.paper.kraftLiner,
              onChanged: (v) => _setKraft(Quality.economy, v),
            ),
            _moneyField(
              label: 'Brown paper (kraft) - Standard',
              hint: 'Typical in India: Rs 35 to 50 per kg',
              value: settings.paper.kraftByQuality[Quality.standard] ?? settings.paper.kraftLiner,
              onChanged: (v) => _setKraft(Quality.standard, v),
            ),
            _moneyField(
              label: 'Brown paper (kraft) - Premium',
              hint: 'Typical in India: Rs 40 to 55 per kg',
              value: settings.paper.kraftByQuality[Quality.premium] ?? settings.paper.kraftLiner,
              onChanged: (v) => _setKraft(Quality.premium, v),
            ),
            _moneyField(
              label: 'White paper (outer liner)',
              hint: 'Typical in India: Rs 50 to 70 per kg',
              value: settings.paper.whiteLiner,
              onChanged: (v) => onChanged(settings.copyWith(paper: settings.paper.copyWith(whiteLiner: v))),
            ),
            _moneyField(
              label: 'Red paper (outer liner)',
              hint: 'Set your own rate (placeholder).',
              value: settings.paper.redLiner,
              onChanged: (v) => onChanged(settings.copyWith(paper: settings.paper.copyWith(redLiner: v))),
            ),
            _moneyField(
              label: 'Inner/fluting paper',
              hint: 'Typical in India: Rs 25 to 40 per kg',
              value: settings.paper.fluting,
              onChanged: (v) => onChanged(settings.copyWith(paper: settings.paper.copyWith(fluting: v))),
            ),
            _moneyField(
              label: 'Glue (adhesive)',
              hint: 'Typical in India: Rs 20 to 35 per kg',
              value: settings.paper.adhesive,
              onChanged: (v) => onChanged(settings.copyWith(paper: settings.paper.copyWith(adhesive: v))),
            ),
          ],
        ),
        _Group(
          title: 'Costs and profit',
          subtitle: 'Wastage, making cost, overhead and your profit.',
          onReset: () => onChanged(settings.copyWith(
            wastageSlabs: d.wastageSlabs,
            conversion: d.conversion,
            overhead: d.overhead,
            pricing: d.pricing,
            packing: d.packing,
            setupCostPerOrder: d.setupCostPerOrder,
          )),
          children: [
            const _Hint('Wastage by quantity (more waste on small orders)'),
            for (var i = 0; i < settings.wastageSlabs.length; i++)
              _SlabRow(
                slab: settings.wastageSlabs[i],
                onChanged: (slab) {
                  final updated = List<WastageSlab>.from(settings.wastageSlabs)..[i] = slab;
                  onChanged(settings.copyWith(wastageSlabs: updated));
                },
                onRemove: () {
                  final updated = List<WastageSlab>.from(settings.wastageSlabs)..removeAt(i);
                  onChanged(settings.copyWith(wastageSlabs: updated));
                },
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  final updated = List<WastageSlab>.from(settings.wastageSlabs)
                    ..add(const WastageSlab(minQty: 1, maxQty: null, percent: 0));
                  onChanged(settings.copyWith(wastageSlabs: updated));
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add slab'),
                style: TextButton.styleFrom(foregroundColor: AppPalette.gold),
              ),
            ),
            const SizedBox(height: 6),
            _moneyField(
              label: 'Making cost (conversion) per kg of board',
              hint: 'Typical in India: Rs 4 to 8 per kg',
              value: settings.conversion.perKgRate,
              onChanged: (v) => onChanged(settings.copyWith(
                  conversion: settings.conversion.copyWith(mode: ConversionMode.perKg, perKgRate: v))),
            ),
            _percentField(
              label: 'Overhead (rent, power, admin)',
              hint: 'Typical: 3% to 8%',
              value: settings.overhead.mode == CostMode.percent ? settings.overhead.percent : d.overhead.percent,
              onChanged: (v) => onChanged(settings.copyWith(
                  overhead: settings.overhead.copyWith(mode: CostMode.percent, percent: v))),
            ),
            _percentField(
              label: 'Profit margin (markup)',
              hint: 'Typical: 8% to 15%',
              value: settings.pricing.markupPercent,
              onChanged: (v) => onChanged(settings.copyWith(
                  pricing: settings.pricing.copyWith(mode: PricingMode.markup, markupPercent: v))),
            ),
          ],
        ),
        _Group(
          title: 'Tax and shipping',
          subtitle: 'GST and delivery charges. Indicative - confirm with your accountant / transporter.',
          onReset: () => onChanged(settings.copyWith(
            gstPercent: d.gstPercent,
            applyGstToShipping: d.applyGstToShipping,
            shipping: d.shipping,
          )),
          children: [
            _percentField(
              label: 'GST %',
              hint: '5% applies to corrugated boxes from 22 Sep 2025 (was 12%). Confirm with your accountant.',
              value: settings.gstPercent,
              onChanged: (v) => onChanged(settings.copyWith(gstPercent: v)),
            ),
            _switchRow('Add GST on shipping too', settings.applyGstToShipping,
                (v) => onChanged(settings.copyWith(applyGstToShipping: v))),
            const SizedBox(height: 6),
            const _Hint('Shipping per kg by city (set your own rate)'),
            for (var i = 0; i < settings.shipping.cities.length; i++)
              _CityRow(
                city: settings.shipping.cities[i],
                onChanged: (city) {
                  final updated = List<CityRate>.from(settings.shipping.cities)..[i] = city;
                  onChanged(settings.copyWith(shipping: settings.shipping.copyWith(cities: updated)));
                },
                onRemove: () {
                  final updated = List<CityRate>.from(settings.shipping.cities)..removeAt(i);
                  onChanged(settings.copyWith(shipping: settings.shipping.copyWith(cities: updated)));
                },
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  final updated = List<CityRate>.from(settings.shipping.cities)
                    ..add(const CityRate(name: 'New city', ratePerKg: 0));
                  onChanged(settings.copyWith(shipping: settings.shipping.copyWith(cities: updated)));
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add city'),
                style: TextButton.styleFrom(foregroundColor: AppPalette.gold),
              ),
            ),
          ],
        ),
        _Group(
          title: 'Printing',
          subtitle: 'Printing charges. Indicative - replace with your printer\'s quote.',
          onReset: () => onChanged(settings.copyWith(printing: d.printing, applyMarkupToPrinting: d.applyMarkupToPrinting)),
          children: [
            _switchRow('Apply profit margin to printing too', settings.applyMarkupToPrinting,
                (v) => onChanged(settings.copyWith(applyMarkupToPrinting: v))),
            const SizedBox(height: 6),
            for (final method in [PrintMethod.flexo, PrintMethod.offsetLitho, PrintMethod.digital]) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 2),
                child: Text(method.label, style: const TextStyle(color: AppPalette.gold, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              _Hint(method == PrintMethod.flexo
                  ? 'Typical: Rs 3-6 per piece, plate Rs 300-600 per colour'
                  : 'Set your own rate (default is 0).'),
              _moneyField(
                label: 'Price per piece (first colour)',
                hint: 'Per box, per face',
                value: settings.printing.method(method).basePerPiece,
                suffix: 'Rs/pc',
                onChanged: (v) => _updatePrintMethod(method, settings.printing.method(method).copyWith(basePerPiece: v)),
              ),
              _moneyField(
                label: 'Extra per additional colour',
                hint: 'Added for each colour after the first',
                value: settings.printing.method(method).extraPerColour,
                suffix: 'Rs/pc',
                onChanged: (v) => _updatePrintMethod(method, settings.printing.method(method).copyWith(extraPerColour: v)),
              ),
              _moneyField(
                label: 'Plate / setup cost per colour (one-time per order)',
                hint: 'Spread across the order quantity',
                value: settings.printing.method(method).plateCostPerColour,
                suffix: 'Rs',
                onChanged: (v) => _updatePrintMethod(method, settings.printing.method(method).copyWith(plateCostPerColour: v)),
              ),
              NumberField(
                label: 'Minimum order for this price',
                value: settings.printing.method(method).minimumQuantity.toDouble(),
                isInt: true,
                min: 0,
                onChanged: (v) => _updatePrintMethod(method, settings.printing.method(method).copyWith(minimumQuantity: v.round())),
              ),
              const _Hint('Below this quantity a small-order extra is added.'),
              _percentField(
                label: 'Small-order extra',
                hint: 'Typical: 30% to 50%',
                value: settings.printing.method(method).smallOrderPremiumPercent,
                onChanged: (v) => _updatePrintMethod(method, settings.printing.method(method).copyWith(smallOrderPremiumPercent: v)),
              ),
              const Divider(height: 20, color: AppPalette.line),
            ],
            const Text('Coverage multipliers', style: TextStyle(color: AppPalette.gold, fontWeight: FontWeight.w700, fontSize: 13)),
            const _Hint('Light print uses less ink, heavy uses more.'),
            for (final coverage in PrintCoverage.values)
              NumberField(
                label: '${coverage.label} coverage',
                value: settings.printing.coverageMultiplier(coverage),
                min: 0,
                onChanged: (v) {
                  final updated = Map<PrintCoverage, double>.from(settings.printing.coverageMultipliers)..[coverage] = v;
                  onChanged(settings.copyWith(printing: settings.printing.copyWith(coverageMultipliers: updated)));
                },
              ),
            _switchRow('Charge per printed face', settings.printing.chargePerFace,
                (v) => onChanged(settings.copyWith(printing: settings.printing.copyWith(chargePerFace: v)))),
          ],
        ),
        _Group(
          title: 'Advanced',
          subtitle: 'Board weights, flute factors and size allowances. Only change if you know these.',
          onReset: () => onChanged(settings.copyWith(
            qualityProfiles: d.qualityProfiles,
            fluteTakeUp: d.fluteTakeUp,
            rsc: d.rsc,
            units: d.units,
            mono: d.mono,
          )),
          children: [
            const Text('Board weight (GSM) by quality', style: TextStyle(color: AppPalette.gold, fontWeight: FontWeight.w700, fontSize: 13)),
            const _Hint('Heavier paper = stronger box. Typical: 100 / 120 / 150 GSM.'),
            for (final quality in Quality.values) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(quality.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
              NumberField(
                label: 'Liner GSM',
                value: settings.qualityProfiles[quality]!.linerGsm,
                suffix: 'gsm',
                min: 0.01,
                onChanged: (v) => _updateProfile(quality, settings.qualityProfiles[quality]!.copyWith(linerGsm: v)),
              ),
              NumberField(
                label: 'Fluting GSM',
                value: settings.qualityProfiles[quality]!.flutingGsm,
                suffix: 'gsm',
                min: 0.01,
                onChanged: (v) => _updateProfile(quality, settings.qualityProfiles[quality]!.copyWith(flutingGsm: v)),
              ),
              NumberField(
                label: 'Glue GSM',
                value: settings.qualityProfiles[quality]!.adhesiveGsm,
                suffix: 'gsm',
                onChanged: (v) => _updateProfile(quality, settings.qualityProfiles[quality]!.copyWith(adhesiveGsm: v)),
              ),
            ],
            const Divider(height: 24, color: AppPalette.line),
            const Text('Flute take-up factors', style: TextStyle(color: AppPalette.gold, fontWeight: FontWeight.w700, fontSize: 13)),
            const _Hint('How much extra fluting paper the waves use. Usually leave as is.'),
            for (final flute in FluteType.values)
              NumberField(
                label: 'Flute ${flute.label}',
                value: settings.fluteTakeUp[flute]!,
                min: 0.01,
                onChanged: (v) {
                  final updated = Map<FluteType, double>.from(settings.fluteTakeUp)..[flute] = v;
                  onChanged(settings.copyWith(fluteTakeUp: updated));
                },
              ),
            const Divider(height: 24, color: AppPalette.line),
            const Text('Glue flap and crease allowances (mm)', style: TextStyle(color: AppPalette.gold, fontWeight: FontWeight.w700, fontSize: 13)),
            const _Hint('Extra board for pasting and folding. Usually leave as is.'),
            NumberField(label: 'Glue flap - 3 ply', value: settings.rsc.glueFlap3PlyMm, suffix: 'mm', onChanged: (v) => _updateRsc(settings.rsc.copyWith(glueFlap3PlyMm: v))),
            NumberField(label: 'Glue flap - 5 ply', value: settings.rsc.glueFlap5PlyMm, suffix: 'mm', onChanged: (v) => _updateRsc(settings.rsc.copyWith(glueFlap5PlyMm: v))),
            NumberField(label: 'Glue flap - 7 ply', value: settings.rsc.glueFlap7PlyMm, suffix: 'mm', onChanged: (v) => _updateRsc(settings.rsc.copyWith(glueFlap7PlyMm: v))),
            NumberField(label: 'Crease allowance (per crease)', value: settings.rsc.creaseAllowancePerCreaseMm, suffix: 'mm', onChanged: (v) => _updateRsc(settings.rsc.copyWith(creaseAllowancePerCreaseMm: v))),
            NumberField(label: 'Width allowance', value: settings.rsc.widthAllowanceMm, suffix: 'mm', onChanged: (v) => _updateRsc(settings.rsc.copyWith(widthAllowanceMm: v))),
            const Divider(height: 24, color: AppPalette.line),
            const Text('Volumetric shipping', style: TextStyle(color: AppPalette.gold, fontWeight: FontWeight.w700, fontSize: 13)),
            _switchRow('Use volumetric (size-based) weight', settings.shipping.volumetricEnabled,
                (v) => onChanged(settings.copyWith(shipping: settings.shipping.copyWith(volumetricEnabled: v)))),
            NumberField(label: 'Volumetric divisor', value: settings.shipping.volumetricDivisorCm3PerKg, suffix: 'cm3/kg', min: 0.01,
                onChanged: (v) => onChanged(settings.copyWith(shipping: settings.shipping.copyWith(volumetricDivisorCm3PerKg: v)))),
            const _Hint('Common: 5000 for courier, 2700 for air.'),
          ],
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: onReset,
          icon: const Icon(Icons.restore),
          label: const Text('Reset everything to defaults'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppPalette.danger,
            side: const BorderSide(color: AppPalette.danger),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Resets all rates and costs to the built-in defaults. You will be asked to confirm.',
          style: TextStyle(color: AppPalette.muted, fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _topSwitch(String label, String hint, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        border: Border.all(color: AppPalette.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(hint, style: const TextStyle(color: AppPalette.muted, fontSize: 11)),
            ]),
          ),
          Switch(value: value, onChanged: onChanged, activeTrackColor: AppPalette.gold),
        ],
      ),
    );
  }

  Widget _moneyField({required String label, required String hint, required double value, required ValueChanged<double> onChanged, String suffix = 'Rs/kg'}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Hint(label),
      NumberField(label: label, value: value, suffix: suffix, min: 0, onChanged: onChanged),
      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(hint, style: const TextStyle(color: AppPalette.muted, fontSize: 11))),
    ]);
  }

  Widget _percentField({required String label, required String hint, required double value, required ValueChanged<double> onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Hint(label),
      NumberField(label: label, value: value, suffix: '%', min: 0, onChanged: onChanged),
      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(hint, style: const TextStyle(color: AppPalette.muted, fontSize: 11))),
    ]);
  }

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Switch(value: value, onChanged: onChanged, activeTrackColor: AppPalette.gold),
        ],
      ),
    );
  }

  void _setKraft(Quality quality, double v) {
    final map = Map<Quality, double>.from(settings.paper.kraftByQuality)..[quality] = v;
    // keep kraftLiner as economy for backward compat
    final econ = map[Quality.economy] ?? v;
    onChanged(settings.copyWith(paper: settings.paper.copyWith(kraftByQuality: map, kraftLiner: econ)));
  }

  void _updateProfile(Quality quality, QualityProfile profile) {
    final updated = Map<Quality, QualityProfile>.from(settings.qualityProfiles)..[quality] = profile;
    onChanged(settings.copyWith(qualityProfiles: updated));
  }

  void _updateRsc(RscAllowances rsc) => onChanged(settings.copyWith(rsc: rsc));

  void _updatePrintMethod(PrintMethod method, PrintMethodSettings value) {
    final updated = Map<PrintMethod, PrintMethodSettings>.from(settings.printing.methods)..[method] = value;
    onChanged(settings.copyWith(printing: settings.printing.copyWith(methods: updated)));
  }
}

class _Group extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;
  final VoidCallback onReset;
  final bool initiallyExpanded;

  const _Group({required this.title, required this.subtitle, required this.children, required this.onReset, this.initiallyExpanded = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        border: Border.all(color: AppPalette.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          iconColor: AppPalette.gold,
          collapsedIconColor: AppPalette.muted,
          title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppPalette.foreground)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(subtitle, style: const TextStyle(color: AppPalette.muted, fontSize: 12)),
          ),
          children: [
            ...children,
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt, size: 16),
                label: const Text('Reset this section'),
                style: TextButton.styleFrom(foregroundColor: AppPalette.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;
  const _Hint(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Text(text, style: const TextStyle(color: AppPalette.muted, fontSize: 12)),
    );
  }
}

class _SlabRow extends StatelessWidget {
  final WastageSlab slab;
  final ValueChanged<WastageSlab> onChanged;
  final VoidCallback onRemove;
  const _SlabRow({required this.slab, required this.onChanged, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppPalette.surface2, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Row(children: [
          Expanded(child: NumberField(label: 'From qty', value: slab.minQty.toDouble(), isInt: true, min: 1, onChanged: (v) => onChanged(slab.copyWith(minQty: v.round())))),
          const SizedBox(width: 8),
          Expanded(child: _OptionalIntField(label: 'To qty (blank = above)', value: slab.maxQty, onChanged: (v) => onChanged(slab.copyWith(maxQty: v, clearMaxQty: v == null)))),
        ]),
        NumberField(label: 'Wastage %', value: slab.percent, suffix: '%', max: 99.99, onChanged: (v) => onChanged(slab.copyWith(percent: v))),
        Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: onRemove, icon: const Icon(Icons.delete_outline, size: 16), label: const Text('Remove'), style: TextButton.styleFrom(foregroundColor: AppPalette.danger))),
      ]),
    );
  }
}

class _OptionalIntField extends StatefulWidget {
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  const _OptionalIntField({required this.label, required this.value, required this.onChanged});
  @override
  State<_OptionalIntField> createState() => _OptionalIntFieldState();
}

class _OptionalIntFieldState extends State<_OptionalIntField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  String? _error;
  @override
  void initState() { super.initState(); _controller = TextEditingController(text: widget.value?.toString() ?? ''); _focus = FocusNode(); }
  @override
  void dispose() { _controller.dispose(); _focus.dispose(); super.dispose(); }
  @override
  void didUpdateWidget(covariant _OptionalIntField oldWidget) { super.didUpdateWidget(oldWidget); if (!_focus.hasFocus && oldWidget.value != widget.value) { _controller.text = widget.value?.toString() ?? ''; } }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        keyboardType: TextInputType.number,
        onChanged: (text) {
          final trimmed = text.trim();
          if (trimmed.isEmpty) { setState(() => _error = null); widget.onChanged(null); return; }
          final parsed = int.tryParse(trimmed);
          setState(() => _error = parsed == null || parsed < 1 ? 'Enter a whole number (1 or more).' : null);
          if (_error == null) widget.onChanged(parsed);
        },
        decoration: InputDecoration(labelText: widget.label, errorText: _error),
      ),
    );
  }
}

class _CityRow extends StatefulWidget {
  final CityRate city;
  final ValueChanged<CityRate> onChanged;
  final VoidCallback onRemove;
  const _CityRow({required this.city, required this.onChanged, required this.onRemove});
  @override
  State<_CityRow> createState() => _CityRowState();
}

class _CityRowState extends State<_CityRow> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  @override
  void initState() { super.initState(); _controller = TextEditingController(text: widget.city.name); _focus = FocusNode(); }
  @override
  void dispose() { _controller.dispose(); _focus.dispose(); super.dispose(); }
  @override
  void didUpdateWidget(covariant _CityRow oldWidget) { super.didUpdateWidget(oldWidget); if (!_focus.hasFocus && oldWidget.city.name != widget.city.name) { _controller.text = widget.city.name; } }
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppPalette.surface2, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        TextField(controller: _controller, focusNode: _focus, onChanged: (v) => widget.onChanged(widget.city.copyWith(name: v)), decoration: const InputDecoration(labelText: 'City name')),
        const SizedBox(height: 8),
        NumberField(label: 'Shipping rate per kg', value: widget.city.ratePerKg, suffix: 'Rs/kg', onChanged: (v) => widget.onChanged(widget.city.copyWith(ratePerKg: v))),
        const Padding(padding: EdgeInsets.only(bottom: 4), child: Align(alignment: Alignment.centerLeft, child: Text('Set your own rate. Typical: Rs 3 to 8 per kg.', style: TextStyle(color: AppPalette.muted, fontSize: 11)))),
        Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: widget.onRemove, icon: const Icon(Icons.delete_outline, size: 16), label: const Text('Remove'), style: TextButton.styleFrom(foregroundColor: AppPalette.danger))),
      ]),
    );
  }
}

/// Non-fatal issues shown on the settings screen.
List<String> settingsIssues(AppSettings s) {
  final issues = <String>[];
  if (s.gstPercent < 0) issues.add('GST percent cannot be negative.');
  if (s.units.mmPerInch <= 0 || s.units.sqMmPerSqM <= 0 || s.units.gramsPerKg <= 0 || s.units.cubicMmPerCubicCm <= 0 || s.units.percentDivisor <= 0) {
    issues.add('Unit factors must be greater than 0.');
  }
  if (s.pricing.mode == PricingMode.grossMargin && s.pricing.grossMarginPercent >= s.units.percentDivisor) {
    issues.add('Gross margin must be below ${s.units.percentDivisor}%.');
  }
  if (s.wastageSlabs.isEmpty) {
    issues.add('Add at least one wastage slab.');
  } else {
    final sorted = [...s.wastageSlabs]..sort((a, b) => a.minQty.compareTo(b.minQty));
    for (var i = 0; i < sorted.length; i++) {
      final slab = sorted[i];
      if (slab.minQty < 1 || slab.percent < 0 || slab.percent >= 100) issues.add('Slab ${slab.rangeLabel}: quantity >= 1 and percent < 100.');
      if (slab.maxQty != null && slab.maxQty! < slab.minQty) issues.add('Slab ${slab.rangeLabel}: max is below min.');
      if (i + 1 < sorted.length) {
        final next = sorted[i + 1];
        if (slab.maxQty == null || next.minQty <= slab.maxQty!) issues.add('Wastage slabs overlap at ${next.minQty}.');
      } else if (slab.maxQty != null) {
        issues.add('Last wastage slab should have no maximum (above).');
      }
    }
  }
  if (s.shipping.cities.isEmpty) {
    issues.add('Add at least one shipping city.');
  } else {
    final names = s.shipping.cities.map((c) => c.name).toList();
    if (names.toSet().length != names.length) issues.add('City names must be unique.');
    for (final city in s.shipping.cities) {
      if (city.name.trim().isEmpty || city.ratePerKg < 0) issues.add('Every city needs a name and a non-negative rate.');
    }
  }
  for (final method in [PrintMethod.flexo, PrintMethod.offsetLitho, PrintMethod.digital]) {
    final pm = s.printing.methods[method];
    if (pm == null) { issues.add('${method.label} print settings are missing.'); continue; }
    if (pm.basePerPiece < 0 || pm.extraPerColour < 0 || pm.plateCostPerColour < 0 || pm.smallOrderPremiumPercent < 0 || pm.minimumQuantity < 0) {
      issues.add('${method.label} print settings cannot be negative.');
    }
  }
  for (final coverage in PrintCoverage.values) {
    final m = s.printing.coverageMultipliers[coverage];
    if (m == null || m < 0) issues.add('${coverage.label} coverage multiplier must be 0 or more.');
  }
  return issues;
}
