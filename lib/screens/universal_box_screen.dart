
import 'package:flutter/material.dart';

import 'package:decimal/decimal.dart';

import '../domain/models/catalog_config.dart';
import '../domain/models/money.dart';
import '../domain/pricing/pricing_engine.dart';
import '../models/box_spec.dart';
import '../models/breakdown.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/number_field.dart';
import '../widgets/option_card.dart';
import '../widgets/ui_kit.dart';
import 'result_card.dart';

class UniversalBoxScreen extends StatelessWidget {
  final BoxSpec spec;
  final ValueChanged<BoxSpec> onSpecChanged;
  final AppSettings settings;
  final CatalogConfig? catalogConfig;
  final CalculationResult? result;
  final String? error;
  final VoidCallback onCalculate;
  final VoidCallback onBack;
  final VoidCallback? onBookSample;

  const UniversalBoxScreen({
    super.key,
    required this.spec,
    required this.onSpecChanged,
    required this.settings,
    this.catalogConfig,
    required this.result,
    required this.error,
    required this.onCalculate,
    required this.onBack,
    this.onBookSample,
  });

  void _update(BoxSpec next) => onSpecChanged(next);

  void _changeUnit(DimensionUnit unit) {
    if (unit == spec.unit) return;
    final factor = unit == DimensionUnit.mm
        ? settings.units.mmPerInch
        : 1 / settings.units.mmPerInch;
    _update(spec.copyWith(
      unit: unit,
      length: spec.length * factor,
      width: spec.width * factor,
      height: spec.height * factor,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= AppSpace.twoColumnBreak;
      return ListView(
        padding: const EdgeInsets.all(AppSpace.screen),
        children: [
          AppPage(
            child: AppHeader(
              title: 'Universal Box',
              subtitle: 'Custom size and spec',
              onBack: onBack,
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpace.maxContentWidth + 200),
              child: wide ? _wide(context) : _narrow(context),
            ),
          ),
        ],
      );
    });
  }

  Widget _narrow(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: _blocks(context, wide: false));
  }

  Widget _wide(BuildContext context) {
    final left = <Widget>[
      _dimsCard(context),
      const SizedBox(height: AppSpace.gap),
      _boardCard(context),
      const SizedBox(height: AppSpace.gap),
      _shapeCard(context),
    ];
    final right = <Widget>[
      _colorCard(context),
      const SizedBox(height: AppSpace.gap),
      _qualityCard(context),
      const SizedBox(height: AppSpace.gap),
      _printCard(context),
      const SizedBox(height: AppSpace.gap),
      _orderCard(context),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(children: left)),
            const SizedBox(width: AppSpace.gap),
            Expanded(child: Column(children: right)),
          ],
        ),
        const SizedBox(height: AppSpace.x16),
        _actionArea(context),
      ],
    );
  }

  List<Widget> _blocks(BuildContext context, {required bool wide}) {
    return [
      _dimsCard(context),
      const SizedBox(height: AppSpace.gap),
      _boardCard(context),
      const SizedBox(height: AppSpace.gap),
      _colorCard(context),
      const SizedBox(height: AppSpace.gap),
      _shapeCard(context),
      const SizedBox(height: AppSpace.gap),
      _qualityCard(context),
      const SizedBox(height: AppSpace.gap),
      _printCard(context),
      const SizedBox(height: AppSpace.gap),
      _orderCard(context),
      const SizedBox(height: AppSpace.x16),
      _actionArea(context),
    ];
  }

  Widget _dimsCard(BuildContext context) {
    final c = context.colors;
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(
          number: 1,
          title: 'Dimensions',
          hint: 'Internal box size.',
          trailing: Segmented<DimensionUnit>(
            value: spec.unit,
            options: const [(DimensionUnit.inch, 'inch'), (DimensionUnit.mm, 'mm')],
            onChanged: _changeUnit,
          ),
        ),
        NumberField(label: 'Length', value: spec.length, suffix: spec.unit.label, min: 0.01, onChanged: (v) => _update(spec.copyWith(length: v))),
        NumberField(label: 'Width', value: spec.width, suffix: spec.unit.label, min: 0.01, onChanged: (v) => _update(spec.copyWith(width: v))),
        NumberField(label: 'Height', value: spec.height, suffix: spec.unit.label, min: 0.01, onChanged: (v) => _update(spec.copyWith(height: v))),
        Text('Enter the internal size of the box.', style: TextStyle(color: c.muted, fontSize: 12)),
      ]),
    );
  }

  Widget _boardCard(BuildContext context) {
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(number: 2, title: 'Board grade'),
        _grid(context, [
          for (final grade in BoardGrade.values)
            OptionCard(
              illustration: BoxIllustration(switch (grade) {
                BoardGrade.mono => IllustrationKind.mono,
                BoardGrade.ply3 => IllustrationKind.ply3,
                BoardGrade.ply5 => IllustrationKind.ply5,
                BoardGrade.ply7 => IllustrationKind.ply7,
              }, width: 84, height: 52),
              title: grade == BoardGrade.mono ? 'Mono' : grade.label,
              subtitle: switch (grade) {
                BoardGrade.mono => 'Single sheet',
                BoardGrade.ply3 => 'Light duty',
                BoardGrade.ply5 => 'Strong',
                BoardGrade.ply7 => 'Heavy duty',
              },
              selected: spec.grade == grade,
              onTap: () => _update(spec.copyWith(grade: grade)),
            ),
        ], columns: 2),
      ]),
    );
  }

  Widget _colorCard(BuildContext context) {
    final colors = [BoxColor.brown, BoxColor.white];
    final selected = spec.color == BoxColor.red ? BoxColor.brown : spec.color;
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(number: 3, title: 'Paper'),
        _grid(context, [
          for (final color in colors)
            OptionCard(
              illustration: BoxIllustration(switch (color) {
                BoxColor.brown => IllustrationKind.boxBrown,
                BoxColor.white => IllustrationKind.boxWhite,
                BoxColor.red => IllustrationKind.boxBrown,
              }, width: 84, height: 64),
              title: color.label,
              selected: selected == color,
              onTap: () => _update(spec.copyWith(color: color)),
            ),
        ], columns: 2),
      ]),
    );
  }

  Widget _shapeCard(BuildContext context) {
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(number: 4, title: 'Box style'),
        _grid(context, [
          for (final shape in CartonShape.values)
            OptionCard(
              illustration: BoxIllustration(switch (shape) {
                CartonShape.rsc => IllustrationKind.shapeRsc,
                CartonShape.tray => IllustrationKind.shapeTray,
                CartonShape.flat => IllustrationKind.shapeFlat,
              }, width: 84, height: 64),
              title: shape.label,
              subtitle: shape == CartonShape.rsc ? 'Ready' : 'Coming next',
              selected: spec.shape == shape,
              enabled: shape == CartonShape.rsc,
              onTap: () => _update(spec.copyWith(shape: shape)),
            ),
        ], columns: 3),
      ]),
    );
  }

  Widget _qualityCard(BuildContext context) {
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(number: 5, title: 'Paper quality'),
        _grid(context, [
          for (final quality in Quality.values)
            OptionCard(
              illustration: SizedBox(
                height: 52,
                child: Center(
                  child: Text(
                    quality.shortLabel,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: spec.quality == quality ? context.colors.accent : context.colors.muted),
                  ),
                ),
              ),
              title: quality.label,
              subtitle: switch (quality) {
                Quality.economy => 'Lighter',
                Quality.standard => 'Balanced',
                Quality.premium => 'Heavier',
              },
              selected: spec.quality == quality,
              onTap: () => _update(spec.copyWith(quality: quality)),
            ),
        ], columns: 3),
      ]),
    );
  }

  Widget _grid(BuildContext context, List<Widget> children, {required int columns}) {
    return LayoutBuilder(builder: (context, constraints) {
      final totalGap = AppSpace.gap * (columns - 1);
      final tileWidth = (constraints.maxWidth - totalGap) / columns;
      return Wrap(
        spacing: AppSpace.gap,
        runSpacing: AppSpace.gap,
        children: [for (final child in children) SizedBox(width: tileWidth, child: child)],
      );
    });
  }

  Widget _printCard(BuildContext context) {
    final c = context.colors;
    final rate = catalogConfig?.printRatePerSide.value ?? '2.00';
    final sides = spec.printMethod == PrintMethod.none ? 0 : spec.printFaces.clamp(0, 4);
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(
          number: 6,
          title: 'Printing',
          hint: '?$rate per printed side (admin-managed). Select how many sides are printed.',
        ),
        _grid(context, [
          for (final n in const [0, 1, 2, 3, 4])
            OptionCard(
              selected: sides == n,
              title: '$n',
              subtitle: n == 1 ? 'side' : 'sides',
              illustration: SizedBox(
                height: 34,
                child: Icon(n == 0 ? Icons.block_outlined : Icons.print_outlined, color: sides == n ? c.accent : c.muted, size: 26),
              ),
              onTap: () => _update(spec.copyWith(
                printMethod: n == 0 ? PrintMethod.none : PrintMethod.flexo,
                printFaces: n == 0 ? 1 : n,
                printColours: 1,
              )),
            ),
        ], columns: 5),
        const SizedBox(height: AppSpace.x8),
        Text(
          nLabel(sides, rate),
          style: TextStyle(color: c.muted, fontSize: 12),
        ),
      ]),
    );
  }

  String nLabel(int sides, String rate) {
    if (sides == 0) return 'No printing selected.';
    final perBox = (double.tryParse(rate) ?? 2.0) * sides;
    return 'Printing cost: ?${perBox.toStringAsFixed(2)} per box ($sides side${sides == 1 ? '' : 's'} ? ?$rate).';
  }

  Widget _orderCard(BuildContext context) {
    final c = context.colors;
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(number: 7, title: 'Delivery & quantity'),
        DropdownButtonFormField<String>(
          key: ValueKey('city-${spec.city}'),
          initialValue: settings.shipping.cities.any((x) => x.name == spec.city) ? spec.city : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'City'),
          items: [
            for (final city in settings.shipping.cities)
              DropdownMenuItem(value: city.name, child: Text(city.name, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (value) {
            if (value != null) _update(spec.copyWith(city: value));
          },
        ),
        const SizedBox(height: AppSpace.x12),
        NumberField(
          label: 'Number of boxes',
          value: spec.quantity.toDouble(),
          isInt: true,
          min: 1,
          onChanged: (v) => _update(spec.copyWith(quantity: v.round())),
        ),
        Text('Shipping is charged by city rate in Settings.', style: TextStyle(color: c.muted, fontSize: 12)),
      ]),
    );
  }

  Widget _actionArea(BuildContext context) {
    final c = context.colors;
    final quote = _domainQuote();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (quote != null)
          BentoCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Instant price (estimate)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('?${Money.format(quote.total)} total', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: c.accent, fontFeatures: const [FontFeature.tabularFigures()])),
              const SizedBox(height: 4),
              Text('Includes printing ?${Money.format(quote.printCostTotal)} ? GST ?${Money.format(quote.gstAmount)} ? ${quote.quantity} pcs', style: TextStyle(color: c.muted, fontSize: 12)),
              Text('Printed sides: ${quote.printedSides} @ ?${Money.format(quote.printRatePerSide)}/side', style: TextStyle(color: c.muted, fontSize: 12)),
            ]),
          ),
        if (quote != null) const SizedBox(height: AppSpace.gap),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const Key('calculate-button'),
            onPressed: onCalculate,
            child: const Text('Calculate price'),
          ),
        ),
        if (onBookSample != null) ...[
          const SizedBox(height: AppSpace.x12),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              key: const Key('calculator-book-sample'),
              onPressed: onBookSample,
              icon: const Icon(Icons.science_outlined),
              label: const Text('Book sample'),
            ),
          ),
        ],
        if (error != null) ErrorBanner(message: error!),
        if (result != null)
          ResultCard(
            result: result!,
            showDetailedBreakdown: settings.showDetailedBreakdown,
            onBookSample: onBookSample,
          ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.x16),
          child: Text(
            'Shape options other than RSC are coming next. Rates are managed by admin.',
            style: TextStyle(color: c.muted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  dynamic _domainQuote() {
    final config = catalogConfig;
    if (config == null) return null;
    final sides = spec.printMethod == PrintMethod.none ? 0 : spec.printFaces.clamp(0, 4);
    // Use engine result as base box subtotal when available; otherwise quick estimate from board area proxy.
    final basePerBox = result == null
        ? Decimal.parse('0')
        : Money.dec((result!.priceBeforeGst / result!.quantity).toStringAsFixed(4));
    // If no result yet, show a lightweight estimate using settings paper+conversion proxy via result-less fallback:
    // fall back to 0 base and still show print/shipping math; better than duplicating full engine.
    final base = result == null ? Decimal.parse('0') : basePerBox;
    return PricingEngine.quote(PricingInput(
      boxBaseCostPerBox: base,
      quantity: spec.quantity,
      printedSides: sides,
      printRatePerSide: config.printRatePerSide.toDecimal(),
      gstPercent: config.gstPercent.toDecimal(),
      applyGstToShipping: config.applyGstToShipping,
      shippingOrPorterTotal: config.defaultShippingOrPorter.toDecimal(),
      weightPerBoxKg: result == null ? Decimal.zero : Money.dec(result!.weightPerBoxKg.toStringAsFixed(4)),
    ));
  }
}
