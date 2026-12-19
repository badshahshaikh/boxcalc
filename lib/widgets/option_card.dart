
import 'package:flutter/material.dart';

import 'app_theme.dart';

class OptionCard extends StatelessWidget {
  final Widget illustration;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const OptionCard({
    super.key,
    required this.illustration,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppRadius.card);
    final borderColor = selected ? c.accent : c.line;
    final bg = selected ? c.accentSoft : c.surface;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: subtitle == null ? title : '$title, $subtitle',
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: radius,
            child: AnimatedContainer(
              duration: AppMotion.duration(context),
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 2, offset: const Offset(0, 1)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected)
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                        child: Icon(Icons.check, size: 14, color: c.onAccent),
                      ),
                    )
                  else
                    const SizedBox(height: 20),
                  illustration,
                  const SizedBox(height: 8),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.text),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.muted, fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WideOptionCard extends StatelessWidget {
  final Widget illustration;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const WideOptionCard({
    super.key,
    required this.illustration,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppRadius.card);
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $subtitle',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: AppMotion.duration(context),
            margin: const EdgeInsets.only(bottom: AppSpace.x8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? c.accentSoft : c.surface,
              border: Border.all(color: selected ? c.accent : c.line, width: selected ? 1.5 : 1),
              borderRadius: radius,
            ),
            child: Row(
              children: [
                illustration,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.text)),
                      Text(subtitle, style: TextStyle(color: c.muted, fontSize: 12)),
                    ],
                  ),
                ),
                if (selected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                    child: Icon(Icons.check, size: 14, color: c.onAccent),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
