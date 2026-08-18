enum ApiErrorKind { network, timeout, server, auth, validation, notFound, unknown }

/// Единая ошибка API. `code` — значение поля `error` из тела ответа сайта
/// (например `email_exists`, `cart_empty`), `status` — HTTP-код.
class ApiException implements Exception {
  const ApiException(
    this.kind, {
    this.status,
    this.code,
    this.message,
  });

  final ApiErrorKind kind;
  final int? status;
  final String? code;
  final String? message;

  bool get isOffline => kind == ApiErrorKind.network || kind == ApiErrorKind.timeout;

  /// Человекочитаемое сообщение (RU) для UI.
  String get userMessage {
    switch (kind) {
      case ApiErrorKind.network:
        return 'Нет соединения с интернетом';
      case ApiErrorKind.timeout:
        return 'Сервер долго не отвечает. Попробуйте ещё раз';
      case ApiErrorKind.auth:
        return 'Нужно войти в аккаунт';
      case ApiErrorKind.notFound:
        return 'Не найдено';
      case ApiErrorKind.validation:
        return message ?? 'Проверьте введённые данные';
      case ApiErrorKind.server:
        return 'Ошибка сервера. Попробуйте позже';
      case ApiErrorKind.unknown:
        return message ?? 'Что-то пошло не так';
    }
  }

  @override
  String toString() => 'ApiException($kind, status: $status, code: $code, message: $message)';
}
