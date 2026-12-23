import 'dart:convert';

import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BookingActionResult {
  final bool ok;
  final String message;

  const BookingActionResult({required this.ok, required this.message});
}

class BookingStatusHelper {
  BookingStatusHelper._();

  static ServiceHistoryData? find(
    List<ServiceHistoryData> list,
    String bookingId,
  ) {
    final id = bookingId.trim();
    if (id.isEmpty) return null;
    for (final item in list) {
      if (item.bookingId == id || item.id?.toString() == id) return item;
    }
    return null;
  }

  /// POST reschedule_booking. status 1 = reschedule, 0 = cancel.
  static Future<BookingActionResult> updateStatus({
    required String bookingId,
    required String status,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.token) ?? '';
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v1/customer/booking/reschedule_booking',
        ),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['booking_id'] = bookingId;
      request.fields['status'] = status;

      final response = await request.send();
      final body = await response.stream.bytesToString();
      Map<String, dynamic>? json;
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map) {
          json = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}

      final message = json?['message']?.toString().trim() ?? '';
      final ok = response.statusCode == 200 && _isOk(json?['status']);
      if (ok) {
        return BookingActionResult(
          ok: true,
          message: message.isEmpty ? 'Booking updated' : message,
        );
      }
      return BookingActionResult(
        ok: false,
        message: message.isEmpty ? 'Could not update this booking' : message,
      );
    } catch (_) {
      return const BookingActionResult(
        ok: false,
        message: 'Could not update this booking',
      );
    }
  }

  static bool _isOk(dynamic status) {
    return status == true || status == 1 || status == '1' || status == 'true';
  }
}
