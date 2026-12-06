import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/settings.dart';
import '../widgets/app_theme.dart';
import '../widgets/number_field.dart';
import '../widgets/ui_kit.dart';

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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
      children: [
        const AppHeader(
          title: 'Settings',
          subtitle: 'Change any value · saved in this browser automatically',
        ),
        if (storageError != null) ErrorBanner(message: storageError!),
        if (issues.isNotEmpty)
          ErrorBanner(message: issues.take(3).join('\n')),
        OutlinedButton.icon(
          onPressed: onReset,
          icon: const Icon(Icons.restore),
          label: const Text('Reset to defaults'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppPalette.gold,
            side: const BorderSide(color: AppPalette.gold),
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        SettingsGroup(
          title: 'GST',
          subtitle: 'Applied to box price; optionally also to shipping.',
          children: [
            NumberField(
              label: 'GST percent',
              value: settings.gstPercent,
              suffix: '%',
              onChanged: (v) => onChanged(settings.copyWith(gstPercent: v)),
            ),
            _switchRow(
              'Apply GST to shipping',
              settings.applyGstToShipping,
              (v) =>
                  onChanged(settings.copyWith(applyGstToShipping: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Paper rates',
          subtitle: 'Price per kg for each material.',
          children: [
            _rate('Kraft liner', settings.paper.kraftLiner,
                (v) => onChanged(settings.copyWith(
                    paper: settings.paper.copyWith(kraftLiner: v)))),
            _rate('White liner', settings.paper.whiteLiner,
                (v) => onChanged(settings.copyWith(
                    paper: settings.paper.copyWith(whiteLiner: v)))),
            _rate('Red liner', settings.paper.redLiner,
                (v) => onChanged(settings.copyWith(
                    paper: settings.paper.copyWith(redLiner: v)))),
            _rate('Fluting', settings.paper.fluting,
                (v) => onChanged(settings.copyWith(
                    paper: settings.paper.copyWith(fluting: v)))),
            _rate('Adhesive', settings.paper.adhesive,
                (v) => onChanged(settings.copyWith(
                    paper: settings.paper.copyWith(adhesive: v)))),
          ],
        ),
        SettingsGroup(
          title: 'Mono carton',
          subtitle: 'A single layer with its own GSM and rate.',
          children: [
            NumberField(
              label: 'Mono GSM',
              value: settings.mono.gsm,
              suffix: 'gsm',
              min: 0.01,
              onChanged: (v) => onChanged(
                  settings.copyWith(mono: settings.mono.copyWith(gsm: v))),
            ),
            _rate('Mono rate', settings.mono.ratePerKg, (v) => onChanged(
                settings.copyWith(mono: settings.mono.copyWith(ratePerKg: v)))),
          ],
        ),
        SettingsGroup(
          title: 'Quality profiles',
          subtitle: 'Outer liner uses the chosen colour rate; inner liners use kraft.',
          children: [
            for (final quality in Quality.values) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(
                  quality.label,
                  style: const TextStyle(
                    color: AppPalette.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              NumberField(
                label: 'Liner GSM',
                value: settings.qualityProfiles[quality]!.linerGsm,
                suffix: 'gsm',
                min: 0.01,
                onChanged: (v) => _updateProfile(quality,
                    settings.qualityProfiles[quality]!.copyWith(linerGsm: v)),
              ),
              NumberField(
                label: 'Fluting GSM',
                value: settings.qualityProfiles[quality]!.flutingGsm,
                suffix: 'gsm',
                min: 0.01,
                onChanged: (v) => _updateProfile(quality,
                    settings.qualityProfiles[quality]!.copyWith(flutingGsm: v)),
              ),
              NumberField(
                label: 'Adhesive GSM',
                value: settings.qualityProfiles[quality]!.adhesiveGsm,
                suffix: 'gsm',
                onChanged: (v) => _updateProfile(quality, settings
                    .qualityProfiles[quality]!
                    .copyWith(adhesiveGsm: v)),
              ),
              DropdownButtonFormField<FluteType>(
                initialValue: settings.qualityProfiles[quality]!.fluteType,
                decoration: const InputDecoration(labelText: 'Flute type'),
                dropdownColor: AppPalette.surface,
                items: [
                  for (final flute in FluteType.values)
                    DropdownMenuItem(value: flute, child: Text(flute.label)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _updateProfile(quality,
                        settings.qualityProfiles[quality]!.copyWith(fluteType: value));
                  }
                },
              ),
            ],
          ],
        ),
        SettingsGroup(
          title: 'Flute take-up factors',
          subtitle: 'Effective fluting GSM = fluting GSM × take-up.',
          children: [
            for (final flute in FluteType.values)
              NumberField(
                label: 'Flute ${flute.label}',
                value: settings.fluteTakeUp[flute]!,
                min: 0.01,
                onChanged: (v) {
                  final updated = Map<FluteType, double>.from(settings.fluteTakeUp)
                    ..[flute] = v;
                  onChanged(settings.copyWith(fluteTakeUp: updated));
                },
              ),
          ],
        ),
        SettingsGroup(
          title: 'RSC allowances',
          subtitle: 'All values in millimetres.',
          children: [
            NumberField(
              label: 'Glue flap · Mono',
              value: settings.rsc.glueFlapMonoMm,
              suffix: 'mm',
              onChanged: (v) => _updateRsc(settings.rsc.copyWith(glueFlapMonoMm: v)),
            ),
            NumberField(
              label: 'Glue flap · 3 ply',
              value: settings.rsc.glueFlap3PlyMm,
              suffix: 'mm',
              onChanged: (v) => _updateRsc(settings.rsc.copyWith(glueFlap3PlyMm: v)),
            ),
            NumberField(
              label: 'Glue flap · 5 ply',
              value: settings.rsc.glueFlap5PlyMm,
              suffix: 'mm',
              onChanged: (v) => _updateRsc(settings.rsc.copyWith(glueFlap5PlyMm: v)),
            ),
            NumberField(
              label: 'Glue flap · 7 ply',
              value: settings.rsc.glueFlap7PlyMm,
              suffix: 'mm',
              onChanged: (v) => _updateRsc(settings.rsc.copyWith(glueFlap7PlyMm: v)),
            ),
            NumberField(
              label: 'Crease allowance per crease',
              value: settings.rsc.creaseAllowancePerCreaseMm,
              suffix: 'mm',
              onChanged: (v) => _updateRsc(
                  settings.rsc.copyWith(creaseAllowancePerCreaseMm: v)),
            ),
            NumberField(
              label: 'Creases in blank length',
              value: settings.rsc.lengthCreaseCount.toDouble(),
              isInt: true,
              min: 0,
              onChanged: (v) => _updateRsc(
                  settings.rsc.copyWith(lengthCreaseCount: v.round())),
            ),
            NumberField(
              label: 'Width allowance',
              value: settings.rsc.widthAllowanceMm,
              suffix: 'mm',
              onChanged: (v) =>
                  _updateRsc(settings.rsc.copyWith(widthAllowanceMm: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Wastage slabs',
          subtitle: 'Percent added to material cost by order quantity.',
          children: [
            for (var i = 0; i < settings.wastageSlabs.length; i++) ...[
              _SlabRow(
                slab: settings.wastageSlabs[i],
                onChanged: (slab) {
                  final updated = List<WastageSlab>.from(settings.wastageSlabs);
                  updated[i] = slab;
                  onChanged(settings.copyWith(wastageSlabs: updated));
                },
                onRemove: () {
                  final updated = List<WastageSlab>.from(settings.wastageSlabs)
                    ..removeAt(i);
                  onChanged(settings.copyWith(wastageSlabs: updated));
                },
              ),
            ],
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () {
                final updated = List<WastageSlab>.from(settings.wastageSlabs)
                  ..add(WastageSlab(
                    minQty: 1,
                    maxQty: null,
                    percent: 0,
                  ));
                onChanged(settings.copyWith(wastageSlabs: updated));
              },
              icon: const Icon(Icons.add),
              label: const Text('Add slab'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppPalette.gold,
                side: const BorderSide(color: AppPalette.line),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Conversion cost',
          subtitle: 'Choose one basis; all three rates stay editable.',
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Segmented<ConversionMode>(
                value: settings.conversion.mode,
                options: const [
                  (ConversionMode.perKg, 'Per kg'),
                  (ConversionMode.perSheet, 'Per sheet'),
                  (ConversionMode.perBox, 'Per box'),
                ],
                onChanged: (v) => onChanged(settings.copyWith(
                    conversion: settings.conversion.copyWith(mode: v))),
              ),
            ),
            _rate('Rate per kg', settings.conversion.perKgRate,
                (v) => onChanged(settings.copyWith(
                    conversion: settings.conversion.copyWith(perKgRate: v)))),
            _rate('Rate per sheet', settings.conversion.perSheetRate,
                (v) => onChanged(settings.copyWith(
                    conversion: settings.conversion.copyWith(perSheetRate: v)))),
            _rate('Rate per box', settings.conversion.perBoxRate,
                (v) => onChanged(settings.copyWith(
                    conversion: settings.conversion.copyWith(perBoxRate: v)))),
          ],
        ),
        SettingsGroup(
          title: 'Packing cost',
          children: [
            _percentOrAmountEditor(
              settings.packing,
              (value) => onChanged(settings.copyWith(packing: value)),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Overhead cost',
          children: [
            _percentOrAmountEditor(
              settings.overhead,
              (value) => onChanged(settings.copyWith(overhead: value)),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Setup cost per order',
          subtitle: 'Divided by the order quantity.',
          children: [
            _rate('Setup amount', settings.setupCostPerOrder,
                (v) => onChanged(settings.copyWith(setupCostPerOrder: v))),
          ],
        ),
        SettingsGroup(
          title: 'Pricing',
          subtitle: 'Markup multiplies cost; gross margin divides by (1 − margin).',
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Segmented<PricingMode>(
                value: settings.pricing.mode,
                options: const [
                  (PricingMode.markup, 'Markup %'),
                  (PricingMode.grossMargin, 'Margin %'),
                ],
                onChanged: (v) => onChanged(settings.copyWith(
                    pricing: settings.pricing.copyWith(mode: v))),
              ),
            ),
            NumberField(
              label: 'Markup percent',
              value: settings.pricing.markupPercent,
              suffix: '%',
              onChanged: (v) => onChanged(settings.copyWith(
                  pricing: settings.pricing.copyWith(markupPercent: v))),
            ),
            NumberField(
              label: 'Gross margin percent',
              value: settings.pricing.grossMarginPercent,
              suffix: '%',
              max: settings.units.percentDivisor - 0.01,
              onChanged: (v) => onChanged(settings.copyWith(
                  pricing: settings.pricing.copyWith(grossMarginPercent: v))),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Shipping',
          subtitle: 'Rate per kg per city; volumetric weight is optional.',
          children: [
            _switchRow(
              'Use volumetric weight',
              settings.shipping.volumetricEnabled,
              (v) => onChanged(settings.copyWith(
                  shipping: settings.shipping.copyWith(volumetricEnabled: v))),
            ),
            NumberField(
              label: 'Volumetric divisor',
              value: settings.shipping.volumetricDivisorCm3PerKg,
              suffix: 'cm³/kg',
              min: 0.01,
              onChanged: (v) => onChanged(settings.copyWith(
                  shipping: settings.shipping.copyWith(
                      volumetricDivisorCm3PerKg: v))),
            ),
            for (var i = 0; i < settings.shipping.cities.length; i++) ...[
              _CityRow(
                city: settings.shipping.cities[i],
                onChanged: (city) {
                  final updated = List<CityRate>.from(settings.shipping.cities);
                  updated[i] = city;
                  onChanged(settings.copyWith(
                      shipping: settings.shipping.copyWith(cities: updated)));
                },
                onRemove: () {
                  final updated = List<CityRate>.from(settings.shipping.cities)
                    ..removeAt(i);
                  onChanged(settings.copyWith(
                      shipping: settings.shipping.copyWith(cities: updated)));
                },
              ),
            ],
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () {
                final updated = List<CityRate>.from(settings.shipping.cities)
                  ..add(const CityRate(name: 'New city', ratePerKg: 0));
                onChanged(settings.copyWith(
                    shipping: settings.shipping.copyWith(cities: updated)));
              },
              icon: const Icon(Icons.add),
              label: const Text('Add city'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppPalette.gold,
                side: const BorderSide(color: AppPalette.line),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Units & conversions',
          subtitle: 'Advanced: unit factors used by the engine.',
          children: [
            NumberField(
              label: 'mm per inch',
              value: settings.units.mmPerInch,
              min: 0.0001,
              onChanged: (v) => _updateUnits(settings.units.copyWith(mmPerInch: v)),
            ),
            NumberField(
              label: 'Square mm per square metre',
              value: settings.units.sqMmPerSqM,
              min: 0.0001,
              onChanged: (v) => _updateUnits(settings.units.copyWith(sqMmPerSqM: v)),
            ),
            NumberField(
              label: 'Grams per kg',
              value: settings.units.gramsPerKg,
              min: 0.0001,
              onChanged: (v) => _updateUnits(settings.units.copyWith(gramsPerKg: v)),
            ),
            NumberField(
              label: 'Cubic mm per cubic cm',
              value: settings.units.cubicMmPerCubicCm,
              min: 0.0001,
              onChanged: (v) =>
                  _updateUnits(settings.units.copyWith(cubicMmPerCubicCm: v)),
            ),
            NumberField(
              label: 'Percent divisor',
              value: settings.units.percentDivisor,
              min: 0.0001,
              onChanged: (v) =>
                  _updateUnits(settings.units.copyWith(percentDivisor: v)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _rate(String label, double value, ValueChanged<double> onChanged) =>
      NumberField(
        label: label,
        value: value,
        suffix: '₹/kg',
        onChanged: onChanged,
      );

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppPalette.gold,
          ),
        ],
      ),
    );
  }

  Widget _percentOrAmountEditor(
    PercentOrAmount value,
    ValueChanged<PercentOrAmount> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Segmented<CostMode>(
            value: value.mode,
            options: const [
              (CostMode.amount, 'Amount / box'),
              (CostMode.percent, 'Percent'),
            ],
            onChanged: (mode) => onChanged(value.copyWith(mode: mode)),
          ),
        ),
        NumberField(
          label: 'Amount per box',
          value: value.amountPerBox,
          suffix: '₹',
          onChanged: (v) => onChanged(value.copyWith(amountPerBox: v)),
        ),
        NumberField(
          label: 'Percent of material after wastage',
          value: value.percent,
          suffix: '%',
          onChanged: (v) => onChanged(value.copyWith(percent: v)),
        ),
      ],
    );
  }

  void _updateProfile(Quality quality, QualityProfile profile) {
    final updated = Map<Quality, QualityProfile>.from(settings.qualityProfiles)
      ..[quality] = profile;
    onChanged(settings.copyWith(qualityProfiles: updated));
  }

  void _updateRsc(RscAllowances rsc) => onChanged(settings.copyWith(rsc: rsc));

  void _updateUnits(UnitsSettings units) =>
      onChanged(settings.copyWith(units: units));
}

class _SlabRow extends StatelessWidget {
  final WastageSlab slab;
  final ValueChanged<WastageSlab> onChanged;
  final VoidCallback onRemove;

  const _SlabRow({
    required this.slab,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: NumberField(
                  label: 'Min qty',
                  value: slab.minQty.toDouble(),
                  isInt: true,
                  min: 1,
                  onChanged: (v) =>
                      onChanged(slab.copyWith(minQty: v.round())),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OptionalIntField(
                  label: 'Max qty (blank = ∞)',
                  value: slab.maxQty,
                  onChanged: (v) => onChanged(slab.copyWith(
                      maxQty: v, clearMaxQty: v == null)),
                ),
              ),
            ],
          ),
          NumberField(
            label: 'Wastage percent',
            value: slab.percent,
            suffix: '%',
            max: 99.99,
            onChanged: (v) => onChanged(slab.copyWith(percent: v)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline, size: 16),
              label: const Text('Remove'),
              style: TextButton.styleFrom(foregroundColor: AppPalette.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionalIntField extends StatefulWidget {
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;

  const _OptionalIntField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  State<_OptionalIntField> createState() => _OptionalIntFieldState();
}

class _OptionalIntFieldState extends State<_OptionalIntField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value?.toString() ?? '');
    _focus = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _OptionalIntField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && oldWidget.value != widget.value) {
      _controller.text = widget.value?.toString() ?? '';
    }
  }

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
          if (trimmed.isEmpty) {
            setState(() => _error = null);
            widget.onChanged(null);
            return;
          }
          final parsed = int.tryParse(trimmed);
          setState(() => _error = parsed == null || parsed < 1
              ? 'Enter a whole number ≥ 1.'
              : null);
          if (_error == null) widget.onChanged(parsed);
        },
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: _error,
        ),
      ),
    );
  }
}

class _CityRow extends StatefulWidget {
  final CityRate city;
  final ValueChanged<CityRate> onChanged;
  final VoidCallback onRemove;

  const _CityRow({
    required this.city,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_CityRow> createState() => _CityRowState();
}

class _CityRowState extends State<_CityRow> {
  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.city.name);
    _focus = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _CityRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && oldWidget.city.name != widget.city.name) {
      _controller.text = widget.city.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            focusNode: _focus,
            onChanged: (v) => widget.onChanged(widget.city.copyWith(name: v)),
            decoration: const InputDecoration(labelText: 'City name'),
          ),
          const SizedBox(height: 8),
          NumberField(
            label: 'Rate per kg',
            value: widget.city.ratePerKg,
            suffix: '₹/kg',
            onChanged: (v) =>
                widget.onChanged(widget.city.copyWith(ratePerKg: v)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: widget.onRemove,
              icon: const Icon(Icons.delete_outline, size: 16),
              label: const Text('Remove'),
              style: TextButton.styleFrom(foregroundColor: AppPalette.danger),
            ),
          ),
        ],
      ),
    );
  }
}

/// Non-fatal issues shown on the settings screen so errors are visible before
/// the user presses Calculate.
List<String> settingsIssues(AppSettings s) {
  final issues = <String>[];
  if (s.gstPercent < 0) issues.add('GST percent cannot be negative.');
  if (s.units.mmPerInch <= 0 ||
      s.units.sqMmPerSqM <= 0 ||
      s.units.gramsPerKg <= 0 ||
      s.units.cubicMmPerCubicCm <= 0 ||
      s.units.percentDivisor <= 0) {
    issues.add('Unit factors must be greater than 0.');
  }
  if (s.pricing.mode == PricingMode.grossMargin &&
      s.pricing.grossMarginPercent >= s.units.percentDivisor) {
    issues.add('Gross margin must be below ${s.units.percentDivisor}%.');
  }
  if (s.wastageSlabs.isEmpty) {
    issues.add('Add at least one wastage slab.');
  } else {
    final sorted = [...s.wastageSlabs]..sort((a, b) => a.minQty.compareTo(b.minQty));
    for (var i = 0; i < sorted.length; i++) {
      final slab = sorted[i];
      if (slab.minQty < 1 || slab.percent < 0 || slab.percent >= 100) {
        issues.add('Slab ${slab.rangeLabel}: quantity ≥ 1 and percent < 100.');
      }
      if (slab.maxQty != null && slab.maxQty! < slab.minQty) {
        issues.add('Slab ${slab.rangeLabel}: max is below min.');
      }
      if (i + 1 < sorted.length) {
        final next = sorted[i + 1];
        if (slab.maxQty == null || next.minQty <= slab.maxQty!) {
          issues.add('Wastage slabs overlap at ${next.minQty}.');
        }
      } else if (slab.maxQty != null) {
        issues.add('Last wastage slab should have no maximum (∞).');
      }
    }
  }
  if (s.shipping.cities.isEmpty) {
    issues.add('Add at least one shipping city.');
  } else {
    final names = s.shipping.cities.map((c) => c.name).toList();
    if (names.toSet().length != names.length) {
      issues.add('City names must be unique.');
    }
    for (final city in s.shipping.cities) {
      if (city.name.trim().isEmpty || city.ratePerKg < 0) {
        issues.add('Every city needs a name and a non-negative rate.');
      }
    }
  }
  return issues;
}
