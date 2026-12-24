import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

  static const Color onTheWay = Color(0xFF7C3AED);
  static const Color started = Color(0xFF0F766E);

  /// 0 Pending, 1 Confirmed, 2 Completed, 3 Rescheduled, 4 Cancelled,
  /// 5 On The Way, 6 Started. [label] from API `status_label` wins.
  static ServiceStatusInfo statusInfo(int? status, {String? label}) {
    late final ServiceStatusInfo base;
    switch (status) {
      case 0:
        base = const ServiceStatusInfo(
            'Pending', AppColors.info, Icons.schedule);
        break;
      case 1:
        base = const ServiceStatusInfo(
            'Confirmed', AppColors.accentOrange, Icons.task_alt);
        break;
      case 2:
        base = const ServiceStatusInfo(
            'Completed', AppColors.success, Icons.check_circle);
        break;
      case 3:
        base = const ServiceStatusInfo(
            'Rescheduled', AppColors.accentOrange, Icons.event_repeat);
        break;
      case 4:
        base = const ServiceStatusInfo(
            'Cancelled', AppColors.error, Icons.cancel);
        break;
      case 5:
        base = const ServiceStatusInfo(
            'On The Way', onTheWay, Icons.directions_car_outlined);
        break;
      case 6:
        base = const ServiceStatusInfo(
            'Started', started, Icons.play_circle_outline);
        break;
      default:
        base = const ServiceStatusInfo(
            'Pending', AppColors.info, Icons.info_outline);
    }
    final text = label?.trim();
    if (text != null && text.isNotEmpty) {
      return ServiceStatusInfo(text, base.color, base.icon);
    }
    return base;
  }

  static bool canModifyBooking(int? status) =>
      status == 0 || status == 1 || status == 3 || status == 5;

  static String? statusHint(int? status) {
    switch (status) {
      case 0:
        return 'Waiting for professional to accept';
      case 1:
        return 'Booking confirmed';
      case 2:
        return 'Service completed';
      case 3:
        return 'Rescheduled, waiting for confirmation';
      case 4:
        return 'Booking cancelled';
      case 5:
        return 'Professional is on the way';
      case 6:
        return 'Service started';
      default:
        return null;
    }
  }

  static String paymentLabel(String? method) {
    switch ((method ?? '').trim().toLowerCase()) {
      case 'cash_on_delivery':
      case 'cod':
        return 'COD Payment';
      case 'razor_pay':
      case 'razorpay':
        return 'Online';
      case 'wallet':
        return 'Wallet';
      default:
        final text = (method ?? '').trim();
        return text.isEmpty ? '—' : text;
    }
  }

  static double walletPaid(ServiceHistoryData data) {
    final value = double.tryParse(data.walletAmount ?? '') ?? 0;
    return value < 0 ? 0 : value;
  }

  static double cashPart(ServiceHistoryData data) {
    final paid = data.paidAmount ?? 0;
    final part = paid - walletPaid(data);
    return part < 0 ? 0 : part;
  }

  static String cancelConfirmMessage(ServiceHistoryData data) {
    final method = (data.paymentMethod ?? '').trim();
    final paid = data.paidAmount ?? 0;
    final wallet = walletPaid(data);
    String rupee(num value) {
      if (value == value.roundToDouble()) {
        return value.toStringAsFixed(0);
      }
      return value.toStringAsFixed(2);
    }

    if (method == 'razor_pay' && data.isPaid != 1) {
      if (wallet > 0) {
        return 'Payment was not confirmed, so ₹${rupee(wallet)} paid from wallet will be refunded.';
      }
      return 'No payment was received.';
    }
    if (method == 'razor_pay' || method == 'wallet') {
      return 'Your full paid amount ₹${rupee(paid)} will be refunded to your wallet.';
    }
    if (wallet > 0) {
      return '₹${rupee(wallet)} paid from wallet will be refunded to your wallet.';
    }
    return 'No payment was made, the booking will be cancelled.';
  }

  static String? formatStamp(String? raw) {
    final text = raw?.trim();
    if (text == null || text.isEmpty || text == 'null') return null;
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return text;
    return DateFormat('dd MMM, hh:mm a').format(parsed.toLocal());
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
  final String? label;
  const ServiceStatusChip({Key? key, required this.status, this.label})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final info = ServiceHistoryUi.statusInfo(status, label: label);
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
  final VoidCallback? onRate;

  const ServiceHistoryListCard({
    Key? key,
    required this.item,
    required this.onTap,
    this.onRate,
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
                              '₹${(item.paidAmount ?? 0).toStringAsFixed(2)}',
                              style: AppTextStyles.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                color: ServiceHistoryUi.textDarkOf(context),
                              ),
                            ),
                          ],
                        ),
                        ServiceStatusChip(
                          status: item.status,
                          label: item.statusLabel,
                        ),
                      ],
                    ),
                    if (ServiceHistoryUi.statusHint(item.status) != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        ServiceHistoryUi.statusHint(item.status)!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: ServiceHistoryUi.textMutedOf(context),
                        ),
                      ),
                    ],
                    if (item.status == 2 && onRate != null) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: onRate,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.accentOrange,
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.star_rounded, size: 18),
                          label: const Text(
                            'Rate your service',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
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
                          data.paidAmount ?? summary.totalPayable,
                        ),
                        style: AppTextStyles.titleMedium.copyWith(
                          color: primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                AmountWidget(
                  title: 'Paid from wallet',
                  amount: PriceConverter.convertPrice(
                    context,
                    ServiceHistoryUi.walletPaid(data),
                  ),
                ),
                AmountWidget(
                  title: 'Paid online / Pay in cash',
                  amount: PriceConverter.convertPrice(
                    context,
                    ServiceHistoryUi.cashPart(data),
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

class BookingPaymentNote extends StatelessWidget {
  final ServiceHistoryData data;
  const BookingPaymentNote({Key? key, required this.data}) : super(key: key);

  String _rupee(num value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final method = (data.paymentMethod ?? '').trim();
    final wallet = ServiceHistoryUi.walletPaid(data);
    final cash = ServiceHistoryUi.cashPart(data);
    final paid = data.paidAmount ?? 0;
    final lines = <Widget>[];

    void addLine(String text, {Color? color}) {
      lines.add(Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          text,
          style: AppTextStyles.bodyMedium.copyWith(
            color: color ?? ServiceHistoryUi.textDarkOf(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ));
    }

    if (method == 'cash_on_delivery') {
      addLine(
          'Pay ₹${_rupee(cash)} in cash to the professional after the service');
      if (wallet > 0) addLine('₹${_rupee(wallet)} paid from wallet');
    } else if (method == 'razor_pay') {
      if (data.isPaid == 1) {
        addLine('Paid online ₹${_rupee(cash)}');
        if (wallet > 0) addLine('₹${_rupee(wallet)} from wallet');
      } else {
        addLine('Payment pending', color: AppColors.accentOrange);
      }
    } else if (method == 'wallet') {
      addLine('Paid ₹${_rupee(paid)} from wallet');
    }

    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines,
    );
  }
}

/// Pending -> Confirmed -> On The Way -> Started -> Completed.
/// Cancelled replaces the tracker with a red state.
class BookingProgressTracker extends StatelessWidget {
  final ServiceHistoryData data;
  const BookingProgressTracker({Key? key, required this.data}) : super(key: key);

  static const List<_BookingStep> _steps = [
    _BookingStep('Pending', null),
    _BookingStep('Confirmed', null),
    _BookingStep('On The Way', 'on_the_way'),
    _BookingStep('Started', 'started'),
    _BookingStep('Completed', 'completed'),
  ];

  int get _activeIndex {
    switch (data.status) {
      case 1:
      case 3:
        return 1;
      case 5:
        return 2;
      case 6:
        return 3;
      case 2:
        return 4;
      case 0:
      default:
        return 0;
    }
  }

  String? _timeFor(String? key) {
    switch (key) {
      case 'on_the_way':
        return ServiceHistoryUi.formatStamp(data.onTheWayAt);
      case 'started':
        return ServiceHistoryUi.formatStamp(data.startedAt);
      case 'completed':
        return ServiceHistoryUi.formatStamp(data.completedAt);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (data.status == 4) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(Icons.cancel, color: AppColors.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                data.statusLabel?.trim().isNotEmpty == true
                    ? data.statusLabel!.trim()
                    : 'Cancelled',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final active = _activeIndex;
    final completed = data.status == 2;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: ServiceHistoryUi.cardDecoration(context),
      child: Column(
        children: List.generate(_steps.length, (index) {
          final step = _steps[index];
          final done = completed || index < active;
          final current = !completed && index == active;
          final color = done
              ? AppColors.success
              : current
                  ? Theme.of(context).primaryColor
                  : AppColors.textMuted(context);
          final time = _timeFor(step.timeKey);
          final isLast = index == _steps.length - 1;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: done || current ? color : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 1.6),
                    ),
                    child: Icon(
                      done ? Icons.check : Icons.circle,
                      size: done ? 16 : 8,
                      color: done || current ? Colors.white : color,
                    ),
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: time == null ? 22 : 36,
                      color: index < active || completed
                          ? color
                          : AppColors.outline(context),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: done || current
                              ? ServiceHistoryUi.textDarkOf(context)
                              : ServiceHistoryUi.textMutedOf(context),
                        ),
                      ),
                      if (time != null)
                        Text(
                          time,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: ServiceHistoryUi.textMutedOf(context),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _BookingStep {
  final String title;
  final String? timeKey;
  const _BookingStep(this.title, this.timeKey);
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
