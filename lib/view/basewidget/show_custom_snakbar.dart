import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:fluttertoast/fluttertoast.dart';

String _sanitizeSnackMessage(String? raw, bool isError) {
  final text = (raw ?? '').trim();
  if (text.isEmpty || ApiErrorHandler.looksLikeHtml(text)) {
    return isError ? 'Something went wrong. Please try again.' : '';
  }
  return text;
}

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
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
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
  final safeMessage = _sanitizeSnackMessage(message, isError);
  if (safeMessage.isEmpty) return;
  if (isToaster) {
    Fluttertoast.showToast(
        msg: safeMessage,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        textColor: Colors.white,
        fontSize: 15.0);
  } else {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(_buildSnackBar(safeMessage, isError));
  }
}

void showCustomSnackBarTop(String? message, BuildContext context,
    {bool isError = true, bool isToaster = false}) {
  final safeMessage = _sanitizeSnackMessage(message, isError);
  if (safeMessage.isEmpty) return;
  if (isToaster) {
    Fluttertoast.showToast(
        msg: safeMessage,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 1,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        textColor: Colors.white,
        fontSize: 15.0);
  } else {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(_buildSnackBar(safeMessage, isError));
  }
}
