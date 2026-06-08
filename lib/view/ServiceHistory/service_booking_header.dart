import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart';
import 'package:intl/intl.dart';

/// Highlighted booking ID (left) and date dd/MM/yy (right) for service list & detail.
class ServiceBookingHeader extends StatelessWidget {
  static const Color _primary = AppColors.brandPrimary;
  static const Color _textMuted = Color(0xFF6B7280);
  final String bookingId;
  final String date;
  final bool compact;

  const ServiceBookingHeader({
    Key? key,
    required this.bookingId,
    required this.date,
    this.compact = false,
  }) : super(key: key);

  static String formatDateDdMmYy(ServiceHistoryData? item) {
    final raw = item?.bookingDatetime?.trim();
    if (raw != null && raw.isNotEmpty) {
      try {
        return DateFormat('dd/MM/yy').format(DateTime.parse(raw));
      } catch (_) {
        try {
          return DateFormat('dd/MM/yy')
              .format(DateFormat('yyyy-MM-dd').parse(raw));
        } catch (_) {
          return raw;
        }
      }
    }
    final created = item?.createdAt;
    if (created != null) {
      return DateFormat('dd/MM/yy').format(created);
    }
    return '—';
  }

  static String bookingIdLabel(ServiceHistoryData? item) {
    final id = item?.bookingId?.trim();
    if (id != null && id.isNotEmpty) return id;
    return '—';
  }

  /// Converts API time strings (e.g. `18:33:00`) to 12-hour AM/PM.
  static String formatTime12h(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final t = raw.trim();
    try {
      if (t.contains('T') || RegExp(r'\d{4}-\d{2}-\d{2}').hasMatch(t)) {
        return DateFormat('hh:mm a').format(DateTime.parse(t).toLocal());
      }
      final parts = t.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        return DateFormat('hh:mm a')
            .format(DateTime(2000, 1, 1, hour, minute));
      }
    } catch (_) {}
    return t;
  }

  /// My Services time slot: `dd/MM/yy, hh:mm AM – hh:mm PM`.
  static String formatBookingTimeSlot(ServiceHistoryData? item) {
    if (item == null) return '';

    final apiSlot = item.timeSlotDisplay?.trim();
    if (apiSlot != null && apiSlot.isNotEmpty) {
      final apiDate = item.bookingDateDisplay?.trim();
      if (apiDate != null && apiDate.isNotEmpty) {
        return '$apiDate, $apiSlot';
      }
      return apiSlot;
    }

    final start = formatTime12h(item.bookingTime);
    final end = formatTime12h(item.toTime);

    String timePart;
    if (start.isNotEmpty && end.isNotEmpty) {
      timePart = '$start – $end';
    } else if (start.isNotEmpty) {
      timePart = start;
    } else if (end.isNotEmpty) {
      timePart = end;
    } else {
      final raw = item.bookingDatetime?.trim();
      if (raw != null && raw.isNotEmpty) {
        try {
          final dt = DateTime.parse(raw).toLocal();
          return DateFormat('dd/MM/yy, hh:mm a').format(dt);
        } catch (_) {}
      }
      return '';
    }

    final date = formatDateDdMmYy(item);
    if (date == '—') return timePart;
    return '$date, $timePart';
  }

  factory ServiceBookingHeader.fromData(ServiceHistoryData? item,
      {bool compact = false}) {
    return ServiceBookingHeader(
      bookingId: bookingIdLabel(item),
      date: formatDateDdMmYy(item),
      compact: compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _primary.withOpacity(0.14),
            _primary.withOpacity(0.06),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: compact
            ? const BorderRadius.vertical(top: Radius.circular(16))
            : BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.confirmation_number_rounded,
              size: 20,
              color: _primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Booking ID',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: _textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  bookingId,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: _primary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Date',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: _textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                date,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: _primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
