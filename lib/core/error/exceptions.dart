/// Thrown by data sources; repositories convert these into [Failure]s.
class AppException implements Exception {
  AppException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppException($statusCode): $message';
}
