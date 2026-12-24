import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/loyalty_point_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/date_converter.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';

class LoyaltyPointWidget extends StatelessWidget {
  final LoyaltyPointList? loyaltyPointModel;
  const LoyaltyPointWidget({Key? key, this.loyaltyPointModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String type = loyaltyPointModel!.transactionType!;
    String? reformatType;
    if (type.contains('_')){
      reformatType = type.replaceAll('_', ' ');
    }
    final bool isCredit = loyaltyPointModel!.credit! > 0;
    final Color statusColor = isCredit ? AppColors.success : AppColors.error;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Dimensions.homePagePadding, vertical: Dimensions.paddingSizeExtraSmall),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: appCardDecoration(context),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: statusColor.withValues(alpha: .12), shape: BoxShape.circle),
          child: Icon(Icons.stars_rounded, color: statusColor, size: 20),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Text('${isCredit ? loyaltyPointModel!.credit: loyaltyPointModel!.debit}',
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary(context)),
              ),
              Text(' points',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary(context)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text('$reformatType',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary(context)),
          ),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(Dimensions.radiusPill),
            ),
            child: Text(isCredit ? 'Credit': 'Debit',
              style: AppTextStyles.labelMedium.copyWith(color: statusColor),
            ),
          ),
          const SizedBox(height: 4),
          Text(DateConverter.localDateToIsoStringAMPM(DateTime.parse(loyaltyPointModel!.createdAt!)),
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted(context)),),
        ]),
      ]),
    );
  }
}
