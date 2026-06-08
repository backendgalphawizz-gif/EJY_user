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

/// Shared styling for My Services list & Service Details.
class ServiceHistoryUi {
  ServiceHistoryUi._();

  static const Color primary = AppColors.brandPrimary;
  static const Color pageBg = Color(0xFFF4F5F8);
  static const Color cardBg = Colors.white;
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textDark = Color(0xFF1F2937);

  static BoxDecoration cardDecoration({double radius = 16}) {
    return BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  /// Matches admin booking status dropdown: Pending, Confirm, Completed, Cancelled.
  static ServiceStatusInfo statusInfo(int? status) {
    switch (status) {
      case 0:
        return ServiceStatusInfo(
            'Pending', const Color(0xFFF59E0B), Icons.schedule);
      case 1:
        return ServiceStatusInfo(
            'Confirm', const Color(0xFF3B82F6), Icons.task_alt);
      case 2:
        return ServiceStatusInfo(
            'Completed', const Color(0xFF10B981), Icons.check_circle);
      case 3:
      case 4:
        return ServiceStatusInfo(
            'Cancelled', const Color(0xFFEF4444), Icons.cancel);
      default:
        return ServiceStatusInfo('Pending', const Color(0xFFF59E0B), Icons.schedule);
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: info.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: info.color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.icon, size: 14, color: info.color),
          const SizedBox(width: 5),
          Text(
            info.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: info.color,
            ),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: ServiceHistoryUi.cardDecoration(),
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
                          borderRadius: BorderRadius.circular(12),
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
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: ServiceHistoryUi.textDark,
                                  height: 1.25,
                                ),
                              ),
                              if (timeSlot.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  timeSlot,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ServiceHistoryUi.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: ServiceHistoryUi.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.payments_outlined,
                                size: 18,
                                color: Color(0xFF10B981),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '₹${item.paidAmount ?? 0}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: ServiceHistoryUi.textDark,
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
          Icon(icon, size: 20, color: ServiceHistoryUi.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: ServiceHistoryUi.textDark,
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
      decoration: ServiceHistoryUi.cardDecoration(),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: ServiceHistoryUi.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: ServiceHistoryUi.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: ServiceHistoryUi.textDark,
              height: 1.4,
            ),
            maxLines: maxLines,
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
          color: iconColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: iconColor.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: ServiceHistoryUi.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: ServiceHistoryUi.textDark,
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
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: ServiceHistoryUi.cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: ServiceHistoryUi.primary.withOpacity(0.08),
            child: Row(
              children: [
                const Icon(Icons.receipt_long, color: ServiceHistoryUi.primary, size: 22),
                const SizedBox(width: 8),
                Text(
                  getTranslated('order_summary', context) ?? 'Order Summary',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ServiceHistoryUi.textDark,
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
                  height: Dimensions.paddingSizeSmall,
                  color: Theme.of(context).hintColor,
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
                        style: titilliumSemiBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      ),
                      Text(
                        PriceConverter.convertPrice(
                          context,
                          summary.totalPayable,
                        ),
                        style: titilliumSemiBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: ServiceHistoryUi.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.home_repair_service_outlined,
                size: 56,
                color: ServiceHistoryUi.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No services yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ServiceHistoryUi.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your booked services will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: ServiceHistoryUi.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
