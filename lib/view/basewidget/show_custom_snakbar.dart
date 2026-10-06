import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:fluttertoast/fluttertoast.dart';

SnackBar _buildSnackBar(String message, bool isError) {
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    backgroundColor: isError ? AppColors.error : AppColors.success,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
    ),
    content: Row(
      children: [
        Icon(
          isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontFamily: 'Ubuntu',
              color: Colors.white,
              fontSize: Dimensions.fontSizeDefault,
            ),
          ),
        ),
      ],
    ),
  );
}

void showCustomSnackBar(String? message, BuildContext context,
    {bool isError = true, bool isToaster = false}) {
  if (isToaster) {
    Fluttertoast.showToast(
        msg: message!,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        textColor: Colors.white,
        fontSize: 15.0);
  } else {
    ScaffoldMessenger.of(context)
        .showSnackBar(_buildSnackBar(message ?? '', isError));
  }
}

void showCustomSnackBarTop(String? message, BuildContext context,
    {bool isError = true, bool isToaster = false}) {
  if (isToaster) {
    Fluttertoast.showToast(
        msg: message!,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 1,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        textColor: Colors.white,
        fontSize: 15.0);
  } else {
    ScaffoldMessenger.of(context)
        .showSnackBar(_buildSnackBar(message!, isError));
  }
}
