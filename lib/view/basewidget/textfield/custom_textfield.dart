import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

extension EmailValidator on String {
  bool isValidEmail() {
    return RegExp(
            r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$')
        .hasMatch(this);
  }
}

/// Shared input decoration so raw fields can match [CustomTextField].
InputDecoration appInputDecoration(
  BuildContext context, {
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  Color? fillColor,
  BorderRadius? borderRadius,
  bool strongBorder = false,
  EdgeInsetsGeometry? contentPadding,
}) {
  final radius =
      borderRadius ?? BorderRadius.circular(Dimensions.radiusDefault);
  final outlineColor =
      strongBorder ? Theme.of(context).hintColor : AppColors.outline(context);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    hintText: hintText ?? '',
    filled: true,
    fillColor: fillColor ?? Theme.of(context).highlightColor,
    contentPadding: contentPadding ??
        const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16),
    isDense: true,
    counterText: '',
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    hintStyle: titilliumRegular.copyWith(
      color: Theme.of(context).hintColor,
      fontSize: Dimensions.fontSizeDefault,
    ),
    errorMaxLines: 2,
    errorStyle:
        const TextStyle(height: 1.3, fontSize: Dimensions.fontSizeSmall),
    border: border(outlineColor),
    enabledBorder: border(outlineColor),
    disabledBorder: border(AppColors.outline(context).withValues(alpha: 0.6)),
    focusedBorder: border(Theme.of(context).primaryColor, 1.4),
    errorBorder: border(Theme.of(context).colorScheme.error),
    focusedErrorBorder: border(Theme.of(context).colorScheme.error, 1.4),
  );
}

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? textInputType;
  final int? maxLine;
  final FocusNode? focusNode;
  final FocusNode? nextNode;
  final TextInputAction? textInputAction;
  final bool isPhoneNumber;
  final bool isZipCode;
  final int length;
  final bool isReadOnly;
  final bool isValidator;
  final String? validatorMessage;
  final Color? fillColor;
  final TextCapitalization capitalization;
  final bool isBorder;
  final TextAlign? textAlign;
  final bool isEnable;
  final Icon? prefixIcon;
  final int? maxLangth;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const CustomTextField(
      {Key? key,
      this.controller,
      this.hintText,
      this.textInputType,
      this.maxLine,
      this.prefixIcon,
      this.focusNode,
      this.nextNode,
      this.textInputAction,
      this.isPhoneNumber = false,
      this.isZipCode = false,
      this.isValidator = false,
      this.isReadOnly = false,
      this.length = 30,
      this.validatorMessage,
      this.capitalization = TextCapitalization.none,
      this.fillColor,
      this.isBorder = false,
      this.textAlign,
      this.isEnable = true,
      this.maxLangth = null,
      this.errorText,
      this.onChanged})
      : super(key: key);

  @override
  Widget build(context) {
    return SizedBox(
      width: double.infinity,
      child: TextFormField(
        textAlign: textAlign != null
            ? textAlign!
            : isBorder
                ? TextAlign.center
                : TextAlign.start,
        controller: controller,
        readOnly: isReadOnly,
        maxLines: maxLine ?? 1,
        textCapitalization: capitalization,
        maxLength: isPhoneNumber
            ? 10
            : isZipCode
                ? length
                : null,
        focusNode: focusNode,
        keyboardType: textInputType ?? TextInputType.text,
        enabled: isEnable,
        initialValue: null,
        cursorColor: Theme.of(context).primaryColor,
        style: robotoRegular.copyWith(
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
        textInputAction: textInputAction ?? TextInputAction.next,
        onChanged: onChanged,
        onFieldSubmitted: (v) {
          FocusScope.of(context).requestFocus(nextNode);
        },
        inputFormatters: [
          isPhoneNumber
              ? FilteringTextInputFormatter.digitsOnly
              : FilteringTextInputFormatter.singleLineFormatter
        ],
        validator: (input) {
          if (input!.isEmpty) {
            if (isValidator) {
              return validatorMessage ?? "";
            }
          }
          return null;
        },
        decoration: appInputDecoration(
          context,
          hintText: hintText,
          prefixIcon: prefixIcon,
          fillColor: fillColor,
          strongBorder: isBorder,
          borderRadius: isPhoneNumber
              ? const BorderRadius.only(
                  topRight: Radius.circular(Dimensions.radiusDefault),
                  bottomRight: Radius.circular(Dimensions.radiusDefault))
              : null,
        ).copyWith(errorText: errorText, errorMaxLines: 2),
      ),
    );
  }
}
