sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'Нет подключения к интернету']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Требуется авторизация (401)']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Ресурс не найден (404)']);
}

final class ClientException extends ApiException {
  const ClientException(this.statusCode, [String? message])
      : super(message ?? 'Ошибка запроса ($statusCode)');
  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode, [String? message])
      : super(message ?? 'Ошибка сервера ($statusCode)');
  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}