import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart';
import 'package:flutter_sixvalley_ecommerce/provider/plan_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_detail_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_ui.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;

class ServiceHistoryScreen extends StatefulWidget {
  bool? isBackButton;
  // MyPlansScreen({super.key});
  ServiceHistoryScreen({Key? key, this.isBackButton}) : super(key: key);
  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Provider.of<PlanProvider>(context, listen: false).initServiceHistoryList(
      context,
    );
  }

  double _listBottomPadding(BuildContext context) {
    final nav = (widget.isBackButton ?? true) ? 0.0 : kBottomNavigationBarHeight;
    return 24 + nav + MediaQuery.of(context).padding.bottom;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ServiceHistoryUi.pageBg,
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: CustomAppBar(
            title: "My Services",
            isBackButtonExist: widget.isBackButton ?? true,
            isSkip: false,
          )),
      body: Consumer<PlanProvider>(builder: (context, orderProvider, _) {
        for (var i = 0; i < orderProvider.serviceList.length; i++) {
          if (orderProvider.serviceList[i].reScheduleUserStatus == '1') {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (!mounted) return;
              await showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => RescheduleServicePopup(
                  serviceHistoryData: orderProvider.serviceList[i],
                ),
              );
            });
          }
        }

        if (orderProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(ServiceHistoryUi.primary),
            ),
          );
        }

        if (orderProvider.serviceList.isEmpty) {
          return const ServiceHistoryEmptyState();
        }

        return ListView.builder(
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
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServiceHistoryDetailScreen(
                      serviceHistoryData: serviceItem,
                    ),
                  ),
                );
              },
            );
          },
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

    final sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString(AppConstants.token);

    // // Replace with your actual API endpoint
    // const String apiUrl = "https://yourapi.com/reschedule";

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v1/customer/booking/reschedule_booking',
        ),
      );

      // Add headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      // Add text fields
      request.fields.addAll({
        'booking_id': bookingId,
        'seller_id': status,
      });

      // Send the request
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final responseJson = jsonDecode(responseBody);

        if (responseJson['status'] == true) {
          Fluttertoast.showToast(msg: responseJson['message']);
        } else {
          Fluttertoast.showToast(msg: responseJson['message']);
        }
      } else {
        print('Error: ${response.reasonPhrase}');
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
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
