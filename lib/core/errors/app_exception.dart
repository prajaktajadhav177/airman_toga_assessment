class AppException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  const AppException({
    required this.message,
    this.code,
    this.statusCode,
  });

  @override
  String toString() => 'AppException: $message (code: $code, status: $statusCode)';
}

class NetworkException extends AppException {
  const NetworkException({required super.message, super.statusCode});
}

class AuthException extends AppException {
  const AuthException({required super.message}) : super(code: 'AUTH_ERROR');
}

class StorageException extends AppException {
  const StorageException({required super.message}) : super(code: 'STORAGE_ERROR');
}

class SyncException extends AppException {
  const SyncException({required super.message}) : super(code: 'SYNC_ERROR');
}