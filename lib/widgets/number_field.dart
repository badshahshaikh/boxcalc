
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';

class NumberField extends StatefulWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final String? suffix;
  final double min;
  final double? max;
  final bool isInt;

  const NumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.suffix,
    this.min = 0,
    this.max,
    this.isInt = false,
  });

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.value));
    _focus = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant NumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && oldWidget.value != widget.value) {
      _controller.text = _format(widget.value);
      _error = null;
    }
  }

  String _format(double value) {
    if (widget.isInt) return value.round().toString();
    final text = value.toStringAsFixed(4);
    return text
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  void _onChanged(String text) {
    final parsed = widget.isInt
        ? int.tryParse(text.trim())?.toDouble()
        : double.tryParse(text.trim());
    String? error;
    if (parsed == null || !parsed.isFinite) {
      error = 'Enter a valid number.';
    } else if (parsed < widget.min) {
      error = 'Must be at least ${_format(widget.min)}.';
    } else if (widget.max != null && parsed > widget.max!) {
      error = 'Must be at most ${_format(widget.max!)}.';
    }
    setState(() => _error = error);
    if (error == null) widget.onChanged(parsed!);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x12),
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        keyboardType: widget.isInt
            ? TextInputType.number
            : const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(widget.isInt ? r'[0-9]' : r'[0-9.\-]'),
          ),
        ],
        onChanged: _onChanged,
        style: TextStyle(fontSize: 14, color: c.text, fontFeatures: const [FontFeature.tabularFigures()]),
        decoration: InputDecoration(
          labelText: widget.label,
          suffixText: widget.suffix,
          errorText: _error,
        ),
      ),
    );
  }
}
