import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/error_response.dart';

class ApiErrorHandler {
  static bool looksLikeHtml(String text) {
    final lower = text.trimLeft().toLowerCase();
    return lower.startsWith('<!doctype') ||
        lower.startsWith('<html') ||
        lower.startsWith('<head') ||
        lower.contains('<html') ||
        lower.contains('<head>') ||
        lower.contains('<body') ||
        lower.contains('<title>');
  }

  static String formatRateLimitMessage(Response? response) {
    final retryAfterRaw = response?.headers.value('retry-after')?.trim();
    final seconds = retryAfterRaw != null ? int.tryParse(retryAfterRaw) : null;
    if (seconds != null && seconds > 0) {
      if (seconds >= 60) {
        final minutes = (seconds / 60).ceil();
        return 'Too many attempts. Please wait $minutes ${minutes == 1 ? 'minute' : 'minutes'} and try again.';
      }
      return 'Too many attempts. Please wait $seconds ${seconds == 1 ? 'second' : 'seconds'} and try again.';
    }
    return 'Too many attempts. Please wait a moment and try again.';
  }

  static String? _extractFromMap(Map data) {
    final message = data['message']?.toString() ?? data['error']?.toString();
    if (message != null &&
        message.trim().isNotEmpty &&
        !looksLikeHtml(message)) {
      return message.trim();
    }
    return null;
  }

  static String? _extractResponseMessage(Response? response) {
    if (response == null) return null;
    final contentType =
        response.headers.value('content-type')?.toLowerCase() ?? '';
    final data = response.data;
    if (data == null) return null;

    if (data is String) {
      final text = data.trim();
      if (text.isEmpty) return null;
      if (contentType.contains('text/html') || looksLikeHtml(text)) {
        return null;
      }
      if (text.startsWith('{') && text.endsWith('}')) {
        try {
          final decoded = jsonDecode(text);
          if (decoded is Map) {
            return _extractFromMap(decoded);
          }
        } catch (_) {}
      }
      return text;
    }

    if (data is Map) {
      return _extractFromMap(data);
    }
    return null;
  }

  static dynamic getMessage(error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        if (error is DioException) {
          switch (error.type) {
            case DioExceptionType.cancel:
              errorDescription = "Request to API server was cancelled";
              break;
            case DioExceptionType.connectionTimeout:
              errorDescription = "Connection timeout with API server";
              break;
            case DioExceptionType.unknown:
              errorDescription =
              "Connection to API server failed due to internet connection";
              break;
            case DioExceptionType.receiveTimeout:
              errorDescription =
              "Receive timeout in connection with API server";
              break;
            case DioExceptionType.badResponse:
              final response = error.response;
              final statusCode = response?.statusCode;
              if (statusCode == 429) {
                errorDescription = formatRateLimitMessage(response);
                break;
              }

              final bodyMessage = _extractResponseMessage(response);
              if (bodyMessage != null && bodyMessage.isNotEmpty) {
                errorDescription = bodyMessage;
                break;
              }

              switch (statusCode) {
                case 404:
                  errorDescription = 'Requested resource was not found.';
                  break;
                case 500:
                case 502:
                case 503:
                case 504:
                  errorDescription =
                      'Server is temporarily unavailable. Please try again later.';
                  break;
                default:
                  dynamic data = response?.data;
                  if (data is String &&
                      !looksLikeHtml(data) &&
                      data.trim().startsWith('{')) {
                    try {
                      data = jsonDecode(data);
                    } catch (_) {}
                  }
                  if (data is Map) {
                    try {
                      final errorResponse = ErrorResponse.fromJson(
                        Map<String, dynamic>.from(data),
                      );
                      if (errorResponse.errors != null &&
                          errorResponse.errors!.isNotEmpty) {
                        errorDescription = errorResponse;
                      } else {
                        errorDescription =
                            'Failed to load data - status code: $statusCode';
                      }
                    } catch (_) {
                      errorDescription =
                          'Failed to load data - status code: $statusCode';
                    }
                  } else {
                    errorDescription =
                        'Failed to load data - status code: $statusCode';
                  }
              }
              break;
            case DioExceptionType.sendTimeout:
              errorDescription = "Send timeout with server";
              break;
            case DioExceptionType.badCertificate:
              errorDescription = "bad certificate";
              break;
            case DioExceptionType.connectionError:
              errorDescription = "connection error";
              break;
          }
        } else {
          errorDescription = "Unexpected error occured";
        }
      } on FormatException catch (e) {
        errorDescription = e.toString();
      }
    } else {
      errorDescription = "is not a subtype of exception";
    }
    return errorDescription;
  }
}
