import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/login_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_validation_messages.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/auth_ui_helpers.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/mobile_verify_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/plans/plans_screen.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

import 'otp_verification_screen.dart';

class SignInWithOTPWidget extends StatefulWidget {
  const SignInWithOTPWidget({Key? key}) : super(key: key);

  @override
  SignInWithOTPWidgetState createState() => SignInWithOTPWidgetState();
}

class SignInWithOTPWidgetState extends State<SignInWithOTPWidget> {
  static const int _otpTimerSeconds = 60;

  TextEditingController? _phoneController;
  GlobalKey<FormState>? _formKeyLogin;
  Timer? _otpTimer;
  int _otpSecondsLeft = 0;
  int _otpGeneration = 0;
  String? _currentServerOtp;
  String? _otpErrorText;
  String? _verifiedPhone;

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();
    _phoneController = TextEditingController();
    _phoneController!.text =
        Provider.of<AuthProvider>(context, listen: false).getUserEmail();
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    _phoneController?.dispose();
    super.dispose();
  }

  final FocusNode _emailNode = FocusNode();
  LoginWithOtpModel loginBody = LoginWithOtpModel();
  int? _lastAuthTabIndex;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabIndex = Provider.of<AuthProvider>(context).selectedIndex;
    if (_lastAuthTabIndex == 1 && tabIndex != 1 && isOtpReceived) {
      _resetOtpState();
    }
    _lastAuthTabIndex = tabIndex;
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

  void _resetOtpState() {
    _otpTimer?.cancel();
    setState(() {
      isOtpReceived = false;
      otp = '';
      _otpSecondsLeft = 0;
      _currentServerOtp = null;
      _otpErrorText = null;
      _verifiedPhone = null;
    });
  }

  String _formatPhoneDisplay(String phone) {
    if (phone.length == 10) {
      return '+91 ${phone.substring(0, 5)} ${phone.substring(5)}';
    }
    return phone;
  }

  void loginUser() async {
    if (!_formKeyLogin!.currentState!.validate()) return;
    _formKeyLogin!.currentState!.save();

    final String phone =
        (_verifiedPhone ?? _phoneController!.text).trim();
    if (phone.length != 10) {
      showCustomSnackBar(AuthValidationMessages.enterValidPhone, context);
      return;
    }

    if (!isOtpReceived) {
      await getOtpFromMobileNumber();
      return;
    }

    if (otp == null || otp!.length != 4) {
      setState(() => _otpErrorText = AuthValidationMessages.enterValidOtp);
      showCustomSnackBar(AuthValidationMessages.enterValidOtp, context);
      return;
    }

    setState(() => _otpErrorText = null);
    loginBody.phone = phone;
    loginBody.otp = otp?.trim();
    await Provider.of<AuthProvider>(context, listen: false)
        .loginWithOtp(loginBody, route);
  }

  route(bool isRoute, String? token, String? temporaryToken,
      String? errorMessage, bool isPurchase) async {
    if (isRoute) {
      if (token == null || token.isEmpty) {
        if (Provider.of<SplashProvider>(context, listen: false)
            .configModel!
            .emailVerification!) {
          Provider.of<AuthProvider>(context, listen: false)
              .checkEmail(_phoneController!.text.toString(), temporaryToken!)
              .then((value) async {
            if (value.isSuccess) {
              Provider.of<AuthProvider>(context, listen: false)
                  .updateEmail(_phoneController!.text.toString());
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) => VerificationScreen(temporaryToken, '',
                          _phoneController!.text.toString())),
                  (route) => false);
            }
          });
        } else if (Provider.of<SplashProvider>(context, listen: false)
            .configModel!
            .phoneVerification!) {
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                  builder: (_) => MobileVerificationScreen(temporaryToken!)),
              (route) => false);
        }
      } else {
        final successMsg = errorMessage?.trim();
        if (successMsg != null && successMsg.isNotEmpty) {
          showCustomSnackBar(successMsg, context, isError: false);
        }
        if (isPurchase) {
          await Provider.of<ProfileProvider>(context, listen: false)
              .getUserInfo(context);
          if (context.mounted) {}
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const DashBoardScreen()),
              (route) => false);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Please Purchase plan'),
              backgroundColor: Colors.red));
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => PlansScreen()),
              (route) => false);
        }
      }
    } else {
      final displayMsg = AuthValidationMessages.otpError(
        (errorMessage ?? '').trim().isNotEmpty
            ? errorMessage
            : AuthValidationMessages.loginFailed,
      );
      setState(() => _otpErrorText = displayMsg);
      showCustomSnackBar(displayMsg, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPad = AuthLayout.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Form(
        key: _formKeyLogin,
        child: ListView(
          padding: EdgeInsets.only(
            top: 4,
            bottom: AuthLayout.isCompact(context) ? 12 : 16,
          ),
          physics: const BouncingScrollPhysics(),
          children: [
            if (!isOtpReceived)
              _buildPhoneInput(context)
            else
              _buildOtpSection(context),
            AuthPrimaryButton(
              onTap: loginUser,
              buttonText: isOtpReceived
                  ? getTranslated('SIGN_IN', context)!
                  : getTranslated('send_otp', context)!,
              isLoading: Provider.of<AuthProvider>(context).isLoading,
            ),
          ],
        ),
      ),
    );
  }

  String? otp;
  bool isOtpReceived = false;

  Widget _buildPhoneInput(BuildContext context) {
    return TextFormField(
        controller: _phoneController,
        focusNode: _emailNode,
        keyboardType: TextInputType.phone,
        inputFormatters: AuthFormStyles.phoneFormatters,
        decoration: AuthFormStyles.phoneDecoration(
          context,
          hintText: getTranslated('enter_phone_number', context) ??
              getTranslated('ENTER_YOUR_EMAIL_or_mobile', context),
          prefixIcon: const Icon(Icons.phone_android_outlined),
        ),
        validator: AuthFormStyles.validatePhone,
    );
  }

  Widget _buildOtpSection(BuildContext context) {
    final phone = _formatPhoneDisplay(
      _verifiedPhone ?? _phoneController!.text.trim(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AuthPhoneBadge(phone: phone),
        const SizedBox(height: 20),
        if (_currentServerOtp != null && _currentServerOtp!.length == 4) ...[
          AuthOtpDisplayBox(otp: _currentServerOtp!),
          const SizedBox(height: 18),
        ],
        Text(
          'Enter OTP',
          style: titilliumSemiBold.copyWith(
            fontSize: Dimensions.fontSizeDefault,
          ),
        ),
        const SizedBox(height: 12),
        otpLayout(),
        if (_otpErrorText != null) ...[
          const SizedBox(height: 8),
          Text(
            _otpErrorText!,
            textAlign: TextAlign.center,
            style: titilliumRegular.copyWith(color: Colors.red),
          ),
        ],
        Center(child: _buildOtpTimerRow(context)),
      ],
    );
  }

  Widget _buildOtpTimerRow(BuildContext context) {
    final primary = AuthTheme.primary(context);
    if (_otpSecondsLeft > 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: ColorResources.getGrey(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Resend OTP in ${_otpSecondsLeft}s',
            style: titilliumRegular.copyWith(
              color: ColorResources.getHint(context),
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextButton(
        onPressed: Provider.of<AuthProvider>(context).isLoading
            ? null
            : () async {
                await getOtpFromMobileNumber(isResend: true);
              },
        child: Text(
          'Resend OTP',
          style: titilliumSemiBold.copyWith(color: primary),
        ),
      ),
    );
  }

  Widget otpLayout() {
    return Center(
      child: PinCodeTextField(
        key: ValueKey('login_otp_$_otpGeneration'),
        length: 4,
        appContext: context,
        obscureText: false,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        animationType: AnimationType.fade,
        textStyle: titilliumSemiBold.copyWith(fontSize: 20),
        pinTheme: PinTheme(
          shape: PinCodeFieldShape.box,
          fieldHeight: 52,
          fieldWidth: 48,
          borderRadius: BorderRadius.circular(12),
          selectedColor: Theme.of(context).primaryColor,
          selectedFillColor: Colors.white,
          inactiveFillColor: ColorResources.getGrey(context),
          inactiveColor: Colors.grey.shade300,
          activeColor: Theme.of(context).primaryColor,
          activeFillColor: Colors.white,
        ),
        animationDuration: const Duration(milliseconds: 300),
        backgroundColor: Colors.transparent,
        enableActiveFill: true,
        onChanged: (code) {
          otp = code;
          if (_otpErrorText != null) {
            setState(() => _otpErrorText = null);
          }
        },
        beforeTextPaste: (text) {
          if (text == null || text.isEmpty) return false;
          return RegExp(r'^\d+$').hasMatch(text);
        },
      ),
    );
  }

  Future<void> getOtpFromMobileNumber({bool isResend = false}) async {
    final phone = (_verifiedPhone ?? _phoneController!.text).trim();
    if (phone.length != 10) {
      showCustomSnackBar(AuthValidationMessages.enterValidPhone, context);
      return;
    }

    final result = await Provider.of<AuthProvider>(context, listen: false)
        .sendPhoneOtp(phone, 'login', isResend: isResend);

    if (!mounted) return;

    if (result.isSuccess) {
      final newOtp = (result.otp ?? '').trim();
      setState(() {
        isOtpReceived = true;
        _verifiedPhone = phone;
        _currentServerOtp = newOtp.length == 4 ? newOtp : null;
        _otpGeneration++;
        otp = '';
        _otpErrorText = null;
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
      if (!isResend) _resetOtpState();
    }
  }
}
