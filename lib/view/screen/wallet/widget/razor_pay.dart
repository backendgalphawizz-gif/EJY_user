import 'package:flutter/foundation.dart';
import 'package:flutter_sixvalley_ecommerce/helper/razorpay_branding.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// One Razorpay checkout. [onResult] gets the payment id, or null when nothing was paid.
class RazorPayHelper {
  final double amount;
  final ValueChanged<String?> onResult;
  final Razorpay _razorpay = Razorpay();
  bool _finished = false;

  RazorPayHelper(this.amount, this.onResult);

  Future<void> init() async {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS,
        (PaymentSuccessResponse response) => _finish(response.paymentId));
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR,
        (PaymentFailureResponse response) => _finish(null));
    // External wallets (Paytm etc.) give no Razorpay payment id, so they can't be
    // verified by the server and are not offered.
    final options = <String, dynamic>{
      ...await RazorpayBranding.options(),
      'amount': RazorpayBranding.toPaise(amount),
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay open failed: $e');
      _finish(null);
    }
  }

  void _finish(String? paymentId) {
    if (_finished) return;
    _finished = true;
    _razorpay.clear();
    onResult(paymentId);
  }
}
