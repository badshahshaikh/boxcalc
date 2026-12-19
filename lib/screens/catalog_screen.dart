
import 'package:flutter/material.dart';

import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/ui_kit.dart';

class CatalogScreen extends StatelessWidget {
  final void Function(String id) onOpen;

  const CatalogScreen({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = <_CatalogItem>[
      _CatalogItem(
        id: 'universal',
        illustration: const BoxIllustration(IllustrationKind.universal, width: 120, height: 96),
        title: 'Universal Box',
        subtitle: 'Custom size and spec',
        enabled: true,
        featured: true,
      ),
      _CatalogItem(
        id: 'lock',
        illustration: const BoxIllustration(IllustrationKind.lockBottom, width: 88, height: 72),
        title: 'Lock Bottom',
        subtitle: 'Coming next',
        enabled: false,
      ),
      _CatalogItem(
        id: 'paper',
        illustration: const BoxIllustration(IllustrationKind.paper, width: 88, height: 72),
        title: 'Paper',
        subtitle: 'Coming next',
        enabled: false,
      ),
      _CatalogItem(
        id: 'sheet',
        illustration: const BoxIllustration(IllustrationKind.sheet, width: 88, height: 72),
        title: 'Sheet',
        subtitle: 'Coming next',
        enabled: false,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppSpace.twoColumnBreak;
        final content = wide ? _wideLayout(context, items) : _narrowLayout(context, items);
        return ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            const AppPage(
              child: AppHeader(
                title: 'Catalog',
                subtitle: 'Choose what you want to calculate.',
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpace.maxContentWidth + 200),
                child: content,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.x16),
              child: Center(
                child: Text(
                  'More box types coming soon.',
                  style: TextStyle(color: c.muted, fontSize: 12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _narrowLayout(BuildContext context, List<_CatalogItem> items) {
    return Column(
      children: [
        for (final item in items) ...[
          _CatalogCard(item: item, onTap: () => onOpen(item.id)),
          const SizedBox(height: AppSpace.gap),
        ],
      ],
    );
  }

  Widget _wideLayout(BuildContext context, List<_CatalogItem> items) {
    final featured = items.first;
    final rest = items.skip(1).toList();
    return Column(
      children: [
        _CatalogCard(item: featured, onTap: () => onOpen(featured.id)),
        const SizedBox(height: AppSpace.gap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < rest.length; i++) ...[
              Expanded(child: _CatalogCard(item: rest[i], onTap: () => onOpen(rest[i].id), compact: true)),
              if (i != rest.length - 1) const SizedBox(width: AppSpace.gap),
            ],
          ],
        ),
      ],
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
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: radius,
              border: Border.all(color: c.line),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 2, offset: const Offset(0, 1))],
            ),
            child: Opacity(
              opacity: item.enabled ? 1 : 0.6,
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        item.illustration,
                        const SizedBox(height: AppSpace.x12),
                        Text(item.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.text)),
                        const SizedBox(height: 2),
                        Text(item.subtitle, style: TextStyle(fontSize: 12, color: c.muted)),
                      ],
                    )
                  : Row(
                      children: [
                        SizedBox(width: item.featured ? 140 : 96, height: item.featured ? 110 : 80, child: Center(child: item.illustration)),
                        const SizedBox(width: AppSpace.x16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.featured)
                                Container(
                                  margin: const EdgeInsets.only(bottom: AppSpace.x8),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(AppRadius.chip), border: Border.all(color: c.line)),
                                  child: Text('READY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.accent, letterSpacing: 0.4)),
                                ),
                              Text(item.title, style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 4),
                              Text(item.subtitle, style: TextStyle(fontSize: 14, color: c.muted)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: c.muted),
                      ],
                    ),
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
        AppPage(
          child: AppHeader(title: name, subtitle: 'Coming next', onBack: onBack),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(AppRadius.card), border: Border.all(color: c.line)),
              child: Icon(Icons.hourglass_empty, color: c.muted, size: 32),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.x16),
          child: Center(
            child: Text(
              'This calculator is coming next.\nUniversal Box is ready to use.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.muted, fontSize: 14, height: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
