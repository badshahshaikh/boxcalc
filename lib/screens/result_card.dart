import 'package:flutter/material.dart';

import '../models/breakdown.dart';
import '../models/enums.dart';
import '../widgets/app_theme.dart';

class ResultCard extends StatelessWidget {
  final CalculationResult result;
  final bool showDetailedBreakdown;

  const ResultCard({
    super.key,
    required this.result,
    required this.showDetailedBreakdown,
  });

  @override
  Widget build(BuildContext context) {
    final spec = result.spec;
    final summary =
        '${_fmt(spec.length)} x ${_fmt(spec.width)} x ${_fmt(spec.height)} ${spec.unit.label}, '
        '${spec.grade.shortLabel}, ${spec.color.label}, ${spec.quality.label}, ${spec.quantity} pcs';

    return Container(
      key: const Key('result-card'),
      margin: const EdgeInsets.only(top: 22),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        border: Border.all(color: AppPalette.gold),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Calculation result',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            summary,
            style: const TextStyle(color: AppPalette.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          if (spec.printMethod != PrintMethod.none)
            _Highlight(
              label:
                  'Printing (${spec.printMethod.label}, ${spec.printColours} colour${spec.printColours == 1 ? '' : 's'}, ${spec.printFaces} face${spec.printFaces == 1 ? '' : 's'})',
              value: money(result.printCostPerBox),
            ),
          _Highlight(
            label: 'Price per box (before GST)',
            value: money(result.priceBeforeGst),
          ),
          _Highlight(
            label: 'GST (${_fmt(result.gstPercent)}%) per box',
            value: money(result.gstTotal),
          ),
          _Highlight(
            label: 'Final price per box',
            value: money(result.priceWithGst),
            emphasized: true,
          ),
          _Highlight(
            label: 'Order total (${result.quantity} boxes)',
            value: money(result.orderTotal),
            emphasized: true,
          ),
          if (showDetailedBreakdown) ...[
            for (final section in result.sections) ...[
              const SizedBox(height: 18),
              Text(
                section.title,
                style: const TextStyle(
                  color: AppPalette.gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .4,
                ),
              ),
              const SizedBox(height: 6),
              ...section.lines.map(_line),
            ],
          ],
        ],
      ),
    );
  }

  Widget _line(BreakdownLine line) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.label, style: const TextStyle(fontSize: 13)),
                Text(
                  line.detail,
                  style: const TextStyle(
                    color: AppPalette.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            line.value,
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
              fontSize: 13,
              color: AppPalette.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const _Highlight({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: emphasized ? AppPalette.gold : AppPalette.muted,
                fontWeight: emphasized ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: emphasized ? 18 : 14,
              fontWeight: FontWeight.w700,
              color: AppPalette.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

String _fmt(double value) {
  final text = value.toStringAsFixed(2);
  return text.replaceAll(RegExp(r'\.?0+$'), '');
}
