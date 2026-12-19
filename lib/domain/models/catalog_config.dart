
import 'package:decimal/decimal.dart';

import 'money.dart';
import 'ply_option.dart';
import 'standard_size_preset.dart';

class CatalogConfig {
  final List<StandardSizePreset> standardSizes;
  final List<PlyOption> plyOptions;
  final DecimalRateValue printRatePerSide; // INR per printed side
  final DecimalRateValue whitePaperRatePerKg;
  final DecimalRateValue brownPaperRatePerKg;
  final DecimalRateValue gstPercent;
  final bool applyGstToShipping;
  final DecimalRateValue defaultShippingOrPorter;
  final String whatsappNumber; // digits or full international
  final String whatsappDefaultMessage;
  final bool showDemoOnboarding;

  const CatalogConfig({
    required this.standardSizes,
    required this.plyOptions,
    required this.printRatePerSide,
    required this.whitePaperRatePerKg,
    required this.brownPaperRatePerKg,
    required this.gstPercent,
    required this.applyGstToShipping,
    required this.defaultShippingOrPorter,
    required this.whatsappNumber,
    required this.whatsappDefaultMessage,
    required this.showDemoOnboarding,
  });

  CatalogConfig copyWith({
    List<StandardSizePreset>? standardSizes,
    List<PlyOption>? plyOptions,
    DecimalRateValue? printRatePerSide,
    DecimalRateValue? whitePaperRatePerKg,
    DecimalRateValue? brownPaperRatePerKg,
    DecimalRateValue? gstPercent,
    bool? applyGstToShipping,
    DecimalRateValue? defaultShippingOrPorter,
    String? whatsappNumber,
    String? whatsappDefaultMessage,
    bool? showDemoOnboarding,
  }) {
    return CatalogConfig(
      standardSizes: standardSizes ?? this.standardSizes,
      plyOptions: plyOptions ?? this.plyOptions,
      printRatePerSide: printRatePerSide ?? this.printRatePerSide,
      whitePaperRatePerKg: whitePaperRatePerKg ?? this.whitePaperRatePerKg,
      brownPaperRatePerKg: brownPaperRatePerKg ?? this.brownPaperRatePerKg,
      gstPercent: gstPercent ?? this.gstPercent,
      applyGstToShipping: applyGstToShipping ?? this.applyGstToShipping,
      defaultShippingOrPorter: defaultShippingOrPorter ?? this.defaultShippingOrPorter,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      whatsappDefaultMessage: whatsappDefaultMessage ?? this.whatsappDefaultMessage,
      showDemoOnboarding: showDemoOnboarding ?? this.showDemoOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
        'standardSizes': standardSizes.map((e) => e.toJson()).toList(),
        'plyOptions': plyOptions.map((e) => e.toJson()).toList(),
        'printRatePerSide': printRatePerSide.value,
        'whitePaperRatePerKg': whitePaperRatePerKg.value,
        'brownPaperRatePerKg': brownPaperRatePerKg.value,
        'gstPercent': gstPercent.value,
        'applyGstToShipping': applyGstToShipping,
        'defaultShippingOrPorter': defaultShippingOrPorter.value,
        'whatsappNumber': whatsappNumber,
        'whatsappDefaultMessage': whatsappDefaultMessage,
        'showDemoOnboarding': showDemoOnboarding,
      };

  factory CatalogConfig.fromJson(Map<String, dynamic> json) {
    return CatalogConfig(
      standardSizes: ((json['standardSizes'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => StandardSizePreset.fromJson(e.cast<String, dynamic>()))
          .toList(),
      plyOptions: ((json['plyOptions'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => PlyOption.fromJson(e.cast<String, dynamic>()))
          .toList(),
      printRatePerSide: DecimalRateValue(json['printRatePerSide']?.toString() ?? '2.00'),
      whitePaperRatePerKg: DecimalRateValue(json['whitePaperRatePerKg']?.toString() ?? '57'),
      brownPaperRatePerKg: DecimalRateValue(json['brownPaperRatePerKg']?.toString() ?? '36'),
      gstPercent: DecimalRateValue(json['gstPercent']?.toString() ?? '5'),
      applyGstToShipping: json['applyGstToShipping'] as bool? ?? false,
      defaultShippingOrPorter: DecimalRateValue(json['defaultShippingOrPorter']?.toString() ?? '0'),
      whatsappNumber: json['whatsappNumber'] as String? ?? '919999999999',
      whatsappDefaultMessage: json['whatsappDefaultMessage'] as String? ?? 'Hi, I want to order corrugated boxes. Please share details.',
      showDemoOnboarding: json['showDemoOnboarding'] as bool? ?? true,
    );
  }
}

class DecimalRateValue {
  final String value;
  const DecimalRateValue(this.value);
  Decimal toDecimal() => Money.dec(value);
  @override
  String toString() => value;
}
