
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
  final PaperType paperType;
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
    this.paperType = PaperType.brown,
    this.standardSizeId,
    this.lengthIn,
    this.widthIn,
    this.heightIn,
    required this.shippingOrPorterCharge,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  SampleRequest copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    int? ply,
    String? quality,
    PaperType? paperType,
    String? standardSizeId,
    double? lengthIn,
    double? widthIn,
    double? heightIn,
    Decimal? shippingOrPorterCharge,
    SampleStatus? status,
    DateTime? createdAt,
    String? notes,
  }) {
    return SampleRequest(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      ply: ply ?? this.ply,
      quality: quality ?? this.quality,
      paperType: paperType ?? this.paperType,
      standardSizeId: standardSizeId ?? this.standardSizeId,
      lengthIn: lengthIn ?? this.lengthIn,
      widthIn: widthIn ?? this.widthIn,
      heightIn: heightIn ?? this.heightIn,
      shippingOrPorterCharge: shippingOrPorterCharge ?? this.shippingOrPorterCharge,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  String get sizeLabel {
    if (lengthIn == null || widthIn == null || heightIn == null) return 'Custom size';
    String fmt(double v) => v.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
    return '${fmt(lengthIn!)}x${fmt(widthIn!)}x${fmt(heightIn!)} in';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'ply': ply,
        'quality': quality,
        'paperType': paperType.name,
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
      paperType: PaperTypeX.fromLegacyName(json['paperType'] as String?),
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
