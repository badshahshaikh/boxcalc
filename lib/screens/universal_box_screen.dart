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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        AppHeader(
          title: 'Universal Box',
          subtitle: 'Fill in your requirement',
          onBack: onBack,
        ),
        SectionTitle(
          number: 1,
          title: 'Size of box',
          hint: 'Internal size of the box.',
          trailing: Segmented<DimensionUnit>(
            value: spec.unit,
            options: const [
              (DimensionUnit.inch, 'inch'),
              (DimensionUnit.mm, 'mm'),
            ],
            onChanged: _changeUnit,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: NumberField(
                key: ValueKey('L-${spec.unit}'),
                label: 'Length (${spec.unit.label})',
                value: spec.length,
                min: 0.0001,
                onChanged: (v) => _update(spec.copyWith(length: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: NumberField(
                key: ValueKey('W-${spec.unit}'),
                label: 'Width (${spec.unit.label})',
                value: spec.width,
                min: 0.0001,
                onChanged: (v) => _update(spec.copyWith(width: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: NumberField(
                key: ValueKey('H-${spec.unit}'),
                label: 'Height (${spec.unit.label})',
                value: spec.height,
                min: 0.0001,
                onChanged: (v) => _update(spec.copyWith(height: v)),
              ),
            ),
          ],
        ),
        const SectionTitle(
          number: 2,
          title: 'Board grade',
          hint: 'Pick by the board cross-section.',
        ),
        for (final grade in BoardGrade.values)
          WideOptionCard(
            selected: spec.grade == grade,
            title: grade.label,
            subtitle: grade == BoardGrade.mono
                ? 'Single layer, uses Mono GSM and rate'
                : '${grade.plyCount} layers of board',
            illustration: BoxIllustration(
              switch (grade) {
                BoardGrade.mono => IllustrationKind.mono,
                BoardGrade.ply3 => IllustrationKind.ply3,
                BoardGrade.ply5 => IllustrationKind.ply5,
                BoardGrade.ply7 => IllustrationKind.ply7,
              },
              width: 100,
              height: 44,
            ),
            onTap: () => _update(spec.copyWith(grade: grade)),
          ),
        const SectionTitle(
          number: 3,
          title: 'Colour of box',
          hint: 'Colour of the outer paper.',
        ),
        Row(
          children: [
            for (final color in BoxColor.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OptionCard(
                    selected: spec.color == color,
                    title: color.label,
                    illustration: BoxIllustration(
                      switch (color) {
                        BoxColor.brown => IllustrationKind.boxBrown,
                        BoxColor.white => IllustrationKind.boxWhite,
                        BoxColor.red => IllustrationKind.boxRed,
                      },
                      width: 88,
                      height: 58,
                    ),
                    onTap: () => _update(spec.copyWith(color: color)),
                  ),
                ),
              ),
          ],
        ),
        const SectionTitle(number: 4, title: 'Shape of box'),
        Row(
          children: [
            for (final shape in CartonShape.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OptionCard(
                    selected: spec.shape == shape,
                    enabled: shape == CartonShape.rsc,
                    title: shape.label,
                    subtitle: shape == CartonShape.rsc ? 'Available' : 'Coming next',
                    illustration: BoxIllustration(
                      switch (shape) {
                        CartonShape.rsc => IllustrationKind.shapeRsc,
                        CartonShape.tray => IllustrationKind.shapeTray,
                        CartonShape.flat => IllustrationKind.shapeFlat,
                      },
                      width: 88,
                      height: 48,
                    ),
                    onTap: () => _update(spec.copyWith(shape: shape)),
                  ),
                ),
              ),
          ],
        ),
        const SectionTitle(number: 5, title: 'Quality'),
        Row(
          children: [
            for (final quality in Quality.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OptionCard(
                    selected: spec.quality == quality,
                    title: quality.label,
                    illustration: const SizedBox(height: 34),
                    onTap: () => _update(spec.copyWith(quality: quality)),
                  ),
                ),
              ),
          ],
        ),
        _printSection(),
        const SectionTitle(number: 7, title: 'Shipping'),
        if (settings.shipping.cities.isEmpty)
          const InputDecorator(
            decoration: InputDecoration(labelText: 'Deliver to'),
            child: Text(
              'Add a city in Settings first',
              style: TextStyle(color: AppPalette.muted),
            ),
          )
        else
          DropdownButtonFormField<String>(
            initialValue: settings.shipping.cities
                    .any((c) => c.name == spec.city)
                ? spec.city
                : settings.shipping.cities.first.name,
            decoration: const InputDecoration(labelText: 'Deliver to'),
            dropdownColor: AppPalette.surface,
            style: const TextStyle(color: AppPalette.foreground),
            items: [
              for (final city in settings.shipping.cities)
                DropdownMenuItem(value: city.name, child: Text(city.name)),
            ],
            onChanged: (value) {
              if (value != null) _update(spec.copyWith(city: value));
            },
          ),
        const SectionTitle(number: 8, title: 'Quantity'),
        NumberField(
          label: 'Number of boxes',
          value: spec.quantity.toDouble(),
          isInt: true,
          min: 1,
          onChanged: (v) => _update(spec.copyWith(quantity: v.round())),
        ),
        const SizedBox(height: 22),
        ElevatedButton(
          key: const Key('calculate-button'),
          onPressed: onCalculate,
          child: const Text('Calculate'),
        ),
        if (error != null) ErrorBanner(message: error!),
        if (result != null)
          ResultCard(
            result: result!,
            showDetailedBreakdown: settings.showDetailedBreakdown,
          ),
        const Padding(
          padding: EdgeInsets.only(top: 18),
          child: Text(
            'Shape options other than RSC are coming next. All rates come from '
            'Settings - edit or reset them there.',
            style: TextStyle(color: AppPalette.muted, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _printSection() {
    final methodSetting = settings.printing.method(spec.printMethod);
    final belowMin = spec.printMethod != PrintMethod.none &&
        methodSetting.minimumQuantity > 0 &&
        spec.quantity < methodSetting.minimumQuantity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          number: 6,
          title: 'Printing on the box',
          hint: 'Optional. Rates are indicative - replace with your printer\'s quote in Settings.',
        ),
        Row(
          children: [
            for (final method in PrintMethod.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OptionCard(
                    selected: spec.printMethod == method,
                    title: method == PrintMethod.none ? 'None' : method.label,
                    subtitle: method == PrintMethod.none
                        ? 'No print'
                        : (settings.printing.method(method).enabled
                            ? null
                            : 'Disabled'),
                    illustration: SizedBox(
                      height: 44,
                      child: Icon(
                        switch (method) {
                          PrintMethod.none => Icons.block_outlined,
                          PrintMethod.flexo => Icons.layers_outlined,
                          PrintMethod.offsetLitho => Icons.photo_library_outlined,
                          PrintMethod.digital => Icons.print_outlined,
                        },
                        color: spec.printMethod == method
                            ? AppPalette.gold
                            : AppPalette.muted,
                        size: 28,
                      ),
                    ),
                    onTap: () {
                      final nextColours = method.usesColours ? spec.printColours : 1;
                      _update(spec.copyWith(
                        printMethod: method,
                        printColours: nextColours.clamp(1, 4),
                      ));
                    },
                  ),
                ),
              ),
          ],
        ),
        if (spec.printMethod != PrintMethod.none) ...[
          const SizedBox(height: 10),
          const Text(
            'Number of colours',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (spec.printMethod.usesColours)
            Row(
              children: [
                for (final c in const [1, 2, 3, 4])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OptionCard(
                        selected: spec.printColours == c,
                        title: '$c',
                        subtitle: c == 1 ? 'colour' : 'colours',
                        illustration: SizedBox(
                          height: 28,
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(
                                c,
                                (i) => Container(
                                  width: 10,
                                  height: 10,
                                  margin: const EdgeInsets.symmetric(horizontal: 2),
                                  decoration: BoxDecoration(
                                    color: [
                                      AppPalette.gold,
                                      const Color(0xFF4EA1D3),
                                      const Color(0xFF6CC070),
                                      AppPalette.red,
                                    ][i],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        onTap: () => _update(spec.copyWith(printColours: c)),
                      ),
                    ),
                  ),
              ],
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.surface2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppPalette.line),
              ),
              child: const Text(
                'Full colour (process print).',
                style: TextStyle(color: AppPalette.muted, fontSize: 12),
              ),
            ),
          const SizedBox(height: 10),
          const Text(
            'Print coverage',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final coverage in PrintCoverage.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: OptionCard(
                      selected: spec.printCoverage == coverage,
                      title: coverage.label,
                      illustration: SizedBox(
                        height: 34,
                        child: Center(
                          child: Container(
                            width: 54,
                            height: 24,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppPalette.line),
                              color: AppPalette.surface2,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: switch (coverage) {
                                  PrintCoverage.light => 16.0,
                                  PrintCoverage.medium => 30.0,
                                  PrintCoverage.heavy => 54.0,
                                },
                                decoration: BoxDecoration(
                                  color: AppPalette.gold.withValues(alpha: .7),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      onTap: () => _update(spec.copyWith(printCoverage: coverage)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Faces printed',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final faces in const [1, 2, 3, 4])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: OptionCard(
                      selected: spec.printFaces == faces,
                      title: '$faces',
                      subtitle: faces == 1 ? 'face' : 'faces',
                      illustration: SizedBox(
                        height: 28,
                        child: Icon(
                          Icons.crop_square,
                          size: 18 + (faces * 2.0),
                          color: spec.printFaces == faces
                              ? AppPalette.gold
                              : AppPalette.muted,
                        ),
                      ),
                      onTap: () => _update(spec.copyWith(printFaces: faces)),
                    ),
                  ),
                ),
            ],
          ),
          if (belowMin)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.gold.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppPalette.gold.withValues(alpha: .4)),
                ),
                child: Text(
                  'Quantity is below the ${spec.printMethod.label} minimum (${methodSetting.minimumQuantity} pcs). '
                  'A small-order premium (${_fmt(methodSetting.smallOrderPremiumPercent)}%) is applied. '
                  'Rates are indicative - replace with your printer\'s quote in Settings.',
                  style: const TextStyle(color: AppPalette.foreground, fontSize: 12),
                ),
              ),
            ),
          if (!methodSetting.enabled)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'This print method is disabled in Settings.',
                style: TextStyle(color: AppPalette.danger, fontSize: 12),
              ),
            ),
        ],
      ],
    );
  }
}

String _fmt(double value) {
  final text = value.toStringAsFixed(2);
  return text.replaceAll(RegExp(r'\.?0+$'), '');
}
