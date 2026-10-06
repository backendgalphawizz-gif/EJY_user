import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../data/model/response/fund_transaction_model.dart';
import '../../../provider/auth_provider.dart';
import '../../../utill/app_colors.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/custom_themes.dart';
import '../../../utill/dimensions.dart';
import '../../basewidget/app_card.dart';
import '../../basewidget/app_state_views.dart';
import '../../basewidget/custom_app_bar.dart';

class FundTransactionScreen extends StatefulWidget {
  FundTransactionScreen();

  @override
  State<FundTransactionScreen> createState() => _FundTransactionScreenState();
}

class _FundTransactionScreenState extends State<FundTransactionScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getTransaction();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: CustomAppBar(
            title: 'Transactions' /*getTranslated('plans', context)*/,
            isBackButtonExist: true,
            isSkip: false,
          )),
      body: isLoading == true
          ? const AppLoadingView()
          : fundList.isEmpty
              ? const AppEmptyView(
                  icon: Icons.receipt_long_outlined, title: 'No Data Found')
              : ListView.separated(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  itemCount: fundList.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                  itemBuilder: (context, index) {
                    final status = fundList[index].status;
                    final Color statusColor = status == 0
                        ? AppColors.warning
                        : status == 1
                            ? AppColors.success
                            : AppColors.error;
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Transaction Id: ${fundList[index].transactionId}',
                                  style: AppTextStyles.titleSmall.copyWith(
                                      color: AppColors.textPrimary(context)),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusPill),
                                ),
                                child: Text(
                                  status == 0
                                      ? 'Pending'
                                      : status == 1
                                          ? 'Approved'
                                          : 'Rejected',
                                  style: AppTextStyles.labelMedium
                                      .copyWith(color: statusColor),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: Dimensions.paddingSizeSmall),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Amount: ${fundList[index].amount}',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary(context))),
                              Text('${fundList[index].createdAt}',
                                  style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textMuted(context))),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                ),
    );
  }
  bool isLoading = false;
  List<FundTransactionData> fundList = [];
  Future<void> getTransaction() async {
    isLoading = true;
    setState(() {});

    final uri =
        Uri.parse('${AppConstants.baseUrl}/api/v1/auth/get_fund_request');
    final request = http.MultipartRequest('POST', uri);
    var userid = Provider.of<AuthProvider>(context, listen: false).getAuthID();
    // Add other fields to the request if needed
    request.fields['user_id'] = '$userid';
    final response = await request.send();
    print("object AAAArequest ${request.fields}");
    print("object AAAArequest ${request.url}");
    // print("object AAAArequest ${response.}");

    final responseData = await http.Response.fromStream(response);
    Map<String, dynamic> responseMap = json.decode(responseData.body);
    print('Response Map: $responseMap');
    isLoading = false;
    setState(() {});
    // Fluttertoast.showToast(msg: responseMap['message']);
    if (response.statusCode == 200) {
      print('Image uploaded successfully');
      if (responseMap['status'] == true) {
        fundList = (responseMap['data'] as List)
            .map((e) => FundTransactionData.fromJson(e))
            .toList();
        // Navigator.pop(context);
      }
    } else {
      print('Image upload failed');
    }
  }
}
