
import 'package:flutter/material.dart';

import '../models/breakdown.dart';
import '../models/enums.dart';
import '../widgets/app_theme.dart';
import '../widgets/ui_kit.dart';

class ResultCard extends StatelessWidget {
  final CalculationResult result;
  final bool showDetailedBreakdown;
  final VoidCallback? onBookSample;

  const ResultCard({super.key, required this.result, required this.showDetailedBreakdown, this.onBookSample});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final spec = result.spec;
    final summary =
        '${_fmt(spec.length)} x ${_fmt(spec.width)} x ${_fmt(spec.height)} ${spec.unit.label}  |  ${spec.grade.shortLabel}  |  ${spec.color.label}  |  ${spec.quality.label}  |  ${spec.quantity} pcs';

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BentoCard(
            key: const Key('result-card'),
            color: c.surface,
            borderColor: c.accent.withValues(alpha: 0.35),
            padding: const EdgeInsets.all(AppSpace.x16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Calculation result', style: Theme.of(context).textTheme.titleMedium),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(AppRadius.chip), border: Border.all(color: c.line)),
                      child: Text('LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.accent, letterSpacing: 0.4)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.x8),
                Text(summary, style: TextStyle(color: c.muted, fontSize: 12, height: 1.5)),
                if (spec.printMethod != PrintMethod.none)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Print: ${spec.printMethod.label}, ${spec.printColours} colour(s), ${spec.printCoverage.label}, ${spec.printFaces} face(s)',
                      style: TextStyle(color: c.muted, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: AppSpace.x16),
                Text('FINAL PRICE PER BOX', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(
                  money(result.priceWithGst),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: c.accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                Text('including GST', style: TextStyle(color: c.muted, fontSize: 12)),
                const SizedBox(height: AppSpace.x16),
                Row(
                  children: [
                    Expanded(child: _MetricTile(label: 'Before GST', value: money(result.priceBeforeGst))),
                    const SizedBox(width: AppSpace.gap),
                    Expanded(child: _MetricTile(label: 'GST', value: money(result.gstTotal))),
                  ],
                ),
                const SizedBox(height: AppSpace.gap),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpace.x16),
                  decoration: BoxDecoration(
                    color: c.surface2,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    border: Border.all(color: c.line),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('ORDER TOTAL', style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 4),
                    Text(
                      money(result.orderTotal),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.text, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                    const SizedBox(height: 2),
                    Text('${spec.quantity} boxes + shipping', style: TextStyle(color: c.muted, fontSize: 12)),
                  ]),
                ),
                const SizedBox(height: AppSpace.x16),
                Wrap(
                  spacing: AppSpace.x8,
                  runSpacing: AppSpace.x8,
                  children: [
                    StatusChip('Weight ${_fmt(result.chargeableWeightKg)} kg'),
                    StatusChip('Area ${_fmt4(result.areaM2)} m?'),
                    StatusChip('${spec.grade.shortLabel} ${spec.color.label}'),
                    if (spec.printMethod == PrintMethod.none)
                      const StatusChip('No print')
                    else
                      StatusChip('${spec.printMethod.label} ${spec.printColours}c'),
                  ],
                ),
                if (onBookSample != null) ...[
                  const SizedBox(height: AppSpace.x16),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      key: const Key('result-book-sample'),
                      onPressed: onBookSample,
                      icon: const Icon(Icons.science_outlined),
                      label: const Text('Book sample'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (showDetailedBreakdown) ...[
            const SizedBox(height: AppSpace.gap),
            _BreakdownCard(result: result),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  const _MetricTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.x16),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: c.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text, fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final CalculationResult result;
  const _BreakdownCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BentoCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpace.x16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(AppSpace.x16, 0, AppSpace.x16, AppSpace.x16),
          iconColor: c.muted,
          collapsedIconColor: c.muted,
          title: Text('Detailed breakdown', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.text)),
          subtitle: Text('Full cost trail (for checking).', style: TextStyle(fontSize: 12, color: c.muted)),
          children: [
            for (final section in result.sections) ...[
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.x12, bottom: AppSpace.x8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(section.title.toUpperCase(), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c.accent)),
                ),
              ),
              for (final line in section.lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(line.label, style: TextStyle(color: c.text, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(line.detail, style: TextStyle(color: c.muted, fontSize: 11)),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      Text(line.value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.text, fontFeatures: const [FontFeature.tabularFigures()])),
                    ],
                  ),
                ),
              Divider(color: c.line, height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

String _fmt(double value) {
  final t = value.toStringAsFixed(2);
  return t.replaceAll(RegExp(r'\.?0+$'), '');
}

String _fmt4(double value) {
  final t = value.toStringAsFixed(4);
  return t.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
}
