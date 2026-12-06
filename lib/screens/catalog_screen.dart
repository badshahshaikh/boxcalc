import 'package:flutter/material.dart';

import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/ui_kit.dart';

class CatalogScreen extends StatelessWidget {
  final void Function(String id) onOpen;

  const CatalogScreen({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        const AppHeader(
          title: 'BoxTrack',
          subtitle: 'Catalog · choose what you want to calculate',
        ),
        _CatalogCard(
          illustration: const BoxIllustration(
            IllustrationKind.universal,
            width: 96,
            height: 80,
          ),
          title: 'Universal Box',
          subtitle: 'Customised size and spec',
          onTap: () => onOpen('universal'),
        ),
        _CatalogCard(
          illustration: const BoxIllustration(
            IllustrationKind.lockBottom,
            width: 96,
            height: 80,
          ),
          title: 'Lock Bottom',
          subtitle: 'Coming next',
          enabled: false,
          onTap: () => onOpen('lock'),
        ),
        _CatalogCard(
          illustration: const BoxIllustration(
            IllustrationKind.paper,
            width: 96,
            height: 80,
          ),
          title: 'Paper',
          subtitle: 'Coming next',
          enabled: false,
          onTap: () => onOpen('paper'),
        ),
        _CatalogCard(
          illustration: const BoxIllustration(
            IllustrationKind.sheet,
            width: 96,
            height: 80,
          ),
          title: 'Sheet',
          subtitle: 'Coming next',
          enabled: false,
          onTap: () => onOpen('sheet'),
        ),
      ],
    );
  }
}

class _CatalogCard extends StatelessWidget {
  final Widget illustration;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;

  const _CatalogCard({
    required this.illustration,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: enabled ? onTap : () => onTap(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppPalette.surface,
            border: Border.all(color: AppPalette.line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              SizedBox(width: 96, height: 80, child: illustration),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: enabled
                            ? AppPalette.muted
                            : AppPalette.gold.withValues(alpha: .8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        AppHeader(title: name, subtitle: 'Coming next', onBack: onBack),
        const Padding(
          padding: EdgeInsets.only(top: 60),
          child: Center(
            child: Icon(
              Icons.construction,
              color: AppPalette.muted,
              size: 48,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Center(
            child: Text(
              'This calculator is coming next.\nUniversal Box is ready to use.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppPalette.muted, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
