import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/service_booking_price_helper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_booking_header.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_image_helper.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/amount_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';

/// Shared styling for My Services list & Service Details.
class ServiceHistoryUi {
  ServiceHistoryUi._();

  static const Color primary = AppColors.brandPrimary;
  static const Color pageBg = AppColors.lightBackground;
  static const Color cardBg = Colors.white;
  static const Color textMuted = AppColors.lightTextSecondary;
  static const Color textDark = AppColors.lightTextPrimary;

  static Color pageBgOf(BuildContext context) => AppColors.background(context);
  static Color textMutedOf(BuildContext context) =>
      AppColors.textSecondary(context);
  static Color textDarkOf(BuildContext context) =>
      AppColors.textPrimary(context);

  static BoxDecoration cardDecoration(BuildContext context,
      {double radius = Dimensions.radiusLarge}) {
    return appCardDecoration(context, radius: radius);
  }

  /// Matches admin booking status dropdown: Pending, Confirm, Completed, Cancelled.
  static ServiceStatusInfo statusInfo(int? status) {
    switch (status) {
      case 0:
        return const ServiceStatusInfo(
            'Pending', AppColors.warning, Icons.schedule);
      case 1:
        return const ServiceStatusInfo(
            'Confirm', AppColors.info, Icons.task_alt);
      case 2:
        return const ServiceStatusInfo(
            'Completed', AppColors.success, Icons.check_circle);
      case 3:
      case 4:
        return const ServiceStatusInfo(
            'Cancelled', AppColors.error, Icons.cancel);
      default:
        return const ServiceStatusInfo(
            'Pending', AppColors.warning, Icons.schedule);
    }
  }
}

class ServiceStatusInfo {
  final String label;
  final Color color;
  final IconData icon;
  const ServiceStatusInfo(this.label, this.color, this.icon);
}

class ServiceStatusChip extends StatelessWidget {
  final int? status;
  const ServiceStatusChip({Key? key, required this.status}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final info = ServiceHistoryUi.statusInfo(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: info.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Dimensions.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.icon, size: 14, color: info.color),
          const SizedBox(width: 5),
          Text(
            info.label,
            style: AppTextStyles.labelMedium.copyWith(color: info.color),
          ),
        ],
      ),
    );
  }
}

/// List card for My Services.
class ServiceHistoryListCard extends StatelessWidget {
  final ServiceHistoryData item;
  final VoidCallback onTap;

  const ServiceHistoryListCard({
    Key? key,
    required this.item,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final timeSlot = ServiceBookingHeader.formatBookingTimeSlot(item);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: ServiceHistoryUi.cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServiceBookingHeader.fromData(item, compact: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ServiceNetworkImage.fromService(
                          item.service,
                          directUrl: item.serviceThumbnailFullUrl,
                          width: 56,
                          height: 56,
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.serviceName?.trim().isNotEmpty == true
                                    ? item.serviceName!
                                    : (item.service?.name?.trim().isNotEmpty ==
                                            true
                                        ? item.service!.name!
                                        : 'Service'),
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: ServiceHistoryUi.textDarkOf(context),
                                  height: 1.25,
                                ),
                              ),
                              if (timeSlot.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.schedule_rounded,
                                        size: 13,
                                        color:
                                            AppColors.textMuted(context)),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        timeSlot,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: ServiceHistoryUi.textMutedOf(
                                              context),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: AppColors.outline(context)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusSmall),
                              ),
                              child: const Icon(
                                Icons.payments_outlined,
                                size: 18,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '₹${item.paidAmount ?? 0}',
                              style: AppTextStyles.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                color: ServiceHistoryUi.textDarkOf(context),
                              ),
                            ),
                          ],
                        ),
                        ServiceStatusChip(status: item.status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ServiceHistorySectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const ServiceHistorySectionTitle({
    Key? key,
    required this.title,
    required this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: AppTextStyles.titleMedium.copyWith(
              color: ServiceHistoryUi.textDarkOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceHistoryInfoCard extends StatelessWidget {
  final List<ServiceHistoryInfoRow> rows;
  final Widget? header;

  const ServiceHistoryInfoCard({
    Key? key,
    required this.rows,
    this.header,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: ServiceHistoryUi.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[header!, const SizedBox(height: 14)],
          ...rows.asMap().entries.map((e) {
            final isLast = e.key == rows.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: e.value,
            );
          }),
        ],
      ),
    );
  }
}

class ServiceHistoryInfoRow extends StatelessWidget {
  final IconData icon;
  final String value;
  final int maxLines;

  const ServiceHistoryInfoRow({
    Key? key,
    required this.icon,
    required this.value,
    this.maxLines = 2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primarySoft(context),
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          ),
          child: Icon(icon, size: 18, color: primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              value,
              style: AppTextStyles.bodyLarge.copyWith(
                color: ServiceHistoryUi.textDarkOf(context),
                height: 1.4,
              ),
              maxLines: maxLines,
            ),
          ),
        ),
      ],
    );
  }
}

class ServiceHistoryPaymentRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  const ServiceHistoryPaymentRow({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: iconColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: ServiceHistoryUi.textMutedOf(context),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: AppTextStyles.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: ServiceHistoryUi.textDarkOf(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceHistoryOrderSummaryCard extends StatelessWidget {
  final ServiceHistoryData data;

  const ServiceHistoryOrderSummaryCard({
    Key? key,
    required this.data,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final summary =
        ServiceBookingPriceSummary.fromServiceHistory(context, data);
    final primary = Theme.of(context).primaryColor;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: ServiceHistoryUi.cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: AppColors.primarySoft(context),
            child: Row(
              children: [
                Icon(Icons.receipt_long, color: primary, size: 22),
                const SizedBox(width: 8),
                Text(
                  getTranslated('order_summary', context) ?? 'Order Summary',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: ServiceHistoryUi.textDarkOf(context),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                AmountWidget(
                  title: getTranslated('sub_total', context),
                  amount: PriceConverter.convertPrice(
                    context,
                    summary.subTotal,
                  ),
                ),
                AmountWidget(
                  title: getTranslated('DISCOUNT', context),
                  amount: PriceConverter.convertPrice(
                    context,
                    summary.discount,
                  ),
                ),
                AmountWidget(
                  title: summary.taxLineTitle(context),
                  amount: PriceConverter.convertPrice(context, summary.tax),
                ),
                AmountWidget(
                  title: getTranslated('coupon_voucher', context),
                  amount: PriceConverter.convertPrice(
                    context,
                    summary.coupon,
                  ),
                ),
                Divider(
                  height: Dimensions.paddingSizeLarge,
                  color: AppColors.outline(context),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeExtraSmall,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        getTranslated('TOTAL_PAYABLE', context) ?? 'Total Payable:',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: ServiceHistoryUi.textDarkOf(context),
                        ),
                      ),
                      Text(
                        PriceConverter.convertPrice(
                          context,
                          summary.totalPayable,
                        ),
                        style: AppTextStyles.titleMedium.copyWith(
                          color: primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceHistoryEmptyState extends StatelessWidget {
  const ServiceHistoryEmptyState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const AppEmptyView(
      icon: Icons.home_repair_service_outlined,
      title: 'No services yet',
      message: 'Your booked services will appear here',
    );
  }
}
