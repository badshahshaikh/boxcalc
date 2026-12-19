
import 'package:decimal/decimal.dart';
import 'money.dart';

class PlyOption {
  final String id;
  final String label;
  final int plyCount;
  final bool enabled;
  final Decimal baseRatePerKg;

  const PlyOption({
    required this.id,
    required this.label,
    required this.plyCount,
    required this.enabled,
    required this.baseRatePerKg,
  });

  PlyOption copyWith({String? id, String? label, int? plyCount, bool? enabled, Decimal? baseRatePerKg}) {
    return PlyOption(
      id: id ?? this.id,
      label: label ?? this.label,
      plyCount: plyCount ?? this.plyCount,
      enabled: enabled ?? this.enabled,
      baseRatePerKg: baseRatePerKg ?? this.baseRatePerKg,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'plyCount': plyCount,
        'enabled': enabled,
        'baseRatePerKg': baseRatePerKg.toString(),
      };

  factory PlyOption.fromJson(Map<String, dynamic> json) {
    return PlyOption(
      id: json['id'] as String? ?? 'ply_${json['plyCount'] ?? 3}',
      label: json['label'] as String? ?? '${json['plyCount'] ?? 3} ply',
      plyCount: (json['plyCount'] as num?)?.toInt() ?? 3,
      enabled: json['enabled'] as bool? ?? true,
      baseRatePerKg: Money.dec(json['baseRatePerKg'] ?? 0),
    );
  }
}
