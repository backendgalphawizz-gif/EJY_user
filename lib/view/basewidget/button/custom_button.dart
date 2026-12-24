import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class CustomButton extends StatelessWidget {
  final Function? onTap;
  final String? buttonText;
  final bool isBuy;
  final bool isBorder;
  final Color? backgroundColor;
  final double? radius;
  final bool isLoading;
  final IconData? icon;
  final bool isOutlined;
  final double? height;
  final Color? textColor;

  const CustomButton({
    Key? key,
    this.onTap,
    required this.buttonText,
    this.isBuy = false,
    this.isBorder = false,
    this.backgroundColor,
    this.radius,
    this.isLoading = false,
    this.icon,
    this.isOutlined = false,
    this.height,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color baseColor = backgroundColor ??
        (isBuy ? AppColors.accentOrange : Theme.of(context).primaryColor);
    final Color fillColor = isOutlined ? Colors.transparent : baseColor;
    final Color foreground =
        textColor ?? (isOutlined ? baseColor : Colors.white);
    final BorderRadius borderRadius = BorderRadius.circular(radius ??
        (isBorder ? Dimensions.radiusSmall : Dimensions.radiusDefault));

    return Material(
      color: fillColor,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: isLoading ? null : onTap as void Function()?,
        borderRadius: borderRadius,
        child: Container(
          height: height ?? Dimensions.buttonHeight,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: isOutlined ? Border.all(color: baseColor, width: 1.3) : null,
          ),
          child: isLoading
              ? SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(foreground),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: foreground),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                    ],
                    Flexible(
                      child: Text(
                        buttonText ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: titilliumSemiBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: foreground,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
