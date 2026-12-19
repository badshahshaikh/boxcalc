
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../data/local/sample_store.dart';
import '../../domain/models/catalog_config.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/money.dart';
import '../../domain/models/sample_request.dart';
import '../../domain/models/standard_size_preset.dart';
import '../../features/support/support_widgets.dart';
import '../../models/enums.dart' as app;
import '../../widgets/app_theme.dart';
import '../../widgets/ui_kit.dart';

class SampleBookingPrefill {
  final String? standardSizeId;
  final double? lengthIn;
  final double? widthIn;
  final double? heightIn;
  final int? ply;
  final PaperType? paperType;
  final app.Quality? quality;
  const SampleBookingPrefill({this.standardSizeId, this.lengthIn, this.widthIn, this.heightIn, this.ply, this.paperType, this.quality});
}

class SampleBookingScreen extends StatefulWidget {
  final CatalogConfig config;
  final SampleStore store;
  final SampleBookingPrefill? prefill;
  const SampleBookingScreen({super.key, required this.config, required this.store, this.prefill});

  @override
  State<SampleBookingScreen> createState() => _SampleBookingScreenState();
}

class _SampleBookingScreenState extends State<SampleBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  final _shippingAmount = TextEditingController(text: '0');
  final _length = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();

  late String _sizeMode; // preset id or 'custom'
  late int _ply;
  late app.Quality _quality;
  late PaperType _paperType;
  bool _includeShipping = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.prefill;
    final presets = _enabledPresets;
    StandardSizePreset? prefillPreset;
    for (final e in presets) {
      if (e.id == p?.standardSizeId) { prefillPreset = e; break; }
    }
    _sizeMode = prefillPreset?.id ?? ((p?.lengthIn != null && p?.widthIn != null && p?.heightIn != null) ? 'custom' : (presets.isNotEmpty ? presets.first.id : 'custom'));
    final plyOptions = _enabledPlyOptions;
    _ply = p?.ply ?? (prefillPreset?.defaultPly ?? (plyOptions.isNotEmpty ? plyOptions.first.plyCount : 3));
    _quality = p?.quality ?? app.Quality.standard;
    _paperType = p?.paperType ?? prefillPreset?.defaultPaper ?? PaperType.brown;
    _length.text = _fmtNum(p?.lengthIn ?? prefillPreset?.lengthIn ?? 12);
    _width.text = _fmtNum(p?.widthIn ?? prefillPreset?.widthIn ?? 12);
    _height.text = _fmtNum(p?.heightIn ?? prefillPreset?.heightIn ?? 12);
  }

  @override
  void dispose() {
    _name.dispose(); _phone.dispose(); _address.dispose(); _notes.dispose();
    _shippingAmount.dispose(); _length.dispose(); _width.dispose(); _height.dispose();
    super.dispose();
  }

  List<StandardSizePreset> get _enabledPresets => widget.config.standardSizes.where((p) => p.enabled).toList();
  List get _enabledPlyOptions => widget.config.plyOptions.where((p) => p.enabled).toList();

  String _fmtNum(double v) => v.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');

  StandardSizePreset? get _selectedPreset {
    if (_sizeMode == 'custom') return null;
    for (final p in _enabledPresets) {
      if (p.id == _sizeMode) return p;
    }
    return null;
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    setState(() => _saving = true);
    final preset = _selectedPreset;
    final length = preset?.lengthIn ?? double.tryParse(_length.text.trim());
    final width = preset?.widthIn ?? double.tryParse(_width.text.trim());
    final height = preset?.heightIn ?? double.tryParse(_height.text.trim());
    Decimal shipping = Decimal.zero;
    if (_includeShipping) {
      try { shipping = Money.dec(_shippingAmount.text.trim()); } catch (_) { shipping = Decimal.zero; }
    }
    final request = SampleRequest(
      id: const Uuid().v4(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      ply: _ply,
      quality: _quality.label,
      paperType: _paperType,
      standardSizeId: preset?.id,
      lengthIn: length,
      widthIn: width,
      heightIn: height,
      shippingOrPorterCharge: shipping < Decimal.zero ? Decimal.zero : shipping,
      status: SampleStatus.requested,
      createdAt: DateTime.now(),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    await widget.store.save(request);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => SampleConfirmationScreen(request: request, whatsappNumber: widget.config.whatsappNumber),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final presets = _enabledPresets;
    final plyOptions = _enabledPlyOptions;
    final selectedPreset = _selectedPreset;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            AppPage(child: AppHeader(title: 'Book sample', subtitle: 'Share your details and we?ll dispatch a sample box.', onBack: () => Navigator.of(context).maybePop())),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Form(
                  key: _formKey,
                  child: Column(children: [
                    BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Contact details', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      TextFormField(controller: _name, key: const Key('sample-name'), decoration: const InputDecoration(labelText: 'Name *'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null),
                      const SizedBox(height: 12),
                      TextFormField(controller: _phone, key: const Key('sample-phone'), decoration: const InputDecoration(labelText: 'Phone *'), keyboardType: TextInputType.phone, validator: (v) {
                        final t = (v ?? '').trim();
                        if (t.isEmpty) return 'Phone is required';
                        if (t.replaceAll(RegExp(r'[^0-9+]'), '').length < 8) return 'Enter a valid phone number';
                        return null;
                      }),
                      const SizedBox(height: 12),
                      TextFormField(controller: _address, key: const Key('sample-address'), decoration: const InputDecoration(labelText: 'Address *'), minLines: 2, maxLines: 3, validator: (v) => (v == null || v.trim().isEmpty) ? 'Address is required' : null),
                    ])),
                    const SizedBox(height: AppSpace.gap),
                    BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Sample specs', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _sizeMode,
                        decoration: const InputDecoration(labelText: 'Size'),
                        items: [
                          for (final p in presets) DropdownMenuItem(value: p.id, child: Text('${p.dimensionLabel}${p.fastDispatch ? " (Fast dispatch)" : ""}')),
                          const DropdownMenuItem(value: 'custom', child: Text('Custom size')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() {
                            _sizeMode = v;
                            final preset = _selectedPreset;
                            if (preset != null) {
                              _length.text = _fmtNum(preset.lengthIn);
                              _width.text = _fmtNum(preset.widthIn);
                              _height.text = _fmtNum(preset.heightIn);
                              _ply = preset.defaultPly;
                              _paperType = preset.defaultPaper;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      if (_sizeMode == 'custom') ...[
                        Row(children: [
                          Expanded(child: TextFormField(controller: _length, key: const Key('sample-length'), decoration: const InputDecoration(labelText: 'Length (in) *'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _dimValidator)),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _width, key: const Key('sample-width'), decoration: const InputDecoration(labelText: 'Width (in) *'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _dimValidator)),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _height, key: const Key('sample-height'), decoration: const InputDecoration(labelText: 'Height (in) *'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _dimValidator)),
                        ]),
                        const SizedBox(height: 12),
                      ] else if (selectedPreset != null)
                        Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('Selected: ${selectedPreset.dimensionLabel}', style: TextStyle(color: c.muted, fontSize: 12))),
                      DropdownButtonFormField<int>(
                        initialValue: plyOptions.any((p) => p.plyCount == _ply) ? _ply : (plyOptions.isNotEmpty ? plyOptions.first.plyCount : _ply),
                        decoration: const InputDecoration(labelText: 'Ply / quality option'),
                        items: [
                          for (final p in plyOptions) DropdownMenuItem<int>(value: p.plyCount, child: Text('${p.plyCount} ply')),
                          if (plyOptions.isEmpty) DropdownMenuItem<int>(value: _ply, child: Text('$_ply ply')),
                        ],
                        onChanged: (v) => setState(() => _ply = v ?? _ply),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<app.Quality>(
                        initialValue: _quality,
                        decoration: const InputDecoration(labelText: 'Quality'),
                        items: [for (final q in app.Quality.values) DropdownMenuItem(value: q, child: Text(q.label))],
                        onChanged: (v) => setState(() => _quality = v ?? _quality),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<PaperType>(
                        initialValue: _paperType,
                        decoration: const InputDecoration(labelText: 'Paper'),
                        items: const [DropdownMenuItem(value: PaperType.brown, child: Text('Brown')), DropdownMenuItem(value: PaperType.white, child: Text('White'))],
                        onChanged: (v) => setState(() => _paperType = v ?? _paperType),
                      ),
                    ])),
                    const SizedBox(height: AppSpace.gap),
                    BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Shipping / Porter', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Include shipping/Porter charge'), value: _includeShipping, onChanged: (v) => setState(() => _includeShipping = v)),
                      if (_includeShipping)
                        TextFormField(controller: _shippingAmount, key: const Key('sample-shipping'), decoration: const InputDecoration(labelText: 'Shipping/Porter charge (?)'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (v) {
                          if (!_includeShipping) return null;
                          final d = double.tryParse((v ?? '').trim());
                          if (d == null || d < 0) return 'Enter a valid amount';
                          return null;
                        }),
                      const SizedBox(height: 12),
                      TextFormField(controller: _notes, key: const Key('sample-notes'), decoration: const InputDecoration(labelText: 'Notes (optional)'), minLines: 2, maxLines: 3),
                    ])),
                    const SizedBox(height: AppSpace.x16),
                    SizedBox(height: 52, width: double.infinity, child: ElevatedButton(key: const Key('submit-sample-booking'), onPressed: _saving ? null : _submit, child: Text(_saving ? 'Submitting...' : 'Book sample'))),
                    const SizedBox(height: 12),
                    WhatsAppSupportButton(phoneNumber: widget.config.whatsappNumber, message: 'Hi, I want to book a sample box. Please assist.'),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _dimValidator(String? v) {
    if (_sizeMode != 'custom') return null;
    final d = double.tryParse((v ?? '').trim());
    if (d == null || d <= 0) return 'Enter valid size';
    return null;
  }
}

class SampleConfirmationScreen extends StatelessWidget {
  final SampleRequest request;
  final String whatsappNumber;
  const SampleConfirmationScreen({super.key, required this.request, required this.whatsappNumber});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final msg = 'Hi, I booked a sample.\nSample ID: ${request.id}\nName: ${request.name}\nPhone: ${request.phone}\nSize: ${request.sizeLabel}\nPly: ${request.ply}\nQuality: ${request.quality}\nPaper: ${request.paperType.label}\nShipping/Porter: ?${Money.format(request.shippingOrPorterCharge)}\nAddress: ${request.address}';
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            AppPage(child: AppHeader(title: 'Sample booked', subtitle: 'Your sample request has been saved.', onBack: () => Navigator.of(context).popUntil((r) => r.isFirst))),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Confirmation', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _row(context, 'Sample ID', request.id),
                  _row(context, 'Status', request.status.label),
                  _row(context, 'Name', request.name),
                  _row(context, 'Phone', request.phone),
                  _row(context, 'Address', request.address),
                  _row(context, 'Size', request.sizeLabel),
                  _row(context, 'Ply / Quality', '${request.ply} ply ? ${request.quality}'),
                  _row(context, 'Paper', request.paperType.label),
                  _row(context, 'Shipping/Porter', '?${Money.format(request.shippingOrPorterCharge)}'),
                  if (request.notes != null && request.notes!.isNotEmpty) _row(context, 'Notes', request.notes!),
                  const SizedBox(height: 16),
                  WhatsAppSupportButton(phoneNumber: whatsappNumber, message: msg),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, height: 48, child: OutlinedButton(onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst), child: const Text('Back to app'))),
                ])),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 130, child: Text(label, style: TextStyle(color: c.muted, fontSize: 12))),
        Expanded(child: Text(value, style: TextStyle(color: c.text, fontSize: 13, fontWeight: FontWeight.w500))),
      ]),
    );
  }
}
