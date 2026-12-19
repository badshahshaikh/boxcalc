
import 'package:decimal/decimal.dart';
import 'enums.dart';
import 'money.dart';

class SampleRequest {
  final String id;
  final String name;
  final String phone;
  final String address;
  final int ply;
  final String quality;
  final String? standardSizeId;
  final double? lengthIn;
  final double? widthIn;
  final double? heightIn;
  final Decimal shippingOrPorterCharge;
  final SampleStatus status;
  final DateTime createdAt;
  final String? notes;

  const SampleRequest({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.ply,
    required this.quality,
    this.standardSizeId,
    this.lengthIn,
    this.widthIn,
    this.heightIn,
    required this.shippingOrPorterCharge,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'ply': ply,
        'quality': quality,
        'standardSizeId': standardSizeId,
        'lengthIn': lengthIn,
        'widthIn': widthIn,
        'heightIn': heightIn,
        'shippingOrPorterCharge': shippingOrPorterCharge.toString(),
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  factory SampleRequest.fromJson(Map<String, dynamic> json) {
    return SampleRequest(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      ply: (json['ply'] as num?)?.toInt() ?? 3,
      quality: json['quality'] as String? ?? 'Standard',
      standardSizeId: json['standardSizeId'] as String?,
      lengthIn: (json['lengthIn'] as num?)?.toDouble(),
      widthIn: (json['widthIn'] as num?)?.toDouble(),
      heightIn: (json['heightIn'] as num?)?.toDouble(),
      shippingOrPorterCharge: Money.dec(json['shippingOrPorterCharge'] ?? 0),
      status: SampleStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => SampleStatus.requested),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      notes: json['notes'] as String?,
    );
  }
}
