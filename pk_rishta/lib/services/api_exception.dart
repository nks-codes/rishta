/// Typed API exception for predictable network and server error presentation.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.isOffline = false,
    this.isTimeout = false,
  });

  final String message;
  final int? statusCode;
  final bool isOffline;
  final bool isTimeout;

  @override
  String toString() => message;
}
