import 'package:flutter/foundation.dart';

/// Debug-only logs for OTP auth — copy URL + params into Postman.
class AuthApiLog {
  static void request({
    required String step,
    required String method,
    required String url,
    required Map<String, dynamic> params,
    String bodyType = 'JSON',
  }) {
    if (!kDebugMode) return;
    debugPrint('');
    debugPrint('╔══════════════════════════════════════════════════════════');
    debugPrint('║ AUTH OTP API — $step');
    debugPrint('╠══════════════════════════════════════════════════════════');
    debugPrint('║ METHOD : $method');
    debugPrint('║ URL    : $url');
    debugPrint('║ BODY   : $bodyType');
    params.forEach((key, value) {
      debugPrint('║   $key = $value');
    });
    debugPrint('╠══════════════════════════════════════════════════════════');
    debugPrint('║ Postman: $method → paste URL above');
    if (bodyType.toUpperCase().contains('FORM')) {
      debugPrint('║         Body → x-www-form-urlencoded (or form-data)');
    } else {
      debugPrint('║         Body → raw JSON');
      debugPrint('║         {');
      params.forEach((key, value) {
        final v = value is String ? '"$value"' : value;
        debugPrint('║           "$key": $v,');
      });
      debugPrint('║         }');
    }
    debugPrint('╚══════════════════════════════════════════════════════════');
  }

  static void response({
    required String step,
    required int statusCode,
    required String body,
    String? extractedOtp,
  }) {
    if (!kDebugMode) return;
    debugPrint('');
    debugPrint('┌── AUTH OTP RESPONSE — $step');
    debugPrint('│ STATUS : $statusCode');
    debugPrint('│ BODY   : $body');
    if (extractedOtp != null) {
      debugPrint(
          '│ OTP    : ${extractedOtp.isEmpty ? "(not in response)" : extractedOtp}');
    }
    debugPrint('└──────────────────────────────────────────');
    debugPrint('');
  }

  static void error({required String step, required Object error}) {
    if (!kDebugMode) return;
    debugPrint('✖ AUTH OTP ERROR — $step: $error');
  }
}
