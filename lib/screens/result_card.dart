import 'package:flutter/material.dart';

import '../models/breakdown.dart';
import '../widgets/app_theme.dart';

class ResultCard extends StatelessWidget {
  final CalculationResult result;

  const ResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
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
          const SizedBox(height: 12),
          _Highlight(
            label: 'Price per box before GST',
            value: money(result.priceBeforeGst),
          ),
          _Highlight(
            label: 'GST per box',
            value: money(result.gstTotal),
          ),
          _Highlight(
            label: 'Price per box with GST',
            value: money(result.priceWithGst),
            emphasized: true,
          ),
          _Highlight(
            label: 'Shipping per box',
            value: money(result.shippingPerBox),
          ),
          _Highlight(
            label: 'Order total · ${result.quantity} boxes',
            value: money(result.orderTotal),
            emphasized: true,
          ),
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
