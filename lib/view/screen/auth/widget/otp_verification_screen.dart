import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/response_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_validation_messages.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/auth_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/auth_ui_helpers.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/reset_password_widget.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class VerificationScreen extends StatefulWidget {
  final String? otp;
  final String tempToken;
  final String mobileNumber;
  final String? email;
  final bool fromForgetPassword;
  const VerificationScreen(this.tempToken, this.mobileNumber, this.email,
      {Key? key, this.fromForgetPassword = false, this.otp})
      : super(key: key);

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const int _otpTimerSeconds = 60;

  Timer? _otpTimer;
  int _otpSecondsLeft = 0;
  String? _otpErrorText;

  @override
  void initState() {
    super.initState();
    _startOtpTimer();
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    super.dispose();
  }

  void _startOtpTimer() {
    _otpTimer?.cancel();
    setState(() => _otpSecondsLeft = _otpTimerSeconds);
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_otpSecondsLeft <= 1) {
        timer.cancel();
        if (mounted) setState(() => _otpSecondsLeft = 0);
      } else if (mounted) {
        setState(() => _otpSecondsLeft--);
      }
    });
  }

  bool get _isEmailFlow =>
      widget.email != null && widget.email!.trim().isNotEmpty;

  String _formatPhoneDisplay(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      final local = digits.substring(digits.length - 10);
      return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
    }
    return phone;
  }

  void _showOtpError(String? message) {
    final text = AuthValidationMessages.otpError(message);
    setState(() => _otpErrorText = text);
    showCustomSnackBar(text, context);
  }

  void _clearOtpError() {
    if (_otpErrorText != null) {
      setState(() => _otpErrorText = null);
    }
  }

  Future<void> _handleResend() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isPhoneNumberVerificationButtonLoading) return;

    ResponseModel result;
    if (widget.fromForgetPassword) {
      result = await auth.forgetPassword(widget.mobileNumber);
    } else if (_isEmailFlow) {
      result = await auth.checkEmail(widget.email!, widget.tempToken,
          resendOtp: true);
    } else {
      result = await auth.checkPhone(widget.mobileNumber, widget.tempToken,
          fromResend: true);
    }

    if (!mounted) return;

    if (result.isSuccess) {
      _clearOtpError();
      auth.updateVerificationCode('');
      _startOtpTimer();
      showCustomSnackBar(
        AuthValidationMessages.sendOtpResult(result.message, success: true),
        context,
        isError: false,
      );
    } else {
      showCustomSnackBar(
        AuthValidationMessages.sendOtpResult(result.message, success: false),
        context,
      );
    }
  }

  Future<void> _handleVerify() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final code = auth.verificationCode.trim();

    if (code.length != 4) {
      _showOtpError(AuthValidationMessages.enterValidOtp);
      return;
    }

    final phoneVerification = Provider.of<SplashProvider>(context, listen: false)
            .configModel!
            .forgetPasswordVerification ==
        'phone';

    if (phoneVerification && widget.fromForgetPassword) {
      final value = await auth.verifyOtp(widget.mobileNumber);
      if (!mounted) return;
      if (value.isSuccess) {
        _clearOtpError();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => ResetPasswordWidget(
              mobileNumber: widget.mobileNumber,
              otp: code,
            ),
          ),
          (route) => false,
        );
      } else {
        _showOtpError(value.message);
      }
      return;
    }

    if (Provider.of<SplashProvider>(context, listen: false)
        .configModel!
        .phoneVerification!) {
      final value =
          await auth.verifyPhone(widget.mobileNumber, widget.tempToken);
      if (!mounted) return;
      if (value.isSuccess) {
        _clearOtpError();
        showCustomSnackBar(
          value.message ??
              getTranslated('sign_up_successfully_now_login', context)!,
          context,
          isError: false,
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const AuthScreen(initialPage: 0),
          ),
          (route) => false,
        );
      } else {
        _showOtpError(value.message);
      }
    } else {
      final value =
          await auth.verifyEmail(widget.email!, widget.tempToken);
      if (!mounted) return;
      if (value.isSuccess) {
        _clearOtpError();
        showCustomSnackBar(
          value.message ??
              getTranslated('sign_up_successfully_now_login', context)!,
          context,
          isError: false,
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const AuthScreen(initialPage: 0),
          ),
          (route) => false,
        );
      } else {
        _showOtpError(value.message);
      }
    }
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
        onPressed:
            Provider.of<AuthProvider>(context).isPhoneNumberVerificationButtonLoading
                ? null
                : _handleResend,
        child: Text(
          getTranslated('resend_code', context) ?? 'Resend OTP',
          style: titilliumSemiBold.copyWith(color: primary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hPad = AuthLayout.horizontalPadding(context);
    final primary = AuthTheme.primary(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeaderSection(
              title: getTranslated('verify', context) ?? 'Verify OTP',
              subtitle: _isEmailFlow
                  ? 'Enter the code sent to your email'
                  : 'Enter the code sent to your number',
              onBack: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(initialPage: 0),
                  ),
                  (route) => false,
                );
              },
            ),
            SizedBox(height: AuthLayout.headerCardGap(context)),
            Expanded(
              child: AuthBodyCard(
                child: Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return ListView(
                      padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 20),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        if (_isEmailFlow)
                          Text(
                            widget.email!,
                            textAlign: TextAlign.center,
                            style: titilliumSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: primary,
                            ),
                          )
                        else
                          AuthPhoneBadge(
                            phone: _formatPhoneDisplay(widget.mobileNumber),
                          ),
                        const SizedBox(height: 20),
                        Text(
                          getTranslated('please_enter_4_digit_code', context) ??
                              'Enter OTP',
                          textAlign: TextAlign.center,
                          style: titilliumSemiBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                          ),
                        ),
                        const SizedBox(height: 12),
                        PinCodeTextField(
                          length: 4,
                          appContext: context,
                          obscureText: false,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          animationType: AnimationType.fade,
                          textStyle: titilliumSemiBold.copyWith(fontSize: 20),
                          pinTheme: PinTheme(
                            shape: PinCodeFieldShape.box,
                            fieldHeight: 52,
                            fieldWidth: 48,
                            borderRadius: BorderRadius.circular(12),
                            selectedColor: primary,
                            selectedFillColor: Colors.white,
                            inactiveFillColor: ColorResources.getGrey(context),
                            inactiveColor: Colors.grey.shade300,
                            activeColor: primary,
                            activeFillColor: Colors.white,
                          ),
                          animationDuration:
                              const Duration(milliseconds: 300),
                          backgroundColor: Colors.transparent,
                          enableActiveFill: true,
                          onChanged: (code) {
                            authProvider.updateVerificationCode(code);
                            _clearOtpError();
                          },
                          beforeTextPaste: (text) {
                            if (text == null || text.isEmpty) return false;
                            return RegExp(r'^\d+$').hasMatch(text);
                          },
                        ),
                        if (_otpErrorText != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _otpErrorText!,
                            textAlign: TextAlign.center,
                            style: titilliumRegular.copyWith(color: Colors.red),
                          ),
                        ],
                        Center(child: _buildOtpTimerRow(context)),
                        AuthPrimaryButton(
                          onTap: _handleVerify,
                          buttonText:
                              getTranslated('verify', context) ?? 'Verify OTP',
                          isLoading:
                              authProvider.isPhoneNumberVerificationButtonLoading,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
