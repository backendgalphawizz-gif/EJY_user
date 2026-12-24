import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/plan_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/service_review_provider.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_booking_header.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_ui.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_image_helper.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/animated_custom_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/guest_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_review_bottom_sheet.dart';
import 'package:flutter_sixvalley_ecommerce/provider/wallet_transaction_provider.dart';
import 'package:provider/provider.dart';

import '../../data/model/body/service_history_model.dart';
import '../../helper/booking_status_helper.dart';
import '../../helper/seller_details_helper.dart';
import '../../provider/splash_provider.dart';
import '../../utill/app_constants.dart';
import '../../utill/images.dart';
import '../basewidget/custom_app_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class ServiceHistoryDetailScreen extends StatefulWidget {
  final ServiceHistoryData? serviceHistoryData;
  const ServiceHistoryDetailScreen({Key? key, this.serviceHistoryData})
      : super(key: key);

  @override
  State<ServiceHistoryDetailScreen> createState() =>
      _ServiceHistoryDetailScreenState();
}

class _ServiceHistoryDetailScreenState extends State<ServiceHistoryDetailScreen>
    with WidgetsBindingObserver {
  ResolvedSellerInfo? _sellerInfo;
  bool _loadingSeller = false;
  bool _updatingBooking = false;
  ServiceHistoryData? _booking;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _booking = widget.serviceHistoryData;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveSeller();
      _refreshBooking();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshBooking();
    }
  }

  String _bookingKeyOf(ServiceHistoryData? data) {
    if (data == null) return '';
    return data.bookingId?.trim().isNotEmpty == true
        ? data.bookingId!.trim()
        : data.id?.toString() ?? '';
  }

  Future<void> _refreshBooking() async {
    final key = _bookingKeyOf(_booking);
    if (key.isEmpty || !mounted) return;

    final provider = Provider.of<PlanProvider>(context, listen: false);
    await provider.initServiceHistoryList(context, showLoader: false);
    if (!mounted) return;

    final updated = BookingStatusHelper.find(provider.serviceList, key);
    if (updated != null) {
      setState(() => _booking = updated);
    }
    await _resolveSeller(force: true);
  }

  Future<void> _resolveSeller({bool force = false}) async {
    final data = _booking;
    if (data == null || !mounted) return;

    final sellerId = data.sellerId ?? data.seller?.id;
    setState(() => _loadingSeller = true);

    final seed = SellerDetailsHelper.fromHistorySeller(data.seller);
    final resolved = await SellerDetailsHelper.resolve(
      context,
      sellerId: sellerId,
      seed: seed,
      force: force,
    );

    if (!mounted) return;
    setState(() {
      _sellerInfo = resolved;
      _loadingSeller = false;
    });
  }

  String? _resolveInvoiceUrl(ServiceHistoryData data) {
    final url = data.invoiceUrl?.trim();
    if (url != null && url.isNotEmpty) return url;
    final id = data.id;
    if (id != null) {
      return '${AppConstants.baseUrl}/api/v1/customer/booking/generate-invoice/$id';
    }
    return null;
  }

  Future<void> _downloadInvoice(ServiceHistoryData data) async {
    final url = _resolveInvoiceUrl(data);
    if (url == null) {
      Fluttertoast.showToast(msg: 'Invoice not available');
      return;
    }
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        Fluttertoast.showToast(msg: 'Could not open invoice');
      }
    } catch (_) {
      if (mounted) {
        Fluttertoast.showToast(msg: 'Could not download invoice');
      }
    }
  }

  Future<void> _confirmBookingChange(
    ServiceHistoryData data,
    String status,
    String title,
    String message,
  ) async {
    final bookingId = data.bookingId?.trim().isNotEmpty == true
        ? data.bookingId!.trim()
        : data.id?.toString() ?? '';
    if (bookingId.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _updatingBooking = true);
    final result = await BookingStatusHelper.updateStatus(
      bookingId: bookingId,
      status: status,
    );
    if (!mounted) return;
    Fluttertoast.showToast(msg: result.message);
    if (result.ok) {
      final provider = Provider.of<PlanProvider>(context, listen: false);
      await provider.initServiceHistoryList(context);
      if (status == '0' && mounted) {
        await Provider.of<ProfileProvider>(context, listen: false)
            .getUserInfo(context);
        if (mounted) {
          Provider.of<WalletTransactionProvider>(context, listen: false)
              .getTransactionList(context, 1);
        }
      }
      final updated = BookingStatusHelper.find(provider.serviceList, bookingId);
      if (updated != null && mounted) {
        _booking = updated;
      }
    }
    if (mounted) setState(() => _updatingBooking = false);
  }

  void _openWriteReview(BuildContext context, ServiceHistoryData data) {
    final serviceId = (data.serviceId ?? data.service?.id)?.toString();
    if (serviceId == null || serviceId.isEmpty) return;

    if (!Provider.of<AuthProvider>(context, listen: false).isLoggedIn()) {
      showAnimatedDialog(context, const GuestDialog(), isFlip: true);
      return;
    }

    Provider.of<ServiceReviewProvider>(context, listen: false).clearForm();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (ctx) => ServiceReviewBottomSheet(
        serviceId: serviceId,
        bookingId: data.id?.toString(),
        onSubmitted: () {
          if (!mounted) return;
          _refreshBooking();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                getTranslated('review', context) ?? 'Review submitted',
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _booking;
    if (data == null) {
      return Scaffold(
        backgroundColor: ServiceHistoryUi.pageBgOf(context),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: CustomAppBar(
            title: "Service Details",
            isBackButtonExist: true,
            isSkip: false,
          ),
        ),
        body: const AppEmptyView(
          icon: Icons.home_repair_service_outlined,
          title: 'No service data',
        ),
      );
    }
    final bottomPad = 28.0 + MediaQuery.of(context).padding.bottom;
    final bookingPhotos = data.imagesFullUrl?.isNotEmpty == true
        ? data.imagesFullUrl!
        : ServiceImageHelper.parseBookingImageFiles(data.images);
    final thumbUrl = data.serviceThumbnailFullUrl?.trim();
    final hasServiceImage = (thumbUrl != null && thumbUrl.isNotEmpty) ||
        ServiceImageHelper.thumbnailFile(data.service) != null;
    final serviceTitle = data.serviceName?.trim().isNotEmpty == true
        ? data.serviceName!
        : (data.service?.name?.trim().isNotEmpty == true
            ? data.service!.name!
            : 'Service');
    final seller =
        _sellerInfo ?? SellerDetailsHelper.fromHistorySeller(data.seller);
    final sellerImage = seller.image ?? data.seller?.image;

    final isCompleted = data.status == 2;
    final canModify = ServiceHistoryUi.canModifyBooking(data.status);

    return Scaffold(
      backgroundColor: ServiceHistoryUi.pageBgOf(context),
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: CustomAppBar(
            title: "Service Details",
            isBackButtonExist: true,
            isSkip: false,
          )),
      bottomNavigationBar: isCompleted
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _downloadInvoice(data),
                        icon: const Icon(Icons.download_rounded, size: 22),
                        label: const Text(
                          'Download Invoice',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ServiceHistoryUi.primary,
                          side: const BorderSide(
                            color: ServiceHistoryUi.primary,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => _openWriteReview(context, data),
                        icon: const Icon(Icons.rate_review_outlined, size: 22),
                        label: const Text(
                          'Rate your service',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ServiceHistoryUi.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : canModify
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: _updatingBooking
                        ? const SizedBox(
                            height: 48,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _confirmBookingChange(
                                    data,
                                    '0',
                                    'Cancel booking',
                                    ServiceHistoryUi.cancelConfirmMessage(data),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                    side: const BorderSide(
                                        color: AppColors.error, width: 1.4),
                                    minimumSize: const Size.fromHeight(48),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _confirmBookingChange(
                                    data,
                                    '1',
                                    'Reschedule booking',
                                    'Request to reschedule this booking?',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ServiceHistoryUi.primary,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size.fromHeight(48),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Reschedule',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                )
              : null,
      body: SafeArea(
        bottom: true,
        child: RefreshIndicator(
          color: ServiceHistoryUi.primary,
          onRefresh: _refreshBooking,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: ServiceHistoryUi.cardDecoration(context),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ServiceBookingHeader.fromData(data),
                      if (hasServiceImage)
                        SizedBox(
                          width: double.infinity,
                          height: 180,
                          child: ServiceNetworkImage.fromService(
                            data.service,
                            directUrl: thumbUrl,
                            width: MediaQuery.of(context).size.width,
                            height: 180,
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ServiceNetworkImage.fromService(
                                  data.service,
                                  directUrl: thumbUrl,
                                  width: 64,
                                  height: 64,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        serviceTitle,
                                        style: AppTextStyles.headlineMedium
                                            .copyWith(
                                          color: ServiceHistoryUi.textDarkOf(
                                              context),
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ServiceStatusChip(
                                        status: data.status,
                                        label: data.statusLabel,
                                      ),
                                      if (ServiceHistoryUi.statusHint(
                                              data.status) !=
                                          null) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          ServiceHistoryUi.statusHint(
                                              data.status)!,
                                          style:
                                              AppTextStyles.bodySmall.copyWith(
                                            color: ServiceHistoryUi.textMutedOf(
                                                context),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                ServiceHistoryPaymentRow(
                                  icon: Icons.payments_outlined,
                                  label: 'Amount',
                                  value: '₹${(data?.paidAmount ?? 0).toStringAsFixed(2)}',
                                  iconColor: AppColors.success,
                                ),
                                const SizedBox(width: 10),
                                ServiceHistoryPaymentRow(
                                  icon: Icons.account_balance_wallet_outlined,
                                  label: 'Payment',
                                  value: ServiceHistoryUi.paymentLabel(
                                      data?.paymentMethod),
                                  iconColor: ServiceHistoryUi.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            BookingPaymentNote(data: data),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                BookingProgressTracker(data: data),
                if (bookingPhotos.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const ServiceHistorySectionTitle(
                    title: 'Booking Photos',
                    icon: Icons.photo_library_outlined,
                  ),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: bookingPhotos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final photo = bookingPhotos[index];
                        final isFullUrl = photo.startsWith('http://') ||
                            photo.startsWith('https://');
                        return ServiceNetworkImage(
                          fileName: isFullUrl ? null : photo,
                          directUrl: isFullUrl ? photo : null,
                          width: 110,
                          height: 110,
                          borderRadius: BorderRadius.circular(12),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                ServiceHistoryOrderSummaryCard(data: data),
                const ServiceHistorySectionTitle(
                  title: 'Seller Details',
                  icon: Icons.storefront_outlined,
                ),
                ServiceHistoryInfoCard(
                  header: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(40),
                            child: FadeInImage.assetNetwork(
                              placeholder: Images.placeholder,
                              height: 56,
                              width: 56,
                              fit: BoxFit.cover,
                              image:
                                  '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.sellerImageUrl}/${sellerImage ?? ''}',
                              imageErrorBuilder: (_, __, ___) => Image.asset(
                                Images.placeholder,
                                height: 56,
                                width: 56,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              seller.display(seller.name, fallback: 'Seller'),
                              style: AppTextStyles.titleMedium.copyWith(
                                color: ServiceHistoryUi.textDarkOf(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_loadingSeller) ...[
                        const SizedBox(height: 12),
                        const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ],
                    ],
                  ),
                  rows: [
                    ServiceHistoryInfoRow(
                      icon: Icons.phone_outlined,
                      value: seller.display(
                        seller.phone.isNotEmpty
                            ? seller.phone
                            : data.seller?.phone,
                      ),
                    ),
                    ServiceHistoryInfoRow(
                      icon: Icons.email_outlined,
                      value: seller.display(
                        seller.email.isNotEmpty
                            ? seller.email
                            : data.seller?.email,
                      ),
                    ),
                    ServiceHistoryInfoRow(
                      icon: Icons.location_on_outlined,
                      value: seller.display(
                        seller.address.isNotEmpty
                            ? seller.address
                            : data.seller?.address?.toString(),
                      ),
                      maxLines: 4,
                    ),
                  ],
                ),
                const ServiceHistorySectionTitle(
                  title: 'Notes',
                  icon: Icons.sticky_note_2_outlined,
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration:
                      ServiceHistoryUi.cardDecoration(context, radius: 12),
                  child: Text(
                    data?.complaint?.trim().isNotEmpty == true
                        ? data!.complaint!
                        : 'No notes added',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: data?.complaint?.trim().isNotEmpty == true
                          ? ServiceHistoryUi.textDarkOf(context)
                          : ServiceHistoryUi.textMutedOf(context),
                      fontStyle: data?.complaint?.trim().isNotEmpty == true
                          ? FontStyle.normal
                          : FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
