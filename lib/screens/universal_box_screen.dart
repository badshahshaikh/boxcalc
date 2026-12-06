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
        const SectionTitle(number: 6, title: 'Shipping'),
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
        const SectionTitle(number: 7, title: 'Quantity'),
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
        if (result != null) ResultCard(result: result!),
        const Padding(
          padding: EdgeInsets.only(top: 18),
          child: Text(
            'Shape options other than RSC are coming next. All rates come from '
            'Settings → edit or reset them there.',
            style: TextStyle(color: AppPalette.muted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
