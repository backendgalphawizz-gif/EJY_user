import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/transaction_model.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/helper/date_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';

class TransactionWidget extends StatelessWidget {
  final WalletTransactioList? transactionModel;
  const TransactionWidget({Key? key, this.transactionModel}) : super(key: key);

  static String? _title(String? transactionType) {
    final type = (transactionType ?? '').replaceAll('_', ' ').trim();
    if (type.isEmpty) return null;
    if (type == 'add wallet') return 'Add Money';
    if (type == 'add fund by admin') return 'Added by admin';
    return type[0].toUpperCase() + type.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final String? reformatType = _title(transactionModel!.transactionType);
    final String reference = transactionModel!.reference?.trim() ?? '';
    final DateTime? createdAt =
        DateTime.tryParse(transactionModel!.createdAt ?? '');
    final txnId = transactionModel!.transactionId?.trim();
    final showTxnId = txnId != null && txnId.isNotEmpty;
    final bool isCredit = (transactionModel!.credit ?? 0) > 0;
    final Color statusColor = isCredit ? AppColors.success : AppColors.error;

    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: Dimensions.homePagePadding,
          vertical: Dimensions.paddingSizeExtraSmall),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: appCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCredit
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                color: statusColor,
                size: 20,
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PriceConverter.convertPrice(
                        context,
                        isCredit
                            ? transactionModel!.credit
                            : transactionModel!.debit),
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.textPrimary(context)),
                  ),
                  if (reformatType != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      reformatType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary(context)),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(Dimensions.radiusPill),
                  ),
                  child: Text(
                    isCredit ? 'Credit' : 'Debit',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: statusColor),
                  ),
                ),
                const SizedBox(height: 4),
                if (createdAt != null)
                  Text(
                    DateConverter.localDateToIsoStringAMPM(createdAt),
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textMuted(context)),
                  ),
              ],
            ),
          ]),
          if (reference.isNotEmpty) ...[
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              reference.replaceAll('_', ' '),
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textSecondary(context)),
            ),
          ],
          if (showTxnId) ...[
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              '${getTranslated('transaction_id', context)!}: $txnId',
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textSecondary(context)),
            ),
          ],
        ],
      ),
    );
  }
}
