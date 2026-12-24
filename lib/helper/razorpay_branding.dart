import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

/// Shared Razorpay checkout options (key, branding, customer details).
class RazorpayBranding {
  static const String merchantName = 'EJY Tent';
  static const String description = 'EJY Tent';
  static const String themeColor = '#E53935';

  /// Used only until the server sends its own key.
  static const String _fallbackKey = 'rzp_test_LCkZbZ1I6bhewi';

  /// Must be the account the server verifies payments with, so it comes from config.
  static String get key {
    final context = Get.context;
    final serverKey = context == null
        ? null
        : Provider.of<SplashProvider>(context, listen: false)
            .configModel
            ?.razorpayKey
            ?.trim();
    return serverKey != null && serverKey.isNotEmpty ? serverKey : _fallbackKey;
  }

  static int toPaise(double rupees) => (rupees * 100).round();

  static Map<String, String> _prefill() {
    final context = Get.context;
    if (context == null) return const {};
    final user =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel;
    final phone = user?.phone?.trim() ?? '';
    final email = user?.email?.trim() ?? '';
    return {
      if (phone.isNotEmpty) 'contact': phone,
      if (email.isNotEmpty) 'email': email,
    };
  }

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
      'key': key,
      'prefill': _prefill(),
      'name': merchantName,
      'description': description,
      'currency': 'INR',
      'theme': {'color': themeColor},
      if (image != null) 'image': image,
    };
  }
}
