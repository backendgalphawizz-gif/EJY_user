import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';

/// Shared Razorpay checkout branding (name + app logo).
class RazorpayBranding {
  static const String merchantName = 'EJY Tent';
  static const String description = 'EJY Tent';
  static const String themeColor = '#E53935';

  static Future<String?> logoDataUri() async {
    try {
      final data = await rootBundle.load(Images.logoImage);
      final bytes = data.buffer.asUint8List();
      if (bytes.isEmpty) return null;
      return 'data:image/png;base64,${base64Encode(bytes)}';
    } catch (_) {
      return null;
    }
  }

  /// Fields to merge into Razorpay `open` options.
  static Future<Map<String, dynamic>> options() async {
    final image = await logoDataUri();
    return <String, dynamic>{
      'name': merchantName,
      'description': description,
      'currency': 'INR',
      'theme': {'color': themeColor},
      if (image != null) 'image': image,
    };
  }
}
