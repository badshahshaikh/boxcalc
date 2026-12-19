
import 'enums.dart';

class StandardSizePreset {
  final String id;
  final String name;
  final double lengthIn;
  final double widthIn;
  final double heightIn;
  final int defaultPly;
  final PaperType defaultPaper;
  final bool fastDispatch;
  final bool enabled;

  const StandardSizePreset({
    required this.id,
    required this.name,
    required this.lengthIn,
    required this.widthIn,
    required this.heightIn,
    required this.defaultPly,
    required this.defaultPaper,
    required this.fastDispatch,
    required this.enabled,
  });

  String get dimensionLabel => '${_fmt(lengthIn)}x${_fmt(widthIn)}x${_fmt(heightIn)} in';

  StandardSizePreset copyWith({
    String? id,
    String? name,
    double? lengthIn,
    double? widthIn,
    double? heightIn,
    int? defaultPly,
    PaperType? defaultPaper,
    bool? fastDispatch,
    bool? enabled,
  }) {
    return StandardSizePreset(
      id: id ?? this.id,
      name: name ?? this.name,
      lengthIn: lengthIn ?? this.lengthIn,
      widthIn: widthIn ?? this.widthIn,
      heightIn: heightIn ?? this.heightIn,
      defaultPly: defaultPly ?? this.defaultPly,
      defaultPaper: defaultPaper ?? this.defaultPaper,
      fastDispatch: fastDispatch ?? this.fastDispatch,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'lengthIn': lengthIn,
        'widthIn': widthIn,
        'heightIn': heightIn,
        'defaultPly': defaultPly,
        'defaultPaper': defaultPaper.name,
        'fastDispatch': fastDispatch,
        'enabled': enabled,
      };

  factory StandardSizePreset.fromJson(Map<String, dynamic> json) {
    return StandardSizePreset(
      id: json['id'] as String? ?? 'preset',
      name: json['name'] as String? ?? 'Standard size',
      lengthIn: (json['lengthIn'] as num?)?.toDouble() ?? 0,
      widthIn: (json['widthIn'] as num?)?.toDouble() ?? 0,
      heightIn: (json['heightIn'] as num?)?.toDouble() ?? 0,
      defaultPly: (json['defaultPly'] as num?)?.toInt() ?? 3,
      defaultPaper: PaperTypeX.fromLegacyName(json['defaultPaper'] as String?),
      fastDispatch: json['fastDispatch'] as bool? ?? true,
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}

String _fmt(double v) {
  final s = v.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
  return s;
}
