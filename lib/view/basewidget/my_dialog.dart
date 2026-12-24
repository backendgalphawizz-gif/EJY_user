import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';

class MyDialog extends StatelessWidget {
  final bool isFailed;
  final double rotateAngle;
  final IconData icon;
  final String? title;
  final String? description;
  const MyDialog({Key? key, this.isFailed = false, this.rotateAngle = 0, required this.icon, required this.title, required this.description}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color accent = isFailed ? AppColors.error : AppColors.success;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeLarge,
          Dimensions.paddingSizeExtraLarge,
          Dimensions.paddingSizeLarge,
          Dimensions.paddingSizeLarge,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            height: 72,
            width: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Transform.rotate(
              angle: rotateAngle,
              child: Icon(icon, size: 36, color: accent),
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          Text(
            title!,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(color: AppColors.textPrimary(context)),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(
            description!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary(context)),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          CustomButton(buttonText: getTranslated('ok', context), onTap: () => Navigator.pop(context)),
        ]),
      ),
    );
  }
}
