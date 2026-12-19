
import 'package:flutter/material.dart';

import '../domain/models/catalog_config.dart';
import '../domain/models/enums.dart';
import '../domain/models/standard_size_preset.dart';
import '../features/support/support_widgets.dart';
import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/ui_kit.dart';

class CatalogScreen extends StatelessWidget {
  final void Function(String id) onOpen;
  final CatalogConfig config;
  final UserRole role;
  final ValueChanged<UserRole> onRoleChanged;
  final ValueChanged<StandardSizePreset> onSelectPreset;
  final VoidCallback onDismissDemo;
  final VoidCallback? onBookSample;
  final void Function(StandardSizePreset preset)? onBookSamplePreset;

  const CatalogScreen({
    super.key,
    required this.onOpen,
    required this.config,
    required this.role,
    required this.onRoleChanged,
    required this.onSelectPreset,
    required this.onDismissDemo,
    this.onBookSample,
    this.onBookSamplePreset,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final presets = config.standardSizes.where((p) => p.enabled).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppSpace.twoColumnBreak;
        return ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            AppPage(
              child: AppHeader(
                title: 'Catalog',
                subtitle: 'Choose a standard size or start a custom box.',
                trailing: WhatsAppSupportButton(phoneNumber: config.whatsappNumber, message: config.whatsappDefaultMessage, compact: true),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpace.maxContentWidth + 200),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (config.showDemoOnboarding) ...[
                    DemoOnboardingCard(onDismiss: onDismissDemo),
                    const SizedBox(height: AppSpace.gap),
                  ],
                  WhatsAppSupportButton(phoneNumber: config.whatsappNumber, message: config.whatsappDefaultMessage),
                  const SizedBox(height: AppSpace.x12),
                  if (onBookSample != null)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        key: const Key('catalog-book-sample'),
                        onPressed: onBookSample,
                        icon: const Icon(Icons.science_outlined),
                        label: const Text('Book sample'),
                      ),
                    ),
                  const SizedBox(height: AppSpace.x16),
                  Text('Standard sizes', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Fast-dispatch presets. Tap to prefill calculator.', style: TextStyle(color: c.muted, fontSize: 12)),
                  const SizedBox(height: AppSpace.x12),
                  _presetGrid(context, presets, wide: wide),
                  const SizedBox(height: AppSpace.x24),
                  Text('Custom & more', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpace.x12),
                  _CatalogCard(
                    item: const _CatalogItem(
                      id: 'universal',
                      illustration: BoxIllustration(IllustrationKind.universal, width: 120, height: 96),
                      title: 'Universal Box',
                      subtitle: 'Custom size and spec',
                      enabled: true,
                      featured: true,
                    ),
                    onTap: () => onOpen('universal'),
                  ),
                  const SizedBox(height: AppSpace.gap),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: _CatalogCard(compact: true, item: const _CatalogItem(id: 'lock', illustration: BoxIllustration(IllustrationKind.lockBottom, width: 88, height: 72), title: 'Lock Bottom', subtitle: 'Coming next', enabled: false), onTap: () => onOpen('lock'))),
                    const SizedBox(width: AppSpace.gap),
                    Expanded(child: _CatalogCard(compact: true, item: const _CatalogItem(id: 'paper', illustration: BoxIllustration(IllustrationKind.paper, width: 88, height: 72), title: 'Paper', subtitle: 'Coming next', enabled: false), onTap: () => onOpen('paper'))),
                  ]),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _presetGrid(BuildContext context, List<StandardSizePreset> presets, {required bool wide}) {
    final columns = wide ? 3 : 2;
    return LayoutBuilder(builder: (context, constraints) {
      final gap = AppSpace.gap;
      final tileWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final preset in presets)
            SizedBox(width: tileWidth, child: _PresetCard(preset: preset, onTap: () => onSelectPreset(preset), onBookSample: onBookSamplePreset == null ? null : () => onBookSamplePreset!(preset))),
        ],
      );
    });
  }
}

class _PresetCard extends StatelessWidget {
  final StandardSizePreset preset;
  final VoidCallback onTap;
  final VoidCallback? onBookSample;
  const _PresetCard({required this.preset, required this.onTap, this.onBookSample});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: 'Standard size ${preset.dimensionLabel}${preset.fastDispatch ? ", fast dispatch" : ""}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            key: Key('preset-${preset.id}'),
            padding: const EdgeInsets.all(AppSpace.x12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: c.line),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 2, offset: const Offset(0, 1))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(preset.dimensionLabel, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text))),
                if (preset.fastDispatch)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(AppRadius.chip), border: Border.all(color: c.line)),
                    child: Text('Fast dispatch', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.accent)),
                  ),
              ]),
              const SizedBox(height: 6),
              Text('${preset.defaultPly} ply ? ${preset.defaultPaper.label} paper', style: TextStyle(fontSize: 12, color: c.muted)),
              if (onBookSample != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 34,
                  child: OutlinedButton(
                    key: Key('preset-book-sample-${preset.id}'),
                    onPressed: onBookSample,
                    child: const Text('Book sample', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _CatalogItem {
  final String id;
  final Widget illustration;
  final String title;
  final String subtitle;
  final bool enabled;
  final bool featured;
  const _CatalogItem({required this.id, required this.illustration, required this.title, required this.subtitle, required this.enabled, this.featured = false});
}

class _CatalogCard extends StatelessWidget {
  final _CatalogItem item;
  final VoidCallback onTap;
  final bool compact;
  const _CatalogCard({required this.item, required this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppRadius.card);
    return Semantics(
      button: true,
      label: '${item.title}, ${item.subtitle}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: AppMotion.duration(context),
            padding: EdgeInsets.all(compact ? AppSpace.x16 : AppSpace.x24),
            decoration: BoxDecoration(color: c.surface, borderRadius: radius, border: Border.all(color: c.line), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 2, offset: const Offset(0, 1))]),
            child: Opacity(
              opacity: item.enabled ? 1 : 0.6,
              child: compact
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      item.illustration,
                      const SizedBox(height: AppSpace.x12),
                      Text(item.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.text)),
                      const SizedBox(height: 2),
                      Text(item.subtitle, style: TextStyle(fontSize: 12, color: c.muted)),
                    ])
                  : Row(children: [
                      SizedBox(width: item.featured ? 140 : 96, height: item.featured ? 110 : 80, child: Center(child: item.illustration)),
                      const SizedBox(width: AppSpace.x16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (item.featured)
                          Container(margin: const EdgeInsets.only(bottom: AppSpace.x8), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(AppRadius.chip), border: Border.all(color: c.line)), child: Text('READY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.accent, letterSpacing: 0.4))),
                        Text(item.title, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(item.subtitle, style: TextStyle(fontSize: 14, color: c.muted)),
                      ])),
                      Icon(Icons.chevron_right, color: c.muted),
                    ]),
            ),
          ),
        ),
      ),
    );
  }
}

class ComingNextScreen extends StatelessWidget {
  final String name;
  final VoidCallback onBack;
  const ComingNextScreen({super.key, required this.name, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        AppPage(child: AppHeader(title: name, subtitle: 'Coming next', onBack: onBack)),
        Padding(padding: const EdgeInsets.only(top: 60), child: Center(child: Container(width: 72, height: 72, decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(AppRadius.card), border: Border.all(color: c.line)), child: Icon(Icons.hourglass_empty, color: c.muted, size: 32)))),
        Padding(padding: const EdgeInsets.only(top: AppSpace.x16), child: Center(child: Text('This calculator is coming next.\nUniversal Box is ready to use.', textAlign: TextAlign.center, style: TextStyle(color: c.muted, fontSize: 14, height: 1.5)))),
      ],
    );
  }
}
