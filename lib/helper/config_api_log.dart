import 'package:flutter/foundation.dart';

/// Debug logs for config API — privacy policy, terms, about us, FAQ, etc.
class ConfigApiLog {
  static void request({
    required String step,
    required String method,
    required String url,
    Map<String, dynamic>? queryParams,
  }) {
    if (!kDebugMode) return;
    debugPrint('');
    debugPrint('╔══════════════════════════════════════════════════════════');
    debugPrint('║ CONFIG / POLICY API — $step');
    debugPrint('╠══════════════════════════════════════════════════════════');
    debugPrint('║ METHOD : $method');
    debugPrint('║ URL    : $url');
    if (queryParams == null || queryParams.isEmpty) {
      debugPrint('║ PARAMS : (none — GET request)');
    } else {
      debugPrint('║ PARAMS :');
      queryParams.forEach((key, value) {
        debugPrint('║   $key = $value');
      });
    }
    debugPrint('╠══════════════════════════════════════════════════════════');
    debugPrint('║ Postman: $method → paste URL above');
    debugPrint('╚══════════════════════════════════════════════════════════');
  }

  static void response({
    required String step,
    required int statusCode,
    String? bodyPreview,
  }) {
    if (!kDebugMode) return;
    debugPrint('');
    debugPrint('┌── CONFIG API RESPONSE — $step');
    debugPrint('│ STATUS : $statusCode');
    if (bodyPreview != null && bodyPreview.isNotEmpty) {
      final preview = bodyPreview.length > 800
          ? '${bodyPreview.substring(0, 800)}... (truncated)'
          : bodyPreview;
      debugPrint('│ BODY   : $preview');
    }
    debugPrint('└──────────────────────────────────────────');
    debugPrint('');
  }

  /// Logs JSON keys used for Privacy Policy, Terms, About Us, FAQ, policies.
  static void logDynamicContentFields(dynamic data) {
    if (!kDebugMode || data is! Map) return;

    debugPrint('');
    debugPrint('┌── CONFIG — Dynamic content fields (from API response)');
    _logField('privacy_policy', data['privacy_policy']);
    _logField('terms_&_conditions', data['terms_&_conditions']);
    _logField('about_us', data['about_us']);
    _logFaq(data['faq']);
    _logPolicyObject('refund_policy', data['refund_policy']);
    _logPolicyObject('return_policy', data['return_policy']);
    _logPolicyObject('cancellation_policy', data['cancellation_policy']);
    if (data['static_urls'] is Map) {
      final staticUrls = data['static_urls'] as Map;
      debugPrint('│ static_urls.contact_us = ${staticUrls['contact_us']}');
    }
    debugPrint('└──────────────────────────────────────────');
    debugPrint('');
  }

  static void logScreenContent({
    required String screenTitle,
    required String configKey,
    String? contentPreview,
  }) {
    if (!kDebugMode) return;
    debugPrint('');
    debugPrint('┌── OPEN POLICY SCREEN');
    debugPrint('│ SCREEN     : $screenTitle');
    debugPrint('│ CONFIG KEY : $configKey');
    debugPrint('│ SOURCE API : GET /api/v1/config (field above)');
    if (contentPreview != null) {
      final len = contentPreview.length;
      final preview = contentPreview.length > 200
          ? '${contentPreview.substring(0, 200)}...'
          : contentPreview;
      debugPrint('│ CONTENT    : length=$len | preview=$preview');
    }
    debugPrint('└──────────────────────────────────────────');
    debugPrint('');
  }

  static void _logField(String key, dynamic value) {
    if (value == null) {
      debugPrint('│ $key = (null)');
      return;
    }
    final text = value.toString();
    debugPrint('│ $key = length:${text.length} chars');
  }

  static void _logFaq(dynamic faq) {
    if (faq is List) {
      debugPrint('│ faq = ${faq.length} items');
      for (var i = 0; i < faq.length && i < 3; i++) {
        if (faq[i] is Map) {
          final q = faq[i]['question'];
          debugPrint('│   [$i] question: $q');
        }
      }
      if (faq.length > 3) debugPrint('│   ...');
    } else {
      debugPrint('│ faq = $faq');
    }
  }

  static void _logPolicyObject(String key, dynamic value) {
    if (value is Map) {
      debugPrint('│ $key.status = ${value['status']}');
      final content = value['content']?.toString() ?? '';
      debugPrint('│ $key.content = length:${content.length} chars');
    } else {
      debugPrint('│ $key = $value');
    }
  }
}
