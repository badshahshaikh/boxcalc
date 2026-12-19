
import 'package:flutter/material.dart';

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
  final CalculationResult? result;
  final String? error;
  final VoidCallback onCalculate;
  final VoidCallback onBack;

  const UniversalBoxScreen({
    super.key,
    required this.spec,
    required this.onSpecChanged,
    required this.settings,
    required this.result,
    required this.error,
    required this.onCalculate,
    required this.onBack,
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
    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(number: 3, title: 'Outer colour'),
        _grid(context, [
          for (final color in BoxColor.values)
            OptionCard(
              illustration: BoxIllustration(switch (color) {
                BoxColor.brown => IllustrationKind.boxBrown,
                BoxColor.white => IllustrationKind.boxWhite,
                BoxColor.red => IllustrationKind.boxRed,
              }, width: 84, height: 64),
              title: color.label,
              selected: spec.color == color,
              onTap: () => _update(spec.copyWith(color: color)),
            ),
        ], columns: 3),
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
    final methodSetting = settings.printing.method(spec.printMethod);
    final belowMin = spec.printMethod != PrintMethod.none &&
        methodSetting.minimumQuantity > 0 &&
        spec.quantity < methodSetting.minimumQuantity;

    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(
          number: 6,
          title: 'Printing',
          hint: 'Optional. Rates are indicative - replace with your printer\'s quote in Settings.',
        ),
        _grid(context, [
          for (final method in PrintMethod.values)
            OptionCard(
              selected: spec.printMethod == method,
              title: method == PrintMethod.none ? 'None' : method.label,
              subtitle: method == PrintMethod.none
                  ? 'No print'
                  : (settings.printing.method(method).enabled ? null : 'Disabled'),
              illustration: SizedBox(
                height: 44,
                child: Icon(
                  switch (method) {
                    PrintMethod.none => Icons.block_outlined,
                    PrintMethod.flexo => Icons.layers_outlined,
                    PrintMethod.offsetLitho => Icons.photo_outlined,
                    PrintMethod.digital => Icons.print_outlined,
                  },
                  color: spec.printMethod == method ? c.accent : c.muted,
                  size: 28,
                ),
              ),
              onTap: () {
                final nextColours = method.usesColours ? spec.printColours : 1;
                _update(spec.copyWith(printMethod: method, printColours: nextColours.clamp(1, 4)));
              },
            ),
        ], columns: 2),
        if (spec.printMethod != PrintMethod.none) ...[
          const SizedBox(height: AppSpace.x16),
          Text('Number of colours', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.text)),
          const SizedBox(height: AppSpace.x8),
          if (spec.printMethod.usesColours)
            _grid(context, [
              for (final n in const [1, 2, 3, 4])
                OptionCard(
                  selected: spec.printColours == n,
                  title: '$n',
                  subtitle: n == 1 ? 'colour' : 'colours',
                  illustration: SizedBox(
                    height: 28,
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(n, (i) => Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: [c.accent, const Color(0xFF4EA1D3), const Color(0xFF6CC070), c.warning][i],
                            shape: BoxShape.circle,
                          ),
                        )),
                      ),
                    ),
                  ),
                  onTap: () => _update(spec.copyWith(printColours: n)),
                ),
            ], columns: 4)
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.x12),
              decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(AppRadius.control), border: Border.all(color: c.line)),
              child: Text('Full colour (process print).', style: TextStyle(color: c.muted, fontSize: 12)),
            ),
          const SizedBox(height: AppSpace.x16),
          Text('Print coverage', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.text)),
          const SizedBox(height: AppSpace.x8),
          _grid(context, [
            for (final coverage in PrintCoverage.values)
              OptionCard(
                selected: spec.printCoverage == coverage,
                title: coverage.label,
                illustration: SizedBox(
                  height: 34,
                  child: Center(
                    child: Container(
                      width: 54,
                      height: 24,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: c.line), color: c.surface2),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: switch (coverage) { PrintCoverage.light => 16.0, PrintCoverage.medium => 30.0, PrintCoverage.heavy => 54.0 },
                          decoration: BoxDecoration(color: c.accent.withValues(alpha: .45), borderRadius: BorderRadius.circular(3)),
                        ),
                      ),
                    ),
                  ),
                ),
                onTap: () => _update(spec.copyWith(printCoverage: coverage)),
              ),
          ], columns: 3),
          const SizedBox(height: AppSpace.x16),
          Text('Faces printed', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.text)),
          const SizedBox(height: AppSpace.x8),
          _grid(context, [
            for (final faces in const [1, 2, 3, 4])
              OptionCard(
                selected: spec.printFaces == faces,
                title: '$faces',
                subtitle: faces == 1 ? 'face' : 'faces',
                illustration: SizedBox(
                  height: 28,
                  child: Icon(Icons.crop_square, size: 18 + (faces * 2.0), color: spec.printFaces == faces ? c.accent : c.muted),
                ),
                onTap: () => _update(spec.copyWith(printFaces: faces)),
              ),
          ], columns: 4),
          if (belowMin)
            Container(
              margin: const EdgeInsets.only(top: AppSpace.x12),
              padding: const EdgeInsets.all(AppSpace.x12),
              decoration: BoxDecoration(color: c.warning.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(AppRadius.control), border: Border.all(color: c.warning.withValues(alpha: 0.3))),
              child: Text(
                'Quantity is below the ${spec.printMethod.label} minimum (${methodSetting.minimumQuantity} pcs). A small-order premium (${_fmt(methodSetting.smallOrderPremiumPercent)}%) is applied. Rates are indicative - replace with your printer\'s quote in Settings.',
                style: TextStyle(color: c.text, fontSize: 12),
              ),
            ),
          if (!methodSetting.enabled)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.x12),
              child: Text('This print method is disabled in Settings.', style: TextStyle(color: c.danger, fontSize: 12)),
            ),
        ],
      ]),
    );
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const Key('calculate-button'),
            onPressed: onCalculate,
            child: const Text('Calculate price'),
          ),
        ),
        if (error != null) ErrorBanner(message: error!),
        if (result != null)
          ResultCard(
            result: result!,
            showDetailedBreakdown: settings.showDetailedBreakdown,
          ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.x16),
          child: Text(
            'Shape options other than RSC are coming next. All rates come from Settings - edit or reset them there.',
            style: TextStyle(color: c.muted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

String _fmt(double value) {
  final text = value.toStringAsFixed(2);
  return text.replaceAll(RegExp(r'\.?0+$'), '');
}
