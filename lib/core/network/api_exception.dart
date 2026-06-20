import 'package:dio/dio.dart';

/// Tarmoq chaqiruvlari uchun yagona xato turi.
/// Repositorylar Dio xatolarini shu klassga aylantiradi va shunda UI
/// qatlami foydalanuvchiga tushunarli xabar ko'rsatadi.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';

  /// Dio xatosini moslashtirilgan ApiException ga aylantiradi.
  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutApiException(
          "Server javob bermadi. Internetni tekshiring.",
        );
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final data = e.response?.data;
        final msg = _extractServerMessage(data) ?? "Xato (${code ?? '?'})";
        if (code == 401 || code == 403) {
          return UnauthorizedApiException(msg, code ?? 401);
        }
        if (code != null && code >= 500) {
          return ServerApiException(msg, code);
        }
        return BadResponseApiException(msg, code ?? 0);
      case DioExceptionType.connectionError:
        return const NetworkApiException("Internet aloqasi yo'q");
      case DioExceptionType.cancel:
        return const CancelledApiException("So'rov bekor qilindi");
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return UnknownApiException(e.message ?? "Noma'lum xato");
    }
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final m = data['message'] ?? data['error'] ?? data['detail'];
      if (m is String) return m;
    }
    return null;
  }
}

class TimeoutApiException extends ApiException {
  const TimeoutApiException(super.message);
}

class NetworkApiException extends ApiException {
  const NetworkApiException(super.message);
}

class ServerApiException extends ApiException {
  const ServerApiException(super.message, this.statusCode);
  final int statusCode;
}

class BadResponseApiException extends ApiException {
  const BadResponseApiException(super.message, this.statusCode);
  final int statusCode;
}

class UnauthorizedApiException extends ApiException {
  const UnauthorizedApiException(super.message, this.statusCode);
  final int statusCode;
}

class CancelledApiException extends ApiException {
  const CancelledApiException(super.message);
}

class UnknownApiException extends ApiException {
  const UnknownApiException(super.message);
}
