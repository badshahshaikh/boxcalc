
import 'package:flutter/material.dart';

import '../../data/local/sample_store.dart';
import '../../domain/auth/permission.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/money.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/ui_kit.dart';

class AdminSamplesScreen extends StatelessWidget {
  final UserRole role;
  final SampleStore store;
  const AdminSamplesScreen({super.key, required this.role, required this.store});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canView = RbacPolicy.can(role, Permission.viewAllOrders) || RbacPolicy.can(role, Permission.manageRatesAndPresets);
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final items = store.items;
        return ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            const AppPage(child: AppHeader(title: 'Sample requests', subtitle: 'Review sample bookings and update status.')),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: !canView
                    ? BentoCard(child: Text('Admin/Seller access required to view sample requests.', style: TextStyle(color: c.muted)))
                    : Column(children: [
                        if (store.loading) const Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
                        if (!store.loading && items.isEmpty)
                          BentoCard(child: Text('No sample requests yet.', style: TextStyle(color: c.muted))),
                        for (final s in items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpace.gap),
                            child: BentoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(child: Text(s.name, style: Theme.of(context).textTheme.titleMedium)),
                                _StatusPill(status: s.status),
                              ]),
                              const SizedBox(height: 6),
                              Text('ID: ${s.id}', style: TextStyle(color: c.muted, fontSize: 11)),
                              const SizedBox(height: 8),
                              _line(context, 'Phone', s.phone),
                              _line(context, 'Address', s.address),
                              _line(context, 'Size', s.sizeLabel),
                              _line(context, 'Spec', '${s.ply} ply ? ${s.quality} ? ${s.paperType.label} paper'),
                              _line(context, 'Shipping/Porter', '?${Money.format(s.shippingOrPorterCharge)}'),
                              if (s.notes != null && s.notes!.isNotEmpty) _line(context, 'Notes', s.notes!),
                              const SizedBox(height: 8),
                              Wrap(spacing: 8, runSpacing: 8, children: [
                                for (final status in const [SampleStatus.requested, SampleStatus.approved, SampleStatus.dispatched, SampleStatus.closed])
                                  OutlinedButton(
                                    key: Key('sample-status-${s.id}-${status.name}'),
                                    onPressed: s.status == status ? null : () => store.updateStatus(s.id, status),
                                    child: Text(status.label),
                                  ),
                              ]),
                            ])),
                          ),
                      ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _line(BuildContext context, String label, String value) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 120, child: Text(label, style: TextStyle(color: c.muted, fontSize: 12))),
        Expanded(child: Text(value, style: TextStyle(color: c.text, fontSize: 13))),
      ]),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final SampleStatus status;
  const _StatusPill({required this.status});
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(AppRadius.chip), border: Border.all(color: c.line)),
      child: Text(status.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.accent)),
    );
  }
}
