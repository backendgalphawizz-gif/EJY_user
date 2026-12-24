import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_sixvalley_ecommerce/helper/image_pick_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../helper/price_converter.dart';
import '../../../localization/language_constrants.dart';
import '../../../provider/auth_provider.dart';
import '../../../provider/plan_provider.dart';
import '../../../provider/wallet_transaction_provider.dart';
import '../../../utill/app_colors.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/custom_themes.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../basewidget/app_card.dart';
import '../../basewidget/custom_app_bar.dart';
import '../../basewidget/textfield/custom_textfield.dart';
import '../dashboard/dashboard_screen.dart';

class ContinueToPayScreen extends StatefulWidget {
  final type;
  final id;
  final amount;
  ContinueToPayScreen({Key? key, this.type, this.amount, this.id})
      : super(key: key);
  // ContinueToPayScreen();

  @override
  State<ContinueToPayScreen> createState() => _ContinueToPayScreenState();
}

class _ContinueToPayScreenState extends State<ContinueToPayScreen> {
  File? _image;
  final _formKey = GlobalKey<FormState>();
  final _transactionIdController = TextEditingController();
  final _amountController = TextEditingController();

  Future<void> _pickImage() async {
    final XFile? image = await ImagePickHelper.pickImage(
        source: ImageSource.gallery,
        maxHeight: 400,
        maxWidth: 400,
        imageQuality: 80);

    if (image != null) {
      setState(() {
        _image = File(image.path);
      });
    }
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

  Future<void> purchasePlan(
      userid, planId, transactionId, amount, remark) async {
    // await Provider.of<AuthProvider>(context, listen: false).registration(register, route);
    await Provider.of<PlanProvider>(context, listen: false).purchasePlan(
        userid, planId, transactionId, amount, remark, widget.type, route);
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<WalletTransactionProvider>(context, listen: false)
        .getTransactionList(context, 1);
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: CustomAppBar(
            title: 'Purchase Plan' /*getTranslated('plans', context)*/,
            isBackButtonExist: widget.type == 1 ? false : true,
            isSkip: widget.type == 1 ? true : false,
          )),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Consumer<WalletTransactionProvider>(
                    builder: (context, profile, _) {
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: MediaQuery.of(context).size.width / 2.85,
                            width: MediaQuery.of(context).size.width - 32,
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeSmall),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Theme.of(context).primaryColor,
                                  AppColors.brandPrimaryDark,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radiusLarge),
                              boxShadow: AppColors.cardShadow(context),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                          width: Dimensions.iconSizeDefault,
                                          height: Dimensions.iconSizeDefault,
                                          child: Image.asset(Images.wallet)),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      Text("Fund Wallet",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w400,
                                              color: Colors.white,
                                              fontSize:
                                                  Dimensions.fontSizeDefault)),
                                      const SizedBox(
                                        height: Dimensions.paddingSizeSmall,
                                      ),
                                      Text(
                                          PriceConverter.convertPrice(
                                              context,
                                              (profile.walletBalance!
                                                              .total_fund_wallet !=
                                                          null &&
                                                      profile.walletBalance!
                                                              .total_fund_wallet !=
                                                          null)
                                                  ? profile.walletBalance!
                                                          .total_fund_wallet ??
                                                      0
                                                  : 0),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              fontSize:
                                                  Dimensions.fontSizeOverLarge)),
                                    ],
                                  ),
                                  const SizedBox(
                                    width: Dimensions.iconSizeDefault,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: Dimensions.paddingSizeSmall,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                        onPressed: () {
                          int _randomNumber = 0;

                          final random = Random();
                          setState(() {
                            _randomNumber = random.nextInt(
                                100); // Generates a random number between 0 and 99
                          });
                          if (double.parse(widget.amount.toString()) <=
                              double.parse(profile
                                  .walletBalance!.total_fund_wallet
                                  .toString())) {
                            Provider.of<PlanProvider>(context, listen: false)
                                .isPlanList();
                            purchasePlan(
                                Provider.of<AuthProvider>(context,
                                        listen: false)
                                    .getAuthID(),
                                widget.id,
                                _randomNumber.toString(),
                                widget.amount,
                                "success");
                          } else {
                            Fluttertoast.showToast(
                                msg:
                                    'Please Add Amount In Wallet By Scan Qr Code And Upload screeenshot of payment and enter amount and transaction id');
                          }
                          // if (_formKey.currentState!.validate()) {
                          //   // Process the data
                          //   print('Transaction ID: ${_transactionIdController.text}');
                          //   if (_image == null) {
                          //     Fluttertoast.showToast(
                          //         msg: 'Upload Screen short of transaction');
                          //     print('Image path: ${_image!.path}');
                          //   } else {
                          //
                          //   }
                          // }
                        },
                        child: Text('Purchase plan'),
                      )),
                    ],
                  );
                }),
                SizedBox(
                  height: Dimensions.paddingSizeDefault,
                ),
                Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  decoration: appCardDecoration(context),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    child: Image.asset('assets/images/qr.jpeg'),
                  ),
                ),
                SizedBox(height: 16.0),
                Text(
                  'Upload screeenshot of payment , enter amount and transaction id',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.textPrimary(context)),
                ),
                SizedBox(height: 16.0),
                GestureDetector(
                  onTap: _pickImage,
                  child: _image == null
                      ? Container(
                          height: 150,
                          width: 150,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant(context),
                            borderRadius:
                                BorderRadius.circular(Dimensions.radiusLarge),
                            border: Border.all(color: AppColors.outline(context)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined,
                                  size: 32,
                                  color: AppColors.textSecondary(context)),
                              const SizedBox(height: 6),
                              Text('Upload',
                                  style: AppTextStyles.labelMedium.copyWith(
                                      color: AppColors.textSecondary(context))),
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusLarge),
                          child: Image.file(
                            _image!,
                            height: 150,
                            width: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
                SizedBox(height: 16.0),
                TextFormField(
                  controller: _transactionIdController,
                  decoration: appInputDecoration(context,
                          prefixIcon: const Icon(Icons.tag_rounded))
                      .copyWith(labelText: 'Transaction ID'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a transaction ID';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.0),
                TextFormField(
                  keyboardType: TextInputType.number,
                  controller: _amountController,
                  decoration: appInputDecoration(context,
                          prefixIcon: const Icon(Icons.currency_rupee_rounded))
                      .copyWith(labelText: 'Enter Amount'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a amount';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.0),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Process the data
                      print('Transaction ID: ${_transactionIdController.text}');
                      if (_image == null) {
                        Fluttertoast.showToast(
                            msg: 'Upload Screen short of transaction');
                        print('Image path: ${_image!.path}');
                      } else {
                        _uploadQrImage();
                      }
                    }
                  },
                  child: Text('Upload'),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool isLoading = false;
  Future<void> _uploadQrImage() async {
    isLoading = true;
    setState(() {});
    if (_image == null) return;

    final uri = Uri.parse('${AppConstants.baseUrl}/api/v1/auth/fund_request');
    final request = http.MultipartRequest('POST', uri);

    // Add the image file to the request
    request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    var userid = Provider.of<AuthProvider>(context, listen: false).getAuthID();
    // Add other fields to the request if needed
    request.fields['user_id'] = '$userid';
    request.fields['amount'] = _amountController.text;
    request.fields['transaction_id'] = _transactionIdController.text;

    // Send the request
    final response = await request.send();
    print("object AAAArequest ${request.fields}");
    print("object AAAArequest ${request.url}");
    // print("object AAAArequest ${response.}");

    final responseData = await http.Response.fromStream(response);
    var responseMap = json.decode(responseData.body);
    print('gchcvvhvhhv11111$responseMap');
    isLoading = false;
    setState(() {});
    Fluttertoast.showToast(msg: responseMap['message']);
    if (response.statusCode == 200) {
      print('Image uploaded successfully');
      if (responseMap['status'] == true) {
        Navigator.pop(context);
      }
    } else {
      print('Image upload failed');
    }
  }
}
