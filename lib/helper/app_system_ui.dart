import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';

class AppSystemUi {
  AppSystemUi._();

  static const SystemUiOverlayStyle brand = SystemUiOverlayStyle(
    statusBarColor: AppColors.brandPrimary,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.brandPrimary,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: AppColors.brandPrimary,
    systemNavigationBarContrastEnforced: false,
  );

  static SystemUiOverlayStyle overlay([Color? primary]) {
    if (primary == null || primary == AppColors.brandPrimary) {
      return brand;
    }
    return SystemUiOverlayStyle(
      statusBarColor: primary,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: primary,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: primary,
      systemNavigationBarContrastEnforced: false,
    );
  }
}
