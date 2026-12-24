import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/register_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/refer_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/restricted_zip_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_validation_messages.dart';
import 'package:flutter_sixvalley_ecommerce/helper/email_checker.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/location_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/auth_ui_helpers.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_password_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/social_login_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/plans/plans_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/map_location_helper.dart';
// import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

import '../../../../helper/map_location_helper.dart';
import '../../../../utill/app_constants.dart';
import '../../dashboard/dashboard_screen.dart';
import '../../more/widget/html_view_screen.dart';
import 'code_picker_widget.dart';
import 'otp_verification_screen.dart';

class SignUpWidget extends StatefulWidget {
  const SignUpWidget({Key? key}) : super(key: key);

  @override
  SignUpWidgetState createState() => SignUpWidgetState();
}

class SignUpWidgetState extends State<SignUpWidget> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _referNameController = TextEditingController();
  final TextEditingController _referalcodeController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();

  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _longController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  GlobalKey<FormState>? _formKey;

  double? lat;
  double? long;
  String? state;
  String? city;
  String? area;
  String? pincode;

  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _referalFocus = FocusNode();
  final FocusNode _zipNode = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  RegisterModel register = RegisterModel();
  bool isEmailVerified = false;

  ReferModel? _referModel;

  bool isLoading = false;

  bool _otpSent = false;
  bool _phoneVerified = false;
  String? _verifiedPhone;
  String? _verifiedOtp;
  String? _currentServerOtp;
  String? _otpInput;
  String? _otpErrorText;
  Timer? _otpTimer;
  int _otpSecondsLeft = 0;
  int _otpGeneration = 0;
  static const int _otpTimerSeconds = 60;

  @override
  void dispose() {
    _otpTimer?.cancel();
    super.dispose();
  }

  void _applyPickedLocation(PickedLocation picked) {
    setState(() {
      state = picked.state;
      city = picked.city;
      area = picked.area;
      pincode = picked.pincode;
      _addressController.text = picked.formattedAddress;
      _stateController.text = picked.state ?? '';
      _cityController.text = picked.city ?? '';
      _areaController.text = picked.area ?? '';
      _zipCodeController.text = picked.pincode ?? '';
      lat = picked.lat;
      long = picked.lng;
      _latController.text = picked.lat.toString();
      _longController.text = picked.lng.toString();
    });
  }

  void _startOtpTimer() {
    _otpTimer?.cancel();
    setState(() => _otpSecondsLeft = _otpTimerSeconds);
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_otpSecondsLeft <= 1) {
        timer.cancel();
        setState(() => _otpSecondsLeft = 0);
      } else {
        setState(() => _otpSecondsLeft--);
      }
    });
  }

  Future<void> _sendRegisterOtp({bool isResend = false}) async {
    final phone = _phoneController.text.trim();
    if (phone.length != 10) {
      showCustomSnackBar(AuthValidationMessages.enterValidPhone, context);
      return;
    }
    final result = await Provider.of<AuthProvider>(context, listen: false)
        .sendPhoneOtp(phone, 'register', isResend: isResend);
    if (!mounted) return;
    if (result.isSuccess) {
      final newOtp = (result.otp ?? '').trim();
      setState(() {
        _otpSent = true;
        _verifiedPhone = phone;
        _currentServerOtp = newOtp.length == 4 ? newOtp : null;
        _otpGeneration++;
        _otpInput = '';
        _otpErrorText = null;
        if (isResend) {
          _phoneVerified = false;
          _verifiedOtp = null;
        }
      });
      _startOtpTimer();
      showCustomSnackBar(
        AuthValidationMessages.sendOtpResult(
          result.message,
          success: true,
          isResend: isResend,
        ),
        context,
        isError: false,
      );
    } else {
      showCustomSnackBar(
        AuthValidationMessages.sendOtpResult(
          result.message,
          success: false,
          isResend: isResend,
        ),
        context,
      );
    }
  }

  Future<void> _verifyRegisterOtp() async {
    final phone = _verifiedPhone ?? _phoneController.text.trim();
    if (_otpInput == null || _otpInput!.length != 4) {
      setState(() => _otpErrorText = AuthValidationMessages.enterValidOtp);
      showCustomSnackBar(AuthValidationMessages.enterValidOtp, context);
      return;
    }
    final result = await Provider.of<AuthProvider>(context, listen: false)
        .verifyRegisterPhone(phone, _otpInput!);
    if (!mounted) return;
    if (result.isSuccess) {
      setState(() {
        _phoneVerified = true;
        _verifiedOtp = _otpInput;
        _phoneController.text = phone;
        _otpErrorText = null;
      });
      showCustomSnackBar(AuthValidationMessages.otpVerified, context,
          isError: false);
    } else {
      final error = AuthValidationMessages.otpError(result.message);
      setState(() => _otpErrorText = error);
      showCustomSnackBar(error, context);
    }
  }

  Widget _buildRegisterOtpSection(BuildContext context) {
    final hPad = AuthLayout.horizontalPadding(context);
    final primary = AuthTheme.primary(context);

    if (!_otpSent) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: hPad),
        child: Column(
          children: [
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: AuthFormStyles.phoneFormatters,
              decoration: AuthFormStyles.phoneDecoration(
                context,
                hintText: getTranslated('ENTER_MOBILE_NUMBER', context),
                prefixIcon: const Icon(Icons.phone_android_outlined),
              ),
              validator: AuthFormStyles.validatePhone,
            ),
            const SizedBox(height: 16),
            AuthPrimaryButton(
              onTap: _sendRegisterOtp,
              buttonText: getTranslated('send_otp', context) ?? 'Send OTP',
              isLoading: Provider.of<AuthProvider>(context).isLoading,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        children: [
          AuthPhoneBadge(
            phone: _verifiedPhone != null && _verifiedPhone!.length == 10
                ? '+91 ${_verifiedPhone!.substring(0, 5)} ${_verifiedPhone!.substring(5)}'
                : (_verifiedPhone ?? ''),
          ),
          const SizedBox(height: 16),
          PinCodeTextField(
            key: ValueKey('signup_otp_$_otpGeneration'),
            length: 4,
            appContext: context,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            pinTheme: AuthFormStyles.pinTheme(context),
            enableActiveFill: true,
            onChanged: (code) {
              _otpInput = code;
              if (_otpErrorText != null) {
                setState(() => _otpErrorText = null);
              }
            },
          ),
          if (_otpErrorText != null) ...[
            const SizedBox(height: 8),
            Text(
              _otpErrorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          if (_otpSecondsLeft > 0)
            Text('Resend OTP in ${_otpSecondsLeft}s')
          else
            TextButton(
              onPressed: Provider.of<AuthProvider>(context).isLoading
                  ? null
                  : () => _sendRegisterOtp(isResend: true),
              child: Text(
                'Resend OTP',
                style: TextStyle(color: primary),
              ),
            ),
          const SizedBox(height: 16),
          AuthPrimaryButton(
            onTap: _verifyRegisterOtp,
            buttonText: 'Verify OTP',
            isLoading: Provider.of<AuthProvider>(context).isLoading,
          ),
        ],
      ),
    );
  }

  Future<void> getRerferData() async {
    isLoading = true;
    setState(() {});

    final uri =
        Uri.parse('${AppConstants.baseUrl}/api/v1/auth/get_user_by_referral');
    final request = http.MultipartRequest('POST', uri);
    var userid = Provider.of<AuthProvider>(context, listen: false).getAuthID();
    // Add other fields to the request if needed
    request.fields['code'] = '${_referalcodeController.text}';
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
        _referModel = ReferModel.fromJson(responseMap);
        print('ghjgjhfgjh${_referModel?.data.name}');
        _referNameController.text = _referModel?.data.name ?? '';
        // fundList = (responseMap['data'] as List)
        //     .map((e) => FundTransactionData.fromJson(e))
        //     .toList();
        // Navigator.pop(context);

        setState(() {});
      }
    } else {
      print('Image upload failed');
    }
  }

  addUser() async {
    if (!_phoneVerified || _verifiedOtp == null) {
      showCustomSnackBar(AuthValidationMessages.verifyPhoneFirst, context);
      return;
    }
    if (_formKey!.currentState!.validate()) {
      _formKey!.currentState!.save();
      isEmailVerified = true;

      String firstName = _firstNameController.text.trim();
      String lastName = _lastNameController.text.trim();
      String email = _emailController.text.trim();
      String referal = _referalcodeController.text.trim();
      //  String zipcode = _zipCodeController.text.trim();
      String phone = _phoneController.text.trim();
      // String phoneNumber = _countryDialCode! + _phoneController.text.trim();
      String phoneNumber = _phoneController.text.trim();
      String password = _passwordController.text.trim();
      String confirmPassword = _confirmPasswordController.text.trim();
      String city = _cityController.text.trim();
      String state = _stateController.text.trim();

      if (firstName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.firstNameRequired),
          backgroundColor: Colors.red,
        ));
      } else if (lastName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.lastNameRequired),
          backgroundColor: Colors.red,
        ));
      } else if (email.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.emailRequired),
          backgroundColor: Colors.red,
        ));
      } else if (EmailChecker.isNotValid(email)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.enterValidEmail),
          backgroundColor: Colors.red,
        ));
      } else if (phone.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.phoneRequired),
          backgroundColor: Colors.red,
        ));
      } else if (phone.length != 10) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.enterValidPhone),
          backgroundColor: Colors.red,
        ));
      } else if (password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.passwordRequired),
          backgroundColor: Colors.red,
        ));
      }

      //  else if (zipcode.isEmpty) {
      //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      //     content:
      //         Text(getTranslated('ZIPCODE_FIELD_MUST_BE_REQUIRED', context)!),
      //     backgroundColor: Colors.red,
      //   ));
      // }

      else if (confirmPassword.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.confirmPasswordRequired),
          backgroundColor: Colors.red,
        ));
      } else if (password != confirmPassword) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.passwordMismatch),
          backgroundColor: Colors.red,
        ));
      }
      // else if (referal.isEmpty) {
      //   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      //     content: Text(
      //       "Referral Code Is Required",
      //       // getTranslated('PASSWORD_DID_NOT_MATCH', context)!
      //     ),
      //     backgroundColor: Colors.red,
      //   ));
      // }
      else {
        register.fName = _firstNameController.text;
        register.lName = _lastNameController.text;
        register.email = _emailController.text;
        register.friend_code = referal;
        register.phone = phoneNumber;
        register.password = _passwordController.text;
        register.zipcode = _zipCodeController.text;
        register.city = _cityController.text;
        register.state = _stateController.text;
        register.address = _addressController.text;
        register.lat = _latController.text;
        register.long = _longController.text;
        register.area = _areaController.text;
        register.otp = _verifiedOtp;
        register.phone = _verifiedPhone ?? phoneNumber;
        await Provider.of<AuthProvider>(context, listen: false)
            .registration(register, route);
      }
    } else {
      isEmailVerified = false;
    }
  }

  route(
    bool isRoute,
    String? token,
    String? tempToken,
    String? errorMessage,
  ) async {
    String phone = _countryDialCode! + _phoneController.text.trim();
    if (isRoute) {
      if (errorMessage != null && errorMessage.isNotEmpty) {
        showCustomSnackBar(errorMessage, context, isError: false);
      }
      if (Provider.of<SplashProvider>(context, listen: false)
          .configModel!
          .emailVerification!) {
        Provider.of<AuthProvider>(context, listen: false)
            .checkEmail(_emailController.text.toString(), tempToken!)
            .then((value) async {
          if (value.isSuccess) {
            Provider.of<AuthProvider>(context, listen: false)
                .updateEmail(_emailController.text.toString());
            print("verify otp-----------2");

            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => VerificationScreen(
                          tempToken,
                          '',
                          _emailController.text.toString(),
                        )),
                (route) => false);
          }
        });
      } else if (Provider.of<SplashProvider>(context, listen: false)
          .configModel!
          .phoneVerification!) {
        Provider.of<AuthProvider>(context, listen: false)
            .checkPhone(phone, tempToken!)
            .then((value) async {
          if (value.isSuccess) {
            print("verify otp-----------");

            Provider.of<AuthProvider>(context, listen: false)
                .updatePhone(phone);
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => VerificationScreen(
                          tempToken,
                          phone,
                          '',
                          otp: value.otp.toString(),
                        )),
                (route) => false);
          }
        });
      } else {
        await Provider.of<ProfileProvider>(context, listen: false)
            .getUserInfo(context);
        if (context.mounted) {}
        // Navigator.pushAndRemoveUntil(
        //     context,
        //     MaterialPageRoute(
        //         builder: (_) => PlansScreen(
        //               type: 1,
        //             )),
        //     (route) => false);
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const DashBoardScreen()),
            (route) => false);
        // Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false);
        _emailController.clear();
        _referalcodeController.clear();
        _passwordController.clear();
        _firstNameController.clear();
        _lastNameController.clear();
        _phoneController.clear();
        _confirmPasswordController.clear();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage!), backgroundColor: Colors.red));
    }
  }

  String? _countryDialCode = "+880";
  @override
  void initState() {
    super.initState();
    Provider.of<SplashProvider>(context, listen: false).configModel;
    _countryDialCode = CountryCode.fromCountryCode(
            Provider.of<SplashProvider>(context, listen: false)
                .configModel!
                .countryCode!)
        .dialCode;

    initUI();
    _formKey = GlobalKey<FormState>();
  }

  Future<void> initUI() async {
    await Provider.of<LocationProvider>(context, listen: false)
        .getRestrictedZipCode(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
          const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              if (!_phoneVerified) _buildRegisterOtpSection(context),
              if (_phoneVerified) ...[
                // for first and last name
                Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.marginSizeDefault,
                      right: Dimensions.marginSizeDefault),
                  child: Row(
                    children: [
                      Expanded(
                          child: CustomTextField(
                        hintText: getTranslated('FIRST_NAME', context),
                        textInputType: TextInputType.name,
                        focusNode: _fNameFocus,
                        nextNode: _lNameFocus,
                        isPhoneNumber: false,
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        capitalization: TextCapitalization.words,
                        controller: _firstNameController,
                      )),
                      const SizedBox(width: Dimensions.paddingSizeDefault),
                      Expanded(
                          child: CustomTextField(
                        hintText: getTranslated('LAST_NAME', context),
                        focusNode: _lNameFocus,
                        nextNode: _emailFocus,
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        capitalization: TextCapitalization.words,
                        controller: _lastNameController,
                      )),
                    ],
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.marginSizeDefault,
                      right: Dimensions.marginSizeDefault,
                      top: Dimensions.marginSizeSmall),
                  child: CustomTextField(
                    hintText: getTranslated('ENTER_YOUR_EMAIL', context),
                    prefixIcon: const Icon(Icons.email_outlined),
                    focusNode: _emailFocus,
                    nextNode: _phoneFocus,
                    textInputType: TextInputType.emailAddress,
                    controller: _emailController,
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.marginSizeDefault,
                      right: Dimensions.marginSizeDefault,
                      top: Dimensions.marginSizeSmall),
                  child: Row(children: [
                    IgnorePointer(
                      child: CodePickerWidget(
                        onChanged: (CountryCode countryCode) {
                          _countryDialCode = countryCode.dialCode;
                        },
                        initialSelection: _countryDialCode,
                        favorite: [_countryDialCode!],
                        showDropDownButton: true,
                        padding: EdgeInsets.zero,
                        showFlagMain: true,
                        textStyle: TextStyle(
                            color: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .color),
                      ),
                    ),
                    Expanded(
                        child: CustomTextField(
                      hintText: getTranslated('ENTER_MOBILE_NUMBER', context),
                      prefixIcon: const Icon(Icons.phone),
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      nextNode: _referalFocus,
                      isPhoneNumber: true,
                      isReadOnly: true,
                      textInputAction: TextInputAction.next,
                      textInputType: TextInputType.phone,
                    )),
                  ]),
                ),
                // Row(
                //   children: [
                //     Expanded(
                //       child: Container(
                //         margin: const EdgeInsets.only(
                //             left: Dimensions.marginSizeDefault,
                //             right: Dimensions.marginSizeDefault,
                //             top: Dimensions.marginSizeSmall),
                //         child: CustomTextField(
                //           hintText: getTranslated('ENTER_YOUR_REFERAl', context),
                //           prefixIcon: const Icon(Icons.discount),
                //           focusNode: _referalFocus,
                //           isPhoneNumber: true,
                //           nextNode: _zipNode,
                //           textInputType: TextInputType.phone,
                //           controller: _referalcodeController,
                //         ),
                //       ),
                //     ),
                //     InkWell(
                //         onTap: () {
                //           getRerferData();
                //         },
                //         child: Icon(Icons.search)),
                //     SizedBox(
                //       width: 10,
                //     )
                //   ],
                // ),
                //
                // Container(
                //   margin: const EdgeInsets.only(
                //       left: Dimensions.marginSizeDefault,
                //       right: Dimensions.marginSizeDefault,
                //       top: Dimensions.marginSizeSmall),
                //   child: CustomTextField(
                //     hintText: 'Refer Name',
                //     isReadOnly: true,
                //     prefixIcon: const Icon(Icons.person),
                //     // focusNode: _emailFocus,
                //     // nextNode: _phoneFocus,
                //     textInputType: TextInputType.emailAddress,
                //     controller: _referNameController,
                //   ),
                // ),

                // Padding(
                //   padding: const EdgeInsets.only(left: 20),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.start,
                //     children: [
                //       _referModel == null
                //           ? SizedBox()
                //           : Text(_referModel?.data.name ?? ''),
                //     ],
                //   ),
                // ),

                // const SizedBox(height: Dimensions.paddingSizeDefaultAddress),
                // Text(
                //   getTranslated('zip', context)!,
                //   style: robotoRegular.copyWith(color: ColorResources.getHint(context)),
                // ),
                // const SizedBox(height: Dimensions.paddingSizeSmall),
                Consumer<LocationProvider>(
                    builder: (context, locationProvider, child) {
                  return Container(
                    margin: const EdgeInsets.only(
                        left: Dimensions.marginSizeDefault,
                        right: Dimensions.marginSizeDefault,
                        top: Dimensions.marginSizeSmall),
                    decoration: BoxDecoration(
                      color: Theme.of(context).highlightColor,
                      border: Border.all(color: AppColors.outline(context)),
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          child: Container(
                            margin: const EdgeInsets.only(
                                left: Dimensions.marginSizeDefault,
                                right: Dimensions.marginSizeDefault,
                                top: Dimensions.marginSizeSmall),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 20,
                                  color: Theme.of(context).primaryColor,
                                ),
                                SizedBox(
                                  width: 12,
                                ),
                                Expanded(
                                    child: Text(
                                  _addressController.text == ''
                                      ? 'Address'
                                      : _addressController.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: _addressController.text == ''
                                        ? AppColors.textMuted(context)
                                        : AppColors.textPrimary(context),
                                  ),
                                )),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.textMuted(context),
                                ),
                              ],
                            ),
                            width: MediaQuery.sizeOf(context).width,
                            height: 50,
                            // CustomTextField(
                            //   hintText:'Address',
                            //   isReadOnly: true,
                            //   prefixIcon: const Icon(Icons.location_on_outlined),
                            //   // focusNode: _emailFocus,
                            //   // nextNode: _phoneFocus,
                            //   textInputType: TextInputType.text,
                            //   controller: _addressController,
                            // ),
                          ),
                          onTap: () {
                            MapLocationHelper.openPicker(
                              context,
                              lat: lat,
                              lng: long,
                              existingAddress: _addressController.text,
                              autoFillIfEmpty: true,
                              onPicked: _applyPickedLocation,
                            );
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) => PlacePicker(
                            //       selectInitialPosition: true,
                            //       apiKey: Platform.isAndroid
                            //           ? "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ"
                            //           : "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ",
                            //       onPlacePicked: (result) {
                            //         print(
                            //             'Full Address: ${result.formattedAddress}');
                            //
                            //         // Extract components from address
                            //         for (var component
                            //             in result.addressComponents!) {
                            //           if (component.types.contains(
                            //               'administrative_area_level_1')) {
                            //             state = component.longName; // State
                            //             _stateController.text =
                            //                 component.longName; // State
                            //           } else if (component.types
                            //               .contains('locality')) {
                            //             city = component.longName; // City
                            //             _cityController.text =
                            //                 component.longName; // City
                            //           } else if (component.types
                            //                   .contains('sublocality_level_1') ||
                            //               component.types
                            //                   .contains('neighborhood')) {
                            //             area = component.longName; // Area
                            //             _areaController.text =
                            //                 component.longName; // Area
                            //           } else if (component.types
                            //               .contains('postal_code')) {
                            //             pincode = component.longName; // Pincode
                            //             _zipCodeController.text =
                            //                 component.longName; // Pincode
                            //           }
                            //         }
                            //
                            //         print('State: $state');
                            //         print('City: $city');
                            //         print('Area: $area');
                            //         print('Pincode: $pincode');
                            //
                            //         setState(() {
                            //           _addressController.text =
                            //               result.formattedAddress.toString();
                            //           lat = result.geometry!.location.lat;
                            //           _latController.text = result
                            //               .geometry!.location.lat
                            //               .toString();
                            //           _longController.text = result
                            //               .geometry!.location.lng
                            //               .toString();
                            //         });
                            //         Navigator.of(context).pop();
                            //       },
                            //       initialPosition:
                            //           const LatLng(22.719568, 75.857727),
                            //       useCurrentLocation: true,
                            //     ),
                            //   ),
                            // );
                          },
                        ),
                        //
                        // InkWell(
                        //
                        //   child: CustomTextField(
                        //     hintText: 'Address',
                        //     textInputAction: TextInputAction.next,
                        //     focusNode: _zipNode,
                        //     nextNode: _passwordFocus,
                        //     controller: _addressController,
                        //   ),
                        //   onTap: () {
                        //     Navigator.push(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (context) => PlacePicker(
                        //           apiKey: Platform.isAndroid
                        //               ? "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ"
                        //               : "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ",
                        //           onPlacePicked: (result) {
                        //             print('Full Address: ${result.formattedAddress}');
                        //
                        //             // Extract components from address
                        //             for (var component in result.addressComponents!) {
                        //               if (component.types.contains('administrative_area_level_1')) {
                        //                 state = component.longName; // State
                        //                 _stateController.text = component.longName; // State
                        //               } else if (component.types.contains('locality')) {
                        //                 city = component.longName; // City
                        //                 _cityController.text = component.longName; // City
                        //               } else if (component.types.contains('sublocality_level_1') ||
                        //                   component.types.contains('neighborhood')) {
                        //                 area = component.longName; // Area
                        //                 _areaController.text = component.longName; // Area
                        //               } else if (component.types.contains('postal_code')) {
                        //                 pincode = component.longName; // Pincode
                        //                 _zipCodeController.text = component.longName; // Pincode
                        //               }
                        //             }
                        //
                        //             print('State: $state');
                        //             print('City: $city');
                        //             print('Area: $area');
                        //             print('Pincode: $pincode');
                        //
                        //             setState(() {
                        //               _addressController.text = result.formattedAddress.toString();
                        //               lat = result.geometry!.location.lat;
                        //               _latController.text = result.geometry!.location.lat.toString();
                        //               _longController.text = result.geometry!.location.lng.toString();
                        //             });
                        //             Navigator.of(context).pop();
                        //           },
                        //           initialPosition: const LatLng(22.719568, 75.857727),
                        //           useCurrentLocation: true,
                        //         ),
                        //       ),
                        //     );
                        //   },
                        // )
                        // Provider.of<LocationProvider>(context, listen: false)
                        //             .registerZipList
                        //             .length ==
                        //         0
                        //     ? CustomTextField(
                        //         hintText: getTranslated('zip', context),
                        //         textInputAction: TextInputAction.next,
                        //         focusNode: _zipNode,
                        //         nextNode: _passwordFocus,
                        //         controller: _zipCodeController,
                        //       )
                        //     : Row(
                        //         children: [
                        //           Expanded(
                        //             child: DropdownButtonHideUnderline(
                        //               child: DropdownButton2<RegisterZipModel>(
                        //                 isExpanded: true,
                        //                 hint: Text(
                        //                   'Select Zip Code',
                        //                   style: TextStyle(
                        //                     fontSize: 14,
                        //                     color: Theme.of(context).hintColor,
                        //                   ),
                        //                 ),
                        //                 items: locationProvider.registerZipList
                        //                     .map((item) => DropdownMenuItem(
                        //                           value: item,
                        //                           child: Text(
                        //                             item.zipcode ?? '',
                        //                             style: const TextStyle(
                        //                               fontSize: 14,
                        //                             ),
                        //                           ),
                        //                         ))
                        //                     .toList(),
                        //                 value: locationProvider.selectedZip,
                        //                 onChanged: (value) {
                        //                   setState(() async {
                        //                     locationProvider.selectedZip = value;
                        //                     _zipCodeController.text =
                        //                         value?.zipcode ?? '';
                        //
                        //                     _zipCodeController.text =
                        //                         value!.zipcode!;
                        //
                        //                     await Provider.of<LocationProvider>(
                        //                             context,
                        //                             listen: false)
                        //                         .getDeliveryRestrictedCityByZip(
                        //                             context, value.id!);
                        //
                        //                     if (Provider.of<LocationProvider>(
                        //                                 context,
                        //                                 listen: false)
                        //                             .stateCityData !=
                        //                         null) {
                        //                       _stateController.text =
                        //                           Provider.of<LocationProvider>(
                        //                                   context,
                        //                                   listen: false)
                        //                               .stateCityData!
                        //                               .data!
                        //                               .state
                        //                               .toString();
                        //                       _cityController.text =
                        //                           Provider.of<LocationProvider>(
                        //                                   context,
                        //                                   listen: false)
                        //                               .stateCityData!
                        //                               .data!
                        //                               .city
                        //                               .toString();
                        //                     }
                        //                   });
                        //                 },
                        //                 buttonStyleData: const ButtonStyleData(
                        //                   padding: EdgeInsets.symmetric(
                        //                       horizontal: 16),
                        //                   height: 40,
                        //                   width: 200,
                        //                 ),
                        //                 dropdownStyleData:
                        //                     const DropdownStyleData(
                        //                   maxHeight: 200,
                        //                 ),
                        //                 menuItemStyleData:
                        //                     const MenuItemStyleData(
                        //                   height: 40,
                        //                 ),
                        //                 dropdownSearchData: DropdownSearchData(
                        //                   searchController: searchController,
                        //                   searchInnerWidgetHeight: 50,
                        //                   // searchInnerWidget: Container(
                        //                   //   height: 55,
                        //                   //   padding: const EdgeInsets.only(
                        //                   //     top: 8,
                        //                   //     bottom: 4,
                        //                   //     right: 8,
                        //                   //     left: 8,
                        //                   //   ),
                        //                   //   child: Container(
                        //                   //     height: 50,
                        //                   //     child: Expanded(
                        //                   //       child: TextFormField(
                        //                   //         keyboardType:
                        //                   //             TextInputType.number,
                        //                   //         expands: true,
                        //                   //         maxLines: null,
                        //                   //         maxLength: 6,
                        //                   //         controller: searchController,
                        //                   //         decoration: InputDecoration(
                        //                   //           isDense: true,
                        //                   //           contentPadding:
                        //                   //               const EdgeInsets
                        //                   //                   .symmetric(
                        //                   //             horizontal: 10,
                        //                   //             vertical: 8,
                        //                   //           ),
                        //                   //           hintText:
                        //                   //               'Search for zipcode...',
                        //                   //           hintStyle: const TextStyle(
                        //                   //               fontSize: 12),
                        //                   //           counterText: '',
                        //                   //           counterStyle:
                        //                   //               TextStyle(fontSize: 0),
                        //                   //           border: OutlineInputBorder(
                        //                   //             borderRadius:
                        //                   //                 BorderRadius.circular(
                        //                   //                     8),
                        //                   //           ),
                        //                   //         ),
                        //                   //       ),
                        //                   //     ),
                        //                   //   ),
                        //                   // ),
                        //
                        //                   searchInnerWidget: Container(
                        //                     height: 55,
                        //                     padding: const EdgeInsets.only(
                        //                       top: 8,
                        //                       bottom: 4,
                        //                       right: 8,
                        //                       left: 8,
                        //                     ),
                        //                     child: Column(
                        //                       children: [
                        //                         Expanded(
                        //                           child: TextFormField(
                        //                             keyboardType:
                        //                                 TextInputType.number,
                        //                             expands: true,
                        //                             maxLines: null,
                        //                             maxLength: 6,
                        //                             controller: searchController,
                        //                             decoration: InputDecoration(
                        //                               isDense: true,
                        //                               contentPadding:
                        //                                   const EdgeInsets
                        //                                       .symmetric(
                        //                                 horizontal: 10,
                        //                                 vertical: 8,
                        //                               ),
                        //                               hintText:
                        //                                   'Search for zipcode...',
                        //                               hintStyle: const TextStyle(
                        //                                   fontSize: 12),
                        //                               counterText: '',
                        //                               counterStyle:
                        //                                   TextStyle(fontSize: 0),
                        //                               border: OutlineInputBorder(
                        //                                 borderRadius:
                        //                                     BorderRadius.circular(
                        //                                         8),
                        //                               ),
                        //                             ),
                        //                           ),
                        //                         ),
                        //                       ],
                        //                     ),
                        //                   ),
                        //
                        //                   searchMatchFn: (item, searchValue) {
                        //                     return item.value!.zipcode
                        //                         .toString()
                        //                         .contains(searchValue);
                        //                   },
                        //                 ),
                        //                 //This to clear the search value when you close the menu
                        //                 onMenuStateChange: (isOpen) {
                        //                   if (!isOpen) {
                        //                     searchController.clear();
                        //                   }
                        //                 },
                        //               ),
                        //             ),
                        //           ),
                        //         ],
                        //       ),
                        // Padding(
                        //     padding: const EdgeInsets.only(right: 10),
                        //     child: Container(
                        //       height: 60,
                        //       decoration: BoxDecoration(
                        //         border: Border.all(
                        //             color:
                        //                 Color.fromARGB(255, 204, 204, 204)),
                        //         borderRadius: BorderRadius.circular(8),
                        //       ),
                        //       child: DropdownButtonHideUnderline(
                        //         child: DropdownButton2<RegisterZipModel>(
                        //           isExpanded: true,
                        //           hint: Text(
                        //             'Select Zip Code',
                        //             style: TextStyle(
                        //               fontSize: 14,
                        //               color: Theme.of(context).hintColor,
                        //               fontWeight: FontWeight.bold,
                        //             ),
                        //           ),
                        //           items: [
                        //             DropdownMenuItem(
                        //               enabled: false,
                        //               child: Container(
                        //                 padding: EdgeInsets.all(8.0),
                        //                 child: TextField(
                        //                   controller: searchController,
                        //                   decoration: InputDecoration(
                        //                     hintText: 'Search',
                        //                     border: OutlineInputBorder(
                        //                       borderRadius:
                        //                           BorderRadius.circular(8.0),
                        //                     ),
                        //                   ),
                        //                   onChanged: (value) {
                        //                     // Filter the list based on the search query
                        //                     setState(() {
                        //                       locationProvider
                        //                               .filteredZipList =
                        //                           locationProvider
                        //                               .registerZipList
                        //                               .where((zip) {
                        //                         return zip.zipcode!
                        //                             .toLowerCase()
                        //                             .contains(
                        //                                 value.toLowerCase());
                        //                       }).toList();
                        //                     });
                        //                   },
                        //                 ),
                        //               ),
                        //             ),
                        //             ...locationProvider.filteredZipList
                        //                 .map((RegisterZipModel zip) {
                        //               return DropdownMenuItem(
                        //                 value: zip,
                        //                 child: Text(
                        //                   zip.zipcode!,
                        //                   style:
                        //                       const TextStyle(fontSize: 14),
                        //                 ),
                        //               );
                        //             }).toList(),
                        //           ],
                        //           value: locationProvider.selectedZip,
                        //           onChanged:
                        //               (RegisterZipModel? newValue) async {
                        //             setState(() {
                        //               locationProvider.selectedZip = newValue;
                        //             });
                        //
                        //             if (newValue != null) {
                        //               _zipCodeController.text =
                        //                   newValue.zipcode!;
                        //
                        //               await Provider.of<LocationProvider>(
                        //                       context,
                        //                       listen: false)
                        //                   .getDeliveryRestrictedCityByZip(
                        //                       context, newValue.id!);
                        //
                        //               if (Provider.of<LocationProvider>(
                        //                           context,
                        //                           listen: false)
                        //                       .stateCityData !=
                        //                   null) {
                        //                 _stateController.text =
                        //                     Provider.of<LocationProvider>(
                        //                             context,
                        //                             listen: false)
                        //                         .stateCityData!
                        //                         .data!
                        //                         .state
                        //                         .toString();
                        //                 _cityController.text =
                        //                     Provider.of<LocationProvider>(
                        //                             context,
                        //                             listen: false)
                        //                         .stateCityData!
                        //                         .data!
                        //                         .city
                        //                         .toString();
                        //               }
                        //             }
                        //           },
                        //           buttonStyleData: const ButtonStyleData(
                        //             padding:
                        //                 EdgeInsets.symmetric(horizontal: 16),
                        //             height: 40,
                        //             width: double.infinity,
                        //           ),
                        //           dropdownStyleData: const DropdownStyleData(
                        //             maxHeight: 500,
                        //           ),
                        //           menuItemStyleData: const MenuItemStyleData(
                        //             height: 40,
                        //           ),
                        //           onMenuStateChange: (isOpen) {
                        //             if (!isOpen) {
                        //               // searchController.clear();
                        //               // setState(() {
                        //               //   locationProvider.filteredZipList =
                        //               //       locationProvider.registerZipList;
                        //               // });
                        //
                        //               if (!isOpen) {
                        //                 searchController.clear();
                        //                 locationProvider.filterVendors(
                        //                     searchController.text);
                        //               }
                        //             }
                        //           },
                        //         ),
                        //       ),
                        //     ),
                        //   ),

                        // Padding(
                        //         padding:
                        //             const EdgeInsets.symmetric(horizontal: 8.0),
                        //         child: DropdownSearch<RegisterZipModel>(
                        //           items: locationProvider.registerZipList,
                        //           itemAsString: (RegisterZipModel u) =>
                        //               u.zipcode!,
                        //           onChanged: (value) async {
                        //             _zipCodeController.text = value!.zipcode!;
                        //
                        //             await Provider.of<LocationProvider>(context,
                        //                     listen: false)
                        //                 .getDeliveryRestrictedCityByZip(
                        //                     context, value.id!);
                        //
                        //             if (Provider.of<LocationProvider>(context,
                        //                         listen: false)
                        //                     .stateCityData !=
                        //                 null) {
                        //               _stateController.text =
                        //                   Provider.of<LocationProvider>(context,
                        //                           listen: false)
                        //                       .stateCityData!
                        //                       .data!
                        //                       .state
                        //                       .toString();
                        //               _cityController.text =
                        //                   Provider.of<LocationProvider>(context,
                        //                           listen: false)
                        //                       .stateCityData!
                        //                       .data!
                        //                       .city
                        //                       .toString();
                        //             }
                        //           },
                        //           dropdownDecoratorProps:
                        //               const DropDownDecoratorProps(
                        //             dropdownSearchDecoration: InputDecoration(
                        //                 labelText: "zip",
                        //                 border: InputBorder.none),
                        //           ),
                        //         ),
                        //       ),
                      ],
                    ),
                  );
                }),

                Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.marginSizeDefault,
                      right: Dimensions.marginSizeDefault,
                      top: Dimensions.marginSizeSmall),
                  child: CustomTextField(
                    hintText: getTranslated('ENTER_YOUR_STATE', context),
                    isReadOnly: true,
                    prefixIcon: const Icon(Icons.map_outlined),
                    textInputType: TextInputType.text,
                    controller: _stateController,
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.marginSizeDefault,
                      right: Dimensions.marginSizeDefault,
                      top: Dimensions.marginSizeSmall),
                  child: CustomTextField(
                    isReadOnly: true,
                    hintText: getTranslated('ENTER_YOUR_CITY', context),
                    prefixIcon: const Icon(Icons.location_city_outlined),
                    textInputType: TextInputType.text,
                    controller: _cityController,
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.marginSizeDefault,
                      right: Dimensions.marginSizeDefault,
                      top: Dimensions.marginSizeSmall),
                  child: CustomPasswordTextField(
                    hintTxt: getTranslated('PASSWORD', context),
                    prefixIcon: const Icon(Icons.lock_open_outlined),
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    nextNode: _confirmPasswordFocus,
                    textInputAction: TextInputAction.next,
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.marginSizeDefault,
                      right: Dimensions.marginSizeDefault,
                      top: Dimensions.marginSizeSmall),
                  child: CustomPasswordTextField(
                    hintTxt: getTranslated('RE_ENTER_PASSWORD', context),
                    prefixIcon: const Icon(Icons.lock_open_outlined),
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocus,
                    textInputAction: TextInputAction.done,
                  ),
                ),
              ],
            ],
          ),
        ),

        if (_phoneVerified)
          Container(
            margin: const EdgeInsets.only(
                left: Dimensions.marginSizeLarge,
                right: Dimensions.marginSizeLarge,
                bottom: Dimensions.marginSizeLarge,
                top: Dimensions.marginSizeLarge),
            child: Provider.of<AuthProvider>(context).isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  )
                : CustomButton(
                    onTap: addUser,
                    buttonText: getTranslated('SIGN_UP', context)),
          ),

        const SocialLoginWidget(),
        Padding(
          padding: EdgeInsets.symmetric(vertical: Dimensions.fontSizeDefault),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HtmlViewScreen(
                        title: getTranslated('terms_condition', context),
                        configKey: 'terms_&_conditions',
                        url: Provider.of<SplashProvider>(context,
                                listen: false)
                            .configModel!
                            .termsConditions,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Text(
                    getTranslated('terms_condition', context)!,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              Text(
                '&',
                style: TextStyle(color: Theme.of(context).hintColor),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HtmlViewScreen(
                        title: getTranslated('privacy_policy', context),
                        configKey: 'privacy_policy',
                        url: Provider.of<SplashProvider>(context,
                                listen: false)
                            .configModel!
                            .privacyPolicy,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Text(
                    getTranslated('privacy_policy', context)!,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // for skip for now
        Provider.of<AuthProvider>(context).isLoading
            ? const SizedBox()
            : Center(
                child: Column(
                children: [
                  //       Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       children: [
                  //         TextButton(
                  //             onPressed: () => Navigator.pushReplacement(
                  //                 context,
                  //                 MaterialPageRoute(
                  //                     builder: (_) => const DashBoardScreen())),
                  //             child: Text(getTranslated('SKIP_FOR_NOW', context)!,
                  //                 style: titilliumRegular.copyWith(
                  //                     fontSize: Dimensions.fontSizeDefault,
                  //                     color: ColorResources.getPrimary(context)))),
                  //         Icon(
                  //           Icons.arrow_forward,
                  //           size: 15,
                  //           color: Theme.of(context).primaryColor,
                  //         )
                  //       ],
                  // ),
                ],
              )),
      ],
    );
  }
}
