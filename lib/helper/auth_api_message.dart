import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/error_response.dart';

/// Parses dynamic auth API bodies — e.g. `{"message": "User not found"}`.
class AuthApiMessage {
  static String? fromMap(dynamic data) {
    if (data is! Map) return null;
    final message = data['message'];
    if (message != null &&
        message.toString().trim().isNotEmpty &&
        !ApiErrorHandler.looksLikeHtml(message.toString())) {
      return message.toString().trim();
    }
    final error = data['error'];
    if (error != null &&
        error.toString().trim().isNotEmpty &&
        !ApiErrorHandler.looksLikeHtml(error.toString())) {
      return error.toString().trim();
    }
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is Map && first['message'] != null) {
        final msg = first['message'].toString().trim();
        if (msg.isNotEmpty && !ApiErrorHandler.looksLikeHtml(msg)) {
          return msg;
        }
      }
      if (first is String &&
          first.trim().isNotEmpty &&
          !ApiErrorHandler.looksLikeHtml(first)) {
        return first.trim();
      }
    }
    return null;
  }

  static String fromError(dynamic error) {
    if (error == null) return 'Something went wrong';
    if (error is String) {
      final text = error.trim();
      if (text.isEmpty || ApiErrorHandler.looksLikeHtml(text)) {
        return 'Something went wrong';
      }
      return text;
    }
    if (error is DioException) {
      if (error.response?.statusCode == 429) {
        return ApiErrorHandler.formatRateLimitMessage(error.response);
      }
      final fromBody = fromMap(error.response?.data);
      if (fromBody != null) return fromBody;
      final handled = ApiErrorHandler.getMessage(error);
      if (handled is String &&
          handled.trim().isNotEmpty &&
          !ApiErrorHandler.looksLikeHtml(handled)) {
        return handled.trim();
      }
      if (handled is ErrorResponse &&
          handled.errors != null &&
          handled.errors!.isNotEmpty) {
        return handled.errors!.first.message ?? 'Something went wrong';
      }
      return 'Something went wrong';
    }
    if (error is ErrorResponse &&
        error.errors != null &&
        error.errors!.isNotEmpty) {
      return error.errors!.first.message ?? 'Something went wrong';
    }
    final text = error.toString().trim();
    if (text.isEmpty || ApiErrorHandler.looksLikeHtml(text)) {
      return 'Something went wrong';
    }
    return text;
  }

  /// 4-digit OTP from check-phone / resend response.
  static String? extractOtp(dynamic data) {
    if (data is! Map) return null;
    final raw = data['otp'];
    if (raw == null) return null;
    final digits = raw.toString().replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    if (digits.length <= 4) return digits.padLeft(4, '0');
    return null;
  }

  static bool _isExplicitFailure(Map data) {
    final status = data['status'];
    if (status == false || status == 0 || status == '0') return true;
    final msg = fromMap(data)?.toLowerCase() ?? '';
    return msg.contains('not found') ||
        msg.contains('not registered') ||
        msg.contains('failed') ||
        msg.contains('invalid') ||
        msg.contains('error') ||
        msg.contains('too many') ||
        (msg.contains('wait') && msg.contains('resend'));
  }

  /// check-phone / resend success.
  static bool isSendOtpSuccess(dynamic data) {
    if (data is! Map) return false;
    if (_isExplicitFailure(data)) return false;

    final status = data['status'];
    if (status == true || status == 1 || status == '1') return true;

    final msg = fromMap(data)?.toLowerCase() ?? '';
    if (msg.contains('success') ||
        msg.contains('sent') ||
        msg.contains('resent')) {
      return true;
    }

    final otp = data['otp'];
    return otp != null && otp.toString().trim().isNotEmpty;
  }

  /// verify-phone / login success.
  static bool isVerifySuccess(dynamic data) {
    if (data is! Map) return false;
    if (_isExplicitFailure(data)) return false;

    final msg = fromMap(data)?.toLowerCase() ?? '';
    if (msg.contains('invalid') ||
        msg.contains('wrong') ||
        msg.contains('incorrect') ||
        msg.contains('mismatch') ||
        msg.contains('not match') ||
        msg.contains('expir')) {
      return false;
    }

    final token = data['token']?.toString().trim();
    if (token != null && token.isNotEmpty) return true;

    return msg.contains('verified') ||
        (msg.contains('success') && !msg.contains('send'));
  }
}
