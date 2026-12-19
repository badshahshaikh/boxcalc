
import 'package:decimal/decimal.dart';
import 'customer_profile.dart';
import 'enums.dart';
import 'money.dart';
import 'pricing_quote.dart';

class OrderLine {
  final String id;
  final String? standardSizeId;
  final double lengthIn;
  final double widthIn;
  final double heightIn;
  final int ply;
  final PaperType paperType;
  final int quantity;
  final int printedSides;
  final PricingQuote quote;

  const OrderLine({
    required this.id,
    this.standardSizeId,
    required this.lengthIn,
    required this.widthIn,
    required this.heightIn,
    required this.ply,
    required this.paperType,
    required this.quantity,
    required this.printedSides,
    required this.quote,
  });

  String get sizeLabel => '${_fmt(lengthIn)}x${_fmt(widthIn)}x${_fmt(heightIn)}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'standardSizeId': standardSizeId,
        'lengthIn': lengthIn,
        'widthIn': widthIn,
        'heightIn': heightIn,
        'ply': ply,
        'paperType': paperType.name,
        'quantity': quantity,
        'printedSides': printedSides,
        'quote': quote.toJson(),
      };

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    return OrderLine(
      id: json['id'] as String? ?? '',
      standardSizeId: json['standardSizeId'] as String?,
      lengthIn: (json['lengthIn'] as num?)?.toDouble() ?? 0,
      widthIn: (json['widthIn'] as num?)?.toDouble() ?? 0,
      heightIn: (json['heightIn'] as num?)?.toDouble() ?? 0,
      ply: (json['ply'] as num?)?.toInt() ?? 3,
      paperType: PaperTypeX.fromLegacyName(json['paperType'] as String?),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      printedSides: (json['printedSides'] as num?)?.toInt() ?? 0,
      quote: PricingQuote.fromJson((json['quote'] as Map?)?.cast<String, dynamic>() ?? const {}),
    );
  }
}

class Order {
  final String id;
  final CustomerProfile customer;
  final BuyerType buyerType;
  final OrderStatus status;
  final List<OrderLine> lines;
  final Decimal subtotal;
  final Decimal gstTotal;
  final Decimal shippingTotal;
  final Decimal grandTotal;
  final DateTime createdAt;
  final String? notes;

  const Order({
    required this.id,
    required this.customer,
    required this.buyerType,
    required this.status,
    required this.lines,
    required this.subtotal,
    required this.gstTotal,
    required this.shippingTotal,
    required this.grandTotal,
    required this.createdAt,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer': customer.toJson(),
        'buyerType': buyerType.name,
        'status': status.name,
        'lines': lines.map((e) => e.toJson()).toList(),
        'subtotal': subtotal.toString(),
        'gstTotal': gstTotal.toString(),
        'shippingTotal': shippingTotal.toString(),
        'grandTotal': grandTotal.toString(),
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String? ?? '',
      customer: CustomerProfile.fromJson((json['customer'] as Map?)?.cast<String, dynamic>() ?? const {}),
      buyerType: BuyerType.values.firstWhere((e) => e.name == json['buyerType'], orElse: () => BuyerType.b2c),
      status: OrderStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => OrderStatus.placed),
      lines: ((json['lines'] as List?) ?? const []).map((e) => OrderLine.fromJson((e as Map).cast<String, dynamic>())).toList(),
      subtotal: Money.dec(json['subtotal'] ?? 0),
      gstTotal: Money.dec(json['gstTotal'] ?? 0),
      shippingTotal: Money.dec(json['shippingTotal'] ?? 0),
      grandTotal: Money.dec(json['grandTotal'] ?? 0),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      notes: json['notes'] as String?,
    );
  }
}

String _fmt(double v) => v.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
