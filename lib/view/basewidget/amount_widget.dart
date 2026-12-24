import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class AmountWidget extends StatelessWidget {
  final String? title;
  final String amount;

  const AmountWidget({Key? key, required this.title, required this.amount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(
          child: Text(title!,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary(context))),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Text(amount,
            style: AppTextStyles.titleSmall
                .copyWith(color: AppColors.textPrimary(context))),
      ]),
    );
  }
}
