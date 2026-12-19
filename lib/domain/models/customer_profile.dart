
import 'enums.dart';

class CustomerProfile {
  final String id;
  final String name;
  final String phone;
  final String address;
  final String? companyName;
  final String? gstin;
  final BuyerType buyerType;

  const CustomerProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.companyName,
    this.gstin,
    required this.buyerType,
  });

  CustomerProfile copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    String? companyName,
    String? gstin,
    BuyerType? buyerType,
  }) {
    return CustomerProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      companyName: companyName ?? this.companyName,
      gstin: gstin ?? this.gstin,
      buyerType: buyerType ?? this.buyerType,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'companyName': companyName,
        'gstin': gstin,
        'buyerType': buyerType.name,
      };

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    return CustomerProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      companyName: json['companyName'] as String?,
      gstin: json['gstin'] as String?,
      buyerType: BuyerType.values.firstWhere(
        (e) => e.name == json['buyerType'],
        orElse: () => BuyerType.b2c,
      ),
    );
  }
}
