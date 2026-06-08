import 'dart:convert';

class ReviewAttachmentHelper {
  ReviewAttachmentHelper._();

  static List<String> parsePaths(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return [];
      if (trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) return parsePaths(decoded);
        } catch (_) {
          return [trimmed];
        }
      }
      return [trimmed];
    }
    return [];
  }
}
