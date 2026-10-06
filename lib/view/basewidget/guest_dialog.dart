import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/auth_screen.dart';

class GuestDialog extends StatelessWidget {
  const GuestDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                color: AppColors.primarySoft(context),
                shape: BoxShape.circle,
              ),
              child: Image.asset(Images.login, height: 56, width: 56),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Text(
              getTranslated('THIS_SECTION_IS_LOCK', context)!,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge.copyWith(color: AppColors.textPrimary(context)),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              getTranslated('GOTO_LOGIN_SCREEN_ANDTRYAGAIN', context)!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary(context)),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Row(children: [
              Expanded(
                child: CustomButton(
                  isOutlined: true,
                  buttonText: getTranslated('CANCEL', context),
                  onTap: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: CustomButton(
                  buttonText: getTranslated('LOGIN', context),
                  onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
