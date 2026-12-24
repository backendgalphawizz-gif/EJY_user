import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/date_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/notification_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/product_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/notification/widget/notification_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class NotificationScreen extends StatelessWidget {
  final bool isBacButtonExist;
  const NotificationScreen({Key? key, this.isBacButtonExist = true}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    Provider.of<NotificationProvider>(context, listen: false).initNotificationList(context);

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body:
      Column(children: [

        CustomAppBar(title: getTranslated('notification', context), isBackButtonExist: isBacButtonExist),

        Expanded(
          child: Consumer<NotificationProvider>(
            builder: (context, notification, child) {
              return notification.notificationList != null ? notification.notificationList!.isNotEmpty ? RefreshIndicator(
                backgroundColor: Theme.of(context).highlightColor,
                onRefresh: () async {
                  await Provider.of<NotificationProvider>(context, listen: false).initNotificationList(context);
                },
                child:
                ListView.builder(
                  itemCount: Provider.of<NotificationProvider>(context).notificationList!.length,
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  itemBuilder: (context, index) {
                    final item = notification.notificationList![index];
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      onTap: () => showDialog(context: context, builder: (context) => NotificationDialog(notificationModel: item)),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                            child: FadeInImage.assetNetwork(
                              placeholder: Images.placeholder, height: 52, width: 52, fit: BoxFit.cover,
                              image: '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.notificationImageUrl}/${item.image}',
                              imageErrorBuilder: (c, o, s) => Container(
                                height: 52, width: 52,
                                color: AppColors.primarySoft(context),
                                child: Icon(Icons.notifications_none_rounded, color: Theme.of(context).primaryColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleSmall.copyWith(color: AppColors.textPrimary(context)),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.schedule_rounded, size: 13, color: AppColors.textMuted(context)),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        DateConverter.localDateToIsoStringAMPM(DateTime.parse(item.createdAt!)),
                                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted(context)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: AppColors.textMuted(context)),
                        ],
                      ),
                    );
                  },
                ),
              ) : const AppEmptyView(icon: Icons.notifications_off_outlined) : const NotificationShimmer();
            },
          ),
        ),

      ]),
    );
  }
}

class NotificationShimmer extends StatelessWidget {
  const NotificationShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final block = shimmerBase(context);
    return ListView.builder(
      itemCount: 10,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      itemBuilder: (context, index) {
        return Container(
          height: 76,
          margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: appCardDecoration(context, showShadow: false),
          child: Shimmer.fromColors(
            baseColor: block,
            highlightColor: shimmerHighlight(context),
            enabled: Provider.of<NotificationProvider>(context).notificationList == null,
            child: Row(
              children: [
                Container(
                  height: 52, width: 52,
                  decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 14, color: block),
                      const SizedBox(height: 8),
                      Container(height: 10, width: 90, color: block),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
