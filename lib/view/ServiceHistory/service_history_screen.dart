import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/booking_status_helper.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/plan_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_sixvalley_ecommerce/provider/service_review_provider.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_detail_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_ui.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/animated_custom_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/guest_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_review_bottom_sheet.dart';
import 'package:provider/provider.dart';

class ServiceHistoryScreen extends StatefulWidget {
  bool? isBackButton;
  // MyPlansScreen({super.key});
  ServiceHistoryScreen({Key? key, this.isBackButton}) : super(key: key);
  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  final Set<String> _shownRescheduleIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<PlanProvider>(context, listen: false);
      provider.initServiceHistoryList(
        context,
        showLoader: provider.serviceList.isEmpty,
      );
    });
  }

  Future<void> _refresh() {
    return Provider.of<PlanProvider>(context, listen: false)
        .initServiceHistoryList(context, showLoader: false);
  }

  double _listBottomPadding(BuildContext context) {
    final nav =
        (widget.isBackButton ?? true) ? 0.0 : kBottomNavigationBarHeight;
    return 24 + nav + MediaQuery.of(context).padding.bottom;
  }

  void _queueRescheduleDialogs(PlanProvider orderProvider) {
    for (final item in orderProvider.serviceList) {
      if (item.reScheduleUserStatus != '1') continue;
      final id = '${item.id ?? item.hashCode}';
      if (_shownRescheduleIds.contains(id)) continue;
      _shownRescheduleIds.add(id);
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => RescheduleServicePopup(
            serviceHistoryData: item,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ServiceHistoryUi.pageBgOf(context),
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: CustomAppBar(
            title: "My Services",
            isBackButtonExist: widget.isBackButton ?? true,
            isSkip: false,
          )),
      body: Consumer<PlanProvider>(builder: (context, orderProvider, _) {
        _queueRescheduleDialogs(orderProvider);

        if (orderProvider.isLoading && orderProvider.serviceList.isEmpty) {
          return const AppLoadingView();
        }

        if (orderProvider.serviceHistoryError != null &&
            orderProvider.serviceList.isEmpty) {
          return RefreshIndicator(
            color: ServiceHistoryUi.primary,
            onRefresh: _refresh,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: AppErrorView(
                    message: orderProvider.serviceHistoryError!,
                    onRetry: () {
                      Provider.of<PlanProvider>(context, listen: false)
                          .initServiceHistoryList(context);
                    },
                  ),
                ),
              ),
            ),
          );
        }

        if (orderProvider.serviceList.isEmpty) {
          return RefreshIndicator(
            color: ServiceHistoryUi.primary,
            onRefresh: _refresh,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: const ServiceHistoryEmptyState(),
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: ServiceHistoryUi.primary,
          onRefresh: _refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              _listBottomPadding(context),
            ),
            itemCount: orderProvider.serviceList.length,
            itemBuilder: (context, index) {
              final serviceItem = orderProvider.serviceList[index];
              return ServiceHistoryListCard(
                item: serviceItem,
                onRate: serviceItem.status == 2
                    ? () => openServiceRating(context, serviceItem)
                    : null,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ServiceHistoryDetailScreen(
                        serviceHistoryData: serviceItem,
                      ),
                    ),
                  );
                  if (!mounted) return;
                  Provider.of<PlanProvider>(context, listen: false)
                      .initServiceHistoryList(context, showLoader: false);
                },
              );
            },
          ),
        );
      }),
    );
  }
}

class RescheduleServicePopup extends StatefulWidget {
  ServiceHistoryData serviceHistoryData;
  RescheduleServicePopup({required this.serviceHistoryData});

  @override
  _RescheduleServicePopupState createState() => _RescheduleServicePopupState();
}

class _RescheduleServicePopupState extends State<RescheduleServicePopup> {
  bool _isLoading = false;

  Future<void> rescheduleService(
      {required String bookingId, required String status}) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final result = await BookingStatusHelper.updateStatus(
        bookingId: bookingId,
        status: status,
      );
      Fluttertoast.showToast(msg: result.message);
      if (result.ok && mounted) {
        await Provider.of<PlanProvider>(context, listen: false)
            .initServiceHistoryList(context);
        if (status == '0' && mounted) {
          await Provider.of<ProfileProvider>(context, listen: false)
              .getUserInfo(context);
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Reschedule Service',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      content: _isLoading
          ? const SizedBox(
              height: 50,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    ServiceHistoryUi.primary,
                  ),
                ),
              ),
            )
          : Text(
              'Do you want to reschedule "${widget.serviceHistoryData.service?.name ?? 'this service'}"?',
            ),
      actions: _isLoading
          ? []
          : [
              TextButton(
                onPressed: () async {
                  await rescheduleService(
                      bookingId: widget.serviceHistoryData.bookingId ?? '',
                      status: '0');
                  Navigator.of(context).pop();
                },
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () async {
                  await rescheduleService(
                      bookingId: widget.serviceHistoryData.bookingId ?? '',
                      status: '1');
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Yes',
                  style: TextStyle(
                    color: ServiceHistoryUi.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
    );
  }
}

void openServiceRating(BuildContext context, ServiceHistoryData data) {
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
        if (context.mounted) {
          Provider.of<PlanProvider>(context, listen: false)
              .initServiceHistoryList(context, showLoader: false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Review submitted')),
          );
        }
      },
    ),
  );
}

/// Opens a booking after a notification cold start, once my-booking is loaded.
class BookingNotificationEntry extends StatefulWidget {
  final String bookingId;
  const BookingNotificationEntry({Key? key, required this.bookingId})
      : super(key: key);

  @override
  State<BookingNotificationEntry> createState() =>
      _BookingNotificationEntryState();
}

class _BookingNotificationEntryState extends State<BookingNotificationEntry> {
  ServiceHistoryData? _item;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final provider = Provider.of<PlanProvider>(context, listen: false);
    await provider.initServiceHistoryList(context);
    if (!mounted) return;
    setState(() {
      _item = BookingStatusHelper.find(provider.serviceList, widget.bookingId);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: AppLoadingView());
    }
    final item = _item;
    if (item == null) {
      return Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: CustomAppBar(title: 'Service Details'),
        ),
        body: const AppEmptyView(
          icon: Icons.home_repair_service_outlined,
          title: 'Booking not found',
        ),
      );
    }
    return ServiceHistoryDetailScreen(serviceHistoryData: item);
  }
}
