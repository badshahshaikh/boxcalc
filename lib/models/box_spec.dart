import 'enums.dart';

/// The user's requirement, captured by the Universal Box form.
/// Dimensions keep the unit the user typed; the engine converts them.
class BoxSpec {
  final double length;
  final double width;
  final double height;
  final DimensionUnit unit;
  final BoardGrade grade;
  final BoxColor color;
  final CartonShape shape;
  final Quality quality;
  final String city;
  final int quantity;
  final PrintMethod printMethod;
  final int printColours;
  final PrintCoverage printCoverage;
  final int printFaces;

  const BoxSpec({
    required this.length,
    required this.width,
    required this.height,
    required this.unit,
    required this.grade,
    required this.color,
    required this.shape,
    required this.quality,
    required this.city,
    required this.quantity,
    this.printMethod = PrintMethod.none,
    this.printColours = 1,
    this.printCoverage = PrintCoverage.medium,
    this.printFaces = 1,
  });

  BoxSpec copyWith({
    double? length,
    double? width,
    double? height,
    DimensionUnit? unit,
    BoardGrade? grade,
    BoxColor? color,
    CartonShape? shape,
    Quality? quality,
    String? city,
    int? quantity,
    PrintMethod? printMethod,
    int? printColours,
    PrintCoverage? printCoverage,
    int? printFaces,
  }) {
    return BoxSpec(
      length: length ?? this.length,
      width: width ?? this.width,
      height: height ?? this.height,
      unit: unit ?? this.unit,
      grade: grade ?? this.grade,
      color: color ?? this.color,
      shape: shape ?? this.shape,
      quality: quality ?? this.quality,
      city: city ?? this.city,
      quantity: quantity ?? this.quantity,
      printMethod: printMethod ?? this.printMethod,
      printColours: printColours ?? this.printColours,
      printCoverage: printCoverage ?? this.printCoverage,
      printFaces: printFaces ?? this.printFaces,
    );
  }
}
