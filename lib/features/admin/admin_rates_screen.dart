
import 'package:flutter/material.dart';

import '../../data/local/catalog_config_store.dart';
import '../../domain/auth/permission.dart';
import '../../domain/models/catalog_config.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/money.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/number_field.dart';
import '../../widgets/ui_kit.dart';

class AdminRatesScreen extends StatelessWidget {
  final UserRole role;
  final CatalogConfigStore store;
  final ValueChanged<UserRole> onRoleChanged;
  final VoidCallback? onOpenSamples;
  const AdminRatesScreen({super.key, required this.role, required this.store, required this.onRoleChanged, this.onOpenSamples});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canManage = RbacPolicy.can(role, Permission.manageRatesAndPresets);
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final config = store.config;
        return ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            AppPage(
              child: AppHeader(
                title: canManage ? 'Admin rates & catalog' : 'Settings',
                subtitle: canManage
                    ? 'Manage paper rates, ply options, print rate, GST and standard sizes.'
                    : 'Rates and pricing are managed by admin. Contact support for changes.',
                trailing: _RoleMenu(role: role, onChanged: onRoleChanged),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpace.maxContentWidth + 200),
                child: Column(children: [
                  if (!canManage)
                    BentoCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Customer view', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('Pricing/rate editing is restricted. You can browse catalog, calculate, place orders, and book samples.', style: TextStyle(color: c.muted, fontSize: 13, height: 1.5)),
                        const SizedBox(height: 8),
                        Text('Switch role to Admin / Seller to manage rates.', style: TextStyle(color: c.muted, fontSize: 12)),
                      ]),
                    )
                  else ...[
                    if (onOpenSamples != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.gap),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            key: const Key('open-sample-requests'),
                            onPressed: onOpenSamples,
                            icon: const Icon(Icons.inbox_outlined),
                            label: const Text('View sample requests'),
                          ),
                        ),
                      ),
                    _RatesCard(config: config, onSave: store.save),
                    const SizedBox(height: AppSpace.gap),
                    _PlyCard(config: config, onSave: store.save),
                    const SizedBox(height: AppSpace.gap),
                    _StandardSizesCard(config: config, onSave: store.save),
                    const SizedBox(height: AppSpace.gap),
                    _SupportConfigCard(config: config, onSave: store.save),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RoleMenu extends StatelessWidget {
  final UserRole role;
  final ValueChanged<UserRole> onChanged;
  const _RoleMenu({required this.role, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<UserRole>(
      tooltip: 'Switch role',
      onSelected: onChanged,
      itemBuilder: (_) => [for (final r in UserRole.values) PopupMenuItem(value: r, child: Text(r.label))],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(border: Border.all(color: context.colors.line), borderRadius: BorderRadius.circular(AppRadius.control), color: context.colors.surface),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.person_outline, size: 16, color: context.colors.muted), const SizedBox(width: 6), Text(role.label, style: TextStyle(fontSize: 12, color: context.colors.text, fontWeight: FontWeight.w600))]),
      ),
    );
  }
}

class _RatesCard extends StatelessWidget {
  final CatalogConfig config;
  final Future<void> Function(CatalogConfig) onSave;
  const _RatesCard({required this.config, required this.onSave});
  @override
  Widget build(BuildContext context) {
    return BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Rates & GST', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      NumberField(label: 'White paper rate', value: double.tryParse(config.whitePaperRatePerKg.value) ?? 0, suffix: 'Rs/kg', min: 0, onChanged: (v) => onSave(config.copyWith(whitePaperRatePerKg: DecimalRateValue(v.toStringAsFixed(2))))),
      NumberField(label: 'Brown paper rate', value: double.tryParse(config.brownPaperRatePerKg.value) ?? 0, suffix: 'Rs/kg', min: 0, onChanged: (v) => onSave(config.copyWith(brownPaperRatePerKg: DecimalRateValue(v.toStringAsFixed(2))))),
      NumberField(label: 'Print rate per printed side', value: double.tryParse(config.printRatePerSide.value) ?? 2, suffix: 'Rs/side', min: 0, onChanged: (v) => onSave(config.copyWith(printRatePerSide: DecimalRateValue(v.toStringAsFixed(2))))),
      NumberField(label: 'GST %', value: double.tryParse(config.gstPercent.value) ?? 5, suffix: '%', min: 0, onChanged: (v) => onSave(config.copyWith(gstPercent: DecimalRateValue(v.toStringAsFixed(2))))),
      NumberField(label: 'Default shipping / Porter', value: double.tryParse(config.defaultShippingOrPorter.value) ?? 0, suffix: 'Rs', min: 0, onChanged: (v) => onSave(config.copyWith(defaultShippingOrPorter: DecimalRateValue(v.toStringAsFixed(2))))),
      SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Apply GST to shipping/Porter'), value: config.applyGstToShipping, onChanged: (v) => onSave(config.copyWith(applyGstToShipping: v))),
    ]));
  }
}

class _PlyCard extends StatelessWidget {
  final CatalogConfig config;
  final Future<void> Function(CatalogConfig) onSave;
  const _PlyCard({required this.config, required this.onSave});
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Ply options', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (var i = 0; i < config.plyOptions.length; i++)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(AppRadius.control), border: Border.all(color: c.line)),
          child: Column(children: [
            Row(children: [
              Expanded(child: Text('${config.plyOptions[i].plyCount} ply (${config.plyOptions[i].label})', style: TextStyle(color: c.text, fontWeight: FontWeight.w600))),
              Switch(value: config.plyOptions[i].enabled, onChanged: (v) {
                final next = [...config.plyOptions];
                next[i] = next[i].copyWith(enabled: v);
                onSave(config.copyWith(plyOptions: next));
              }),
            ]),
            NumberField(
              label: '${config.plyOptions[i].plyCount} ply base rate',
              value: double.tryParse(config.plyOptions[i].baseRatePerKg.toString()) ?? 0,
              suffix: 'Rs/kg',
              min: 0,
              onChanged: (v) {
                final next = [...config.plyOptions];
                next[i] = next[i].copyWith(baseRatePerKg: Money.dec(v.toStringAsFixed(2)));
                onSave(config.copyWith(plyOptions: next));
              },
            ),
          ]),
        ),
    ]));
  }
}

class _StandardSizesCard extends StatelessWidget {
  final CatalogConfig config;
  final Future<void> Function(CatalogConfig) onSave;
  const _StandardSizesCard({required this.config, required this.onSave});
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Standard sizes', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text('Shown upfront in catalog. Toggle fast dispatch / enabled.', style: TextStyle(color: c.muted, fontSize: 12)),
      const SizedBox(height: 12),
      for (var i = 0; i < config.standardSizes.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Expanded(child: Text(config.standardSizes[i].dimensionLabel, style: TextStyle(color: c.text, fontSize: 13))),
            const SizedBox(width: 8),
            _chip(context, 'Fast', config.standardSizes[i].fastDispatch, () {
              final next = [...config.standardSizes]; next[i] = next[i].copyWith(fastDispatch: !next[i].fastDispatch); onSave(config.copyWith(standardSizes: next));
            }),
            const SizedBox(width: 8),
            _chip(context, 'On', config.standardSizes[i].enabled, () {
              final next = [...config.standardSizes]; next[i] = next[i].copyWith(enabled: !next[i].enabled); onSave(config.copyWith(standardSizes: next));
            }),
          ]),
        ),
    ]));
  }

  Widget _chip(BuildContext context, String label, bool active, VoidCallback onTap) {
    final c = context.colors;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(AppRadius.chip), child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: active ? c.accentSoft : c.surface, borderRadius: BorderRadius.circular(AppRadius.chip), border: Border.all(color: active ? c.accent : c.line)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: active ? c.accent : c.muted)),
    ));
  }
}

class _SupportConfigCard extends StatelessWidget {
  final CatalogConfig config;
  final Future<void> Function(CatalogConfig) onSave;
  const _SupportConfigCard({required this.config, required this.onSave});
  @override
  Widget build(BuildContext context) {
    return BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Support & onboarding', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      TextFormField(initialValue: config.whatsappNumber, decoration: const InputDecoration(labelText: 'WhatsApp number (digits, e.g. 919999999999)'), onChanged: (v) => onSave(config.copyWith(whatsappNumber: v.trim()))),
      const SizedBox(height: 12),
      TextFormField(initialValue: config.whatsappDefaultMessage, decoration: const InputDecoration(labelText: 'Default WhatsApp message'), minLines: 2, maxLines: 3, onChanged: (v) => onSave(config.copyWith(whatsappDefaultMessage: v))),
      SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Show demo walkthrough for customers'), value: config.showDemoOnboarding, onChanged: (v) => onSave(config.copyWith(showDemoOnboarding: v))),
    ]));
  }
}
