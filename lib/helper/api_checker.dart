import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/error_response.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/auth_screen.dart';
import 'package:provider/provider.dart';

class ApiChecker {
  static void checkApi(ApiResponse apiResponse) {
    if (_isUnauthorized(apiResponse)) {
      final context = Get.context;
      if (context == null) return;
      Provider.of<ProfileProvider>(context, listen: false).clearHomeAddress();
      Provider.of<ProfileProvider>(context, listen: false)
          .clearSelectedHomeLocation();
      Provider.of<ProfileProvider>(context, listen: false).clearOfficeAddress();
      Provider.of<AuthProvider>(context, listen: false).clearSharedData();
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthScreen()),
          (route) => false);
    }
  }

  static bool _isUnauthorized(ApiResponse apiResponse) {
    final status = apiResponse.response?.statusCode;
    if (status == 401) return true;

    final error = apiResponse.error;
    if (error == null) return false;

    if (error is String) {
      return error.toLowerCase().contains('unauthorized');
    }

    if (error is ErrorResponse) {
      final errors = error.errors;
      if (errors == null || errors.isEmpty) return false;
      final message = (errors.first.message ?? '').toLowerCase();
      return message.contains('unauthorized');
    }

    return error.toString().toLowerCase().contains('unauthorized');
  }
}
