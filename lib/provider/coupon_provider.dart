import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/coupon_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/repository/coupon_repo.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';

class CouponProvider extends ChangeNotifier {
  final CouponRepo? couponRepo;
  CouponProvider({required this.couponRepo});

  CouponModel? _coupon;
  double? _discount;
  bool _isLoading = false;
  CouponModel? get coupon => _coupon;
  double? get discount => _discount;
  bool get isLoading => _isLoading;
  String _couponCode = '';
  String get couponCode => _couponCode;

  List<Map<String, dynamic>> _couponList = [];
  List<Map<String, dynamic>> get couponList => _couponList;
  bool _isListLoading = false;
  bool get isListLoading => _isListLoading;

  Future<void> fetchCouponList() async {
    _isListLoading = true;
    notifyListeners();
    final ApiResponse apiResponse = await couponRepo!.getCouponList();
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      final data = apiResponse.response!.data;
      if (data is Map && data['coupons'] != null) {
        _couponList = List<Map<String, dynamic>>.from(data['coupons']);
      }
    }
    _isListLoading = false;
    notifyListeners();
  }

  Future<void> initCoupon(BuildContext context, String coupon, double order) async {
    _isLoading = true;
    _discount = 0;
    notifyListeners();
    ApiResponse apiResponse = await couponRepo!.getCoupon(coupon, order);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _isLoading = false;
      final Map map = apiResponse.response!.data;
      final String apiMessage = map['message']?.toString() ?? '';
      if (map['coupon_discount'] != null) {
        _couponCode = coupon;
        _discount = double.tryParse(map['coupon_discount'].toString()) ?? 0;
        if (context.mounted) {
          showCustomSnackBar(apiMessage, context, isError: false);
        }
      } else {
        _discount = 0;
        if (context.mounted) {
          showCustomSnackBar(
            apiMessage.isNotEmpty ? apiMessage : 'Failed to apply coupon',
            context,
            isToaster: true,
          );
        }
      }
    } else {
      _isLoading = false;
      if (context.mounted) {
        showCustomSnackBar(
          apiResponse.error?.toString() ?? 'Failed to apply coupon',
          context,
          isToaster: true,
        );
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  void removePrevCouponData() {
    _coupon = null;
    _isLoading = false;
    _discount = null;
    _coupon = null;
  }
}
