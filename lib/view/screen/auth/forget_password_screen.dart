import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_validation_messages.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/animated_custom_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/my_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/auth_ui_helpers.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/code_picker_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/otp_verification_screen.dart';
import 'package:provider/provider.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final FocusNode _numberFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _countryDialCode = '+880';

  @override
  void initState() {
    super.initState();
    _countryDialCode = CountryCode.fromCountryCode(
            Provider.of<SplashProvider>(context, listen: false)
                .configModel!
                .countryCode!)
        .dialCode;
  }

  @override
  Widget build(BuildContext context) {
    final splash = Provider.of<SplashProvider>(context, listen: false);
    final isPhoneReset =
        splash.configModel!.forgetPasswordVerification == 'phone';

    return Scaffold(
      backgroundColor: AppColors.background(context),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeaderSection(
              title: getTranslated('FORGET_PASSWORD', context)!,
              subtitle: 'We will help you reset it',
              onBack: () => Navigator.pop(context),
            ),
            SizedBox(height: AuthLayout.headerCardGap(context)),
            Expanded(
              child: AuthBodyCard(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 20),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      Text(
                        isPhoneReset
                            ? getTranslated(
                                'enter_phone_number_for_password_reset',
                                context)!
                            : getTranslated(
                                'enter_email_for_password_reset', context)!,
                        style: titilliumRegular.copyWith(
                          color: Theme.of(context).hintColor,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),
                      if (isPhoneReset)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CodePickerWidget(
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
                                    .color,
                              ),
                            ),
                            Expanded(
                              child: TextFormField(
                                controller: _numberController,
                                focusNode: _numberFocus,
                                keyboardType: TextInputType.phone,
                                inputFormatters: AuthFormStyles.phoneFormatters,
                                decoration: AuthFormStyles.phoneDecoration(
                                  context,
                                  hintText:
                                      getTranslated('number_hint', context),
                                ),
                                validator: AuthFormStyles.validatePhone,
                              ),
                            ),
                          ],
                        )
                      else
                        CustomTextField(
                          controller: _controller,
                          hintText: getTranslated('ENTER_YOUR_EMAIL', context),
                          textInputAction: TextInputAction.done,
                          textInputType: TextInputType.emailAddress,
                        ),
                      AuthPrimaryButton(
                        onTap: _onSubmit,
                        buttonText: isPhoneReset
                            ? getTranslated('send_otp', context)!
                            : getTranslated('send_email', context)!,
                        isLoading:
                            Provider.of<AuthProvider>(context).isLoading,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSubmit() async {
    final splash = Provider.of<SplashProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isPhoneReset =
        splash.configModel!.forgetPasswordVerification == 'phone';

    if (isPhoneReset) {
      if (!_formKey.currentState!.validate()) return;
      final phone = _numberController.text.trim();
      final value =
          await authProvider.forgetPassword(_countryDialCode! + phone);
      if (!mounted) return;

      if (value.isSuccess) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => VerificationScreen(
              '',
              _countryDialCode! + phone,
              '',
              fromForgetPassword: true,
            ),
          ),
          (route) => false,
        );
      } else {
        showCustomSnackBar(
          AuthValidationMessages.sendOtpResult(value.message, success: false),
          context,
        );
      }
      return;
    }

    final email = _controller.text.trim();
    if (email.isEmpty) {
      showCustomSnackBar(AuthValidationMessages.emailRequired, context);
      return;
    }
    if (!email.isValidEmail()) {
      showCustomSnackBar(AuthValidationMessages.enterValidEmail, context);
      return;
    }

    final value = await authProvider.forgetPassword(email);
    if (!mounted) return;

    if (value.isSuccess) {
      final currentFocus = FocusScope.of(context);
      if (!currentFocus.hasPrimaryFocus) {
        currentFocus.unfocus();
      }
      _controller.clear();
      showAnimatedDialog(
        context,
        MyDialog(
          icon: Icons.send,
          title: getTranslated('sent', context),
          description: value.message ??
              getTranslated('recovery_link_sent', context),
          rotateAngle: 5.5,
        ),
        dismissible: false,
      );
    } else {
      showCustomSnackBar(
        value.message?.trim().isNotEmpty == true &&
                RegExp(r'[a-zA-Z]{3,}').hasMatch(value.message!)
            ? value.message!
            : AuthValidationMessages.unableSendRecoveryEmail,
        context,
      );
    }
  }
}
