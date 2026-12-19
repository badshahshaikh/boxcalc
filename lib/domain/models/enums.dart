
// Domain enums (pure Dart, no Flutter imports).

enum UserRole { customer, adminSeller, production }

enum PaperType { white, brown }

enum BuyerType { b2b, b2c }

enum OrderStatus { draft, placed, confirmed, inProduction, dispatched, delivered, cancelled }

enum SampleStatus { requested, approved, dispatched, shipped, delivered, closed, cancelled }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.customer => 'Customer',
        UserRole.adminSeller => 'Admin / Seller',
        UserRole.production => 'Production',
      };
}

extension PaperTypeX on PaperType {
  String get label => switch (this) {
        PaperType.white => 'White',
        PaperType.brown => 'Brown',
      };

  static PaperType fromLegacyName(String? raw) {
    if (raw == 'white') return PaperType.white;
    // Legacy "red" and unknown values map to brown (safe default).
    return PaperType.brown;
  }
}

extension BuyerTypeX on BuyerType {
  String get label => switch (this) {
        BuyerType.b2b => 'B2B',
        BuyerType.b2c => 'B2C',
      };
}

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.draft => 'Draft',
        OrderStatus.placed => 'Placed',
        OrderStatus.confirmed => 'Confirmed',
        OrderStatus.inProduction => 'In production',
        OrderStatus.dispatched => 'Dispatched',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };
}

extension SampleStatusX on SampleStatus {
  String get label => switch (this) {
        SampleStatus.requested => 'Requested',
        SampleStatus.approved => 'Approved',
        SampleStatus.dispatched => 'Dispatched',
        SampleStatus.shipped => 'Shipped',
        SampleStatus.delivered => 'Delivered',
        SampleStatus.closed => 'Closed',
        SampleStatus.cancelled => 'Cancelled',
      };
}
