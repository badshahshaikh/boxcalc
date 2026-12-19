
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/app_theme.dart';
import '../../widgets/ui_kit.dart';

class DemoOnboardingCard extends StatelessWidget {
  final VoidCallback onDismiss;
  const DemoOnboardingCard({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final steps = const [
      ('1', 'Choose a standard size or enter custom dimensions'),
      ('2', 'Select paper (white/brown), ply, and printed sides'),
      ('3', 'Get instant price and place order or book a sample'),
      ('4', 'Need help? Use WhatsApp support for quick ordering'),
    ];
    return BentoCard(
      padding: const EdgeInsets.all(AppSpace.x16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('How it works', style: Theme.of(context).textTheme.titleMedium)),
          IconButton(
            onPressed: onDismiss,
            tooltip: 'Dismiss demo',
            icon: Icon(Icons.close, size: 18, color: c.muted),
          ),
        ]),
        const SizedBox(height: 4),
        for (final s in steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(AppRadius.chip), border: Border.all(color: c.line)),
                child: Text(s.$1, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.accent)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(s.$2, style: TextStyle(fontSize: 13, color: c.text, height: 1.4))),
            ]),
          ),
      ]),
    );
  }
}

class WhatsAppSupportButton extends StatelessWidget {
  final String phoneNumber;
  final String message;
  final bool compact;
  const WhatsAppSupportButton({super.key, required this.phoneNumber, required this.message, this.compact = false});

  Future<void> _open() async {
    final uri = Uri.parse('https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (compact) {
      return IconButton(
        onPressed: _open,
        tooltip: 'WhatsApp support',
        style: IconButton.styleFrom(backgroundColor: c.accentSoft, foregroundColor: c.accent, side: BorderSide(color: c.line)),
        icon: const Icon(Icons.chat_outlined),
      );
    }
    return OutlinedButton.icon(
      key: const Key('whatsapp-support-button'),
      onPressed: _open,
      icon: const Icon(Icons.chat_outlined),
      label: const Text('WhatsApp support / order'),
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    );
  }
}
