
import 'package:flutter/material.dart';

import 'app_theme.dart';

class AppPage extends StatelessWidget {
  final Widget child;
  const AppPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpace.maxContentWidth),
        child: child,
      ),
    );
  }
}

class BentoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final bool selected;

  const BentoCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.onTap,
    this.semanticsLabel,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppRadius.card);
    final bg = color ?? (selected ? c.accentSoft : c.surface);
    final border = borderColor ?? (selected ? c.accent : c.line);
    final card = AnimatedContainer(
      duration: AppMotion.duration(context),
      padding: padding ?? const EdgeInsets.all(AppSpace.x16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: border, width: selected ? 1.5 : 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: card,
        ),
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  const AppHeader({super.key, required this.title, this.subtitle, this.onBack, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpace.x12),
              child: IconButton(
                onPressed: onBack,
                tooltip: 'Back',
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: c.surface,
                  foregroundColor: c.text,
                  side: BorderSide(color: c.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.control)),
                ),
                icon: const Icon(Icons.arrow_back, size: 20),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.line),
                      ),
                      child: Icon(Icons.inventory_2_outlined, size: 16, color: c.accent),
                    ),
                    const SizedBox(width: AppSpace.x8),
                    Text('Boxman', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.muted, letterSpacing: 0.2)),
                  ],
                ),
                const SizedBox(height: AppSpace.x8),
                Text(title, style: Theme.of(context).textTheme.displaySmall),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.x4),
                    child: Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.muted)),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final int? number;
  final String title;
  final Widget? trailing;
  final String? hint;

  const SectionTitle({super.key, this.number, required this.title, this.trailing, this.hint});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x12, top: AppSpace.x8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (number != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.x8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.accentSoft,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      border: Border.all(color: c.line),
                    ),
                    child: Text(
                      '${number!}'.padLeft(2, '0'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.accent, letterSpacing: 0.4),
                    ),
                  ),
                ),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
              ?trailing,
            ],
          ),
          ?(hint != null
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpace.x4),
                  child: Text(hint!, style: Theme.of(context).textTheme.bodySmall),
                )
              : null),
        ],
      ),
    );
  }
}

class Segmented<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  const Segmented({super.key, required this.value, required this.options, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(AppRadius.control),
        color: c.surface2,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            Semantics(
              selected: value == option.$1,
              button: true,
              child: InkWell(
                onTap: () => onChanged(option.$1),
                child: AnimatedContainer(
                  duration: AppMotion.duration(context),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  color: value == option.$1 ? c.accentSoft : Colors.transparent,
                  child: Text(
                    option.$2,
                    style: TextStyle(
                      color: value == option.$1 ? c.accent : c.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: AppSpace.x12),
      padding: const EdgeInsets.all(AppSpace.x12),
      decoration: BoxDecoration(
        color: c.danger.withValues(alpha: 0.06),
        border: Border.all(color: c.danger.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: c.danger, size: 18),
          const SizedBox(width: AppSpace.x8),
          Expanded(child: Text(message, style: TextStyle(color: c.danger, fontSize: 13))),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? bg;
  const StatusChip(this.label, {super.key, this.color, this.bg});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg ?? c.surface2,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: c.line),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color ?? c.muted)),
    );
  }
}
