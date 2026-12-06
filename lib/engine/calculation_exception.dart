/// A user-facing error from input validation. The UI shows [message] directly.
class CalculationException implements Exception {
  final String message;

  const CalculationException(this.message);

  @override
  String toString() => message;
}
