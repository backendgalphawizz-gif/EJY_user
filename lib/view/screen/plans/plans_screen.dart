import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/plans_model.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/order_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/plan_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/helper/razorpay_branding.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'ContinueToPayScreen.dart';

class PlansScreen extends StatefulWidget {
  final type;
  PlansScreen({Key? key, this.type}) : super(key: key);

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class Plan {
  final String name;
  final String description;
  final String price;
  bool? selected;

  Plan(this.name, this.description, this.price, this.selected);
}

class _PlansScreenState extends State<PlansScreen> {
  Razorpay? _razorpay;
  int? pricerazorpayy;
  int seleted = -1;

  String planid = "";
  String amount = "";

  final List<Plan> plans = [
    Plan("Basic Plan", "Description of Basic Plan", "\$10/month", false),
    Plan("Standard Plan", "Description of Standard Plan", "\$20/month", false),
    Plan("Premium Plan", "Description of Premium Plan", "\$30/month", false),
    // Add more plans as needed
  ];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Provider.of<PlanProvider>(context, listen: false).initOrderList(context);
    _razorpay = Razorpay();
    _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openCheckout(amount) async {
    double res = double.parse(amount.toString());
    pricerazorpayy = int.parse(res.toStringAsFixed(0)) * 100;
    final branding = await RazorpayBranding.options();
    final options = <String, dynamic>{
      'key': 'rzp_test_UUBtmcArqOLqIY',
      'amount': "$pricerazorpayy",
      ...branding,
    };
    try {
      _razorpay?.open(options);
    } catch (e) {
      debugPrint('Error: e');
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Fluttertoast.showToast(msg: "Payment successfully");
    // addWallet();
    List<PlansData>? planList =
        Provider.of<PlanProvider>(context, listen: false).isPlanList();
    purchasePlan(Provider.of<AuthProvider>(context, listen: false).getAuthID(),
        planid, response.paymentId, amount, "success");
    // Navigator.pop(context);
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => DashBoardScreen()));
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    // Fluttertoast.showToast(msg: "Payment cancelled by user");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}
  // Shivani Verma, Today at 11:45 AM

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: CustomAppBar(
            title: getTranslated('plans', context),
            isBackButtonExist: widget.type == 1 ? false : true,
            isSkip: widget.type == 1 ? true : false,
          )),
      body: Consumer<PlanProvider>(
          builder: (context, orderProvider, child) =>
              Provider.of<PlanProvider>(context).isLoading
                  ? const AppLoadingView()
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 60.0),
                      child: ListView.builder(
                        itemCount: orderProvider.planList!.length,
                        itemBuilder: (context, index) {
                          return InkWell(
                              onTap: () {
                                seleted = index;

                                orderProvider.planList!.forEach((element) {
                                  element.selected = false;
                                });
                                orderProvider.planList![index].selected = true;
                                planid = orderProvider.planList![index].id
                                    .toString();
                                amount = orderProvider.planList![index].amount
                                    .toString();
                                setState(() {});
                              },
                              child: PlanItem(
                                  plan: orderProvider.planList![index],
                                  selected: seleted));
                        },
                      ),
                    )),
      floatingActionButton:
          Consumer<ProfileProvider>(builder: (context, profile, child) {
        return Consumer<PlanProvider>(builder: (context, orderProvider, child) {
          return Provider.of<PlanProvider>(context).isLoading
              ? const SizedBox.shrink()
              : Container(
                  margin: EdgeInsets.only(bottom: 15, right: 20, left: 20),
                  width: double.infinity,
                  child: FloatingActionButton.extended(
                    isExtended: true,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusDefault)),
                    backgroundColor: seleted == -1
                        ? Theme.of(context).primaryColor.withValues(alpha: .45)
                        : Theme.of(context).primaryColor,
                    splashColor: seleted == -1
                        ? Theme.of(context).primaryColor.withValues(alpha: .45)
                        : Theme.of(context).primaryColor,
                    onPressed: () {
                      DateTime dateTime = DateTime.now();

                      try {
                        dateTime = DateFormat('yyyy-MM-dd')
                            .parse(profile.userInfoModel!.plan_expire_date!);
                      } catch (e) {
                        print(e);
                      }
                      print("objectPlanValid ${dateTime}");
                      print(
                          "objectPlanValid ${dateTime.isBefore(DateTime.now())}");
                      if (seleted == -1) {
                        showCustomSnackBar("Please select Plan", context,
                            isToaster: true);
                      } else if (profile.userInfoModel!.plan_id
                                  .toString()
                                  .trim() ==
                              orderProvider.planList![seleted].id
                                  .toString()
                                  .trim() &&
                          !dateTime.isBefore(DateTime.now())) {
                        showCustomSnackBar(
                            "Please select Plan Other than this", context,
                            isToaster: true);
                        return;
                      } else {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ContinueToPayScreen(
                                    amount: orderProvider
                                        .planList![seleted].amount
                                        .toString(),
                                    id: orderProvider.planList![seleted].id
                                        .toString())));
                        // openCheckout(orderProvider.planList![seleted].amount);
                      }
                    },
                    icon: Icon(
                      Icons.lock_outline_rounded,
                      color: Colors.white,
                    ),
                    label: Text(
                      "Continue to Pay",
                      style: titleHeaderwhite,
                    ),
                  ),
                );
        });
      }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Future<void> purchasePlan(
      userid, planId, transactionId, amount, remark) async {
    // await Provider.of<AuthProvider>(context, listen: false).registration(register, route);
    await Provider.of<PlanProvider>(context, listen: false).purchasePlan(
        userid, planId, transactionId, amount, remark, widget.type, route);
  }

  route(
    bool isRoute,
    String? token,
    String? tempToken,
    String? errorMessage,
  ) async {
    Fluttertoast.showToast(msg: "Plan Buy Successfully");
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashBoardScreen()),
        (route) => false);
  }
}

class PlanItem extends StatefulWidget {
  final PlansData plan;
  final int selected;

  PlanItem({required this.plan, required this.selected});

  @override
  State<PlanItem> createState() => _PlanItemState();
}

class _PlanItemState extends State<PlanItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = widget.plan.selected == true;
    final Color primary = Theme.of(context).primaryColor;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      margin: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
          vertical: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primarySoft(context)
            : AppColors.surface(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(
            color: isSelected ? primary : AppColors.outline(context),
            width: isSelected ? 1.6 : 1),
        boxShadow: isSelected ? null : AppColors.cardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                widget.plan.title.toString().toUpperCase(),
                style: AppTextStyles.titleMedium
                    .copyWith(color: AppColors.textPrimary(context)),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? primary : AppColors.textMuted(context),
            ),
          ]),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(
            "Price: ${widget.plan.amount}",
            style: AppTextStyles.headlineMedium.copyWith(color: primary),
          ),
          Html(data: "Description: " + widget.plan.description.toString()),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _chip(context, Icons.calendar_today_rounded,
                "No of Days: ${widget.plan.days}"),
            _chip(context, Icons.layers_outlined,
                "Levels : ${widget.plan.levels!.length} levels"),
          ]),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          InkWell(
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            onTap: () {
              setState(() {
                widget.plan.isExpanded = !widget.plan.isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Text(
                  widget.plan.isExpanded ? 'Hide levels' : 'View levels',
                  style: AppTextStyles.labelLarge.copyWith(color: primary),
                ),
                Icon(
                    widget.plan.isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: primary),
              ]),
            ),
          ),
          if (widget.plan.isExpanded)
            Divider(height: 1, color: AppColors.outline(context)),
          for (var level in widget.plan.levels!) ...[
            Visibility(
              visible: widget.plan.isExpanded,
              child: Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant(context),
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                ),
                child: Row(children: [
                  Expanded(
                    child: Text("Level: " + level.level.toString(),
                        style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textPrimary(context))),
                  ),
                  Text("Amount: " + level.amount.toString(),
                      style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary(context))),
                ]),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusPill),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.textSecondary(context)),
        const SizedBox(width: 6),
        Text(label,
            style: AppTextStyles.labelMedium
                .copyWith(color: AppColors.textSecondary(context))),
      ]),
    );
  }
}
