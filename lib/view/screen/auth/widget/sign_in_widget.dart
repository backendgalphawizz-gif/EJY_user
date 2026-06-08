import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/login_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_validation_messages.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/cart_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/forget_password_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/auth_ui_helpers.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/mobile_verify_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/social_login_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/plans/plans_screen.dart';
import 'package:provider/provider.dart';

import 'otp_verification_screen.dart';

class SignInWidget extends StatefulWidget {
  const SignInWidget({Key? key}) : super(key: key);

  @override
  SignInWidgetState createState() => SignInWidgetState();
}

class SignInWidgetState extends State<SignInWidget> {
  TextEditingController? _emailController;
  TextEditingController? _passwordController;
  GlobalKey<FormState>? _formKeyLogin;

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailController!.text =
        (Provider.of<AuthProvider>(context, listen: false).getUserEmail());
    _passwordController!.text =
        (Provider.of<AuthProvider>(context, listen: false).getUserPassword());
  }

  @override
  void dispose() {
    _emailController!.dispose();
    _passwordController!.dispose();
    super.dispose();
  }

  final FocusNode _emailNode = FocusNode();
  final FocusNode _passNode = FocusNode();
  LoginModel loginBody = LoginModel();

  void loginUser() async {
    if (_formKeyLogin!.currentState!.validate()) {
      _formKeyLogin!.currentState!.save();

      String email = _emailController!.text.trim();
      String password = _passwordController!.text.trim();

      if (email.isEmpty || email.length != 10) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            email.isEmpty
                ? AuthValidationMessages.enterValidPhone
                : AuthValidationMessages.phoneTenDigits,
          ),
          backgroundColor: Colors.red,
        ));
        return;
      } else if (password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AuthValidationMessages.passwordRequired),
          backgroundColor: Colors.red,
        ));
      } else {
        if (Provider.of<AuthProvider>(context, listen: false).isRemember!) {
          Provider.of<AuthProvider>(context, listen: false)
              .saveUserEmail(email, password);
        } else {
          Provider.of<AuthProvider>(context, listen: false)
              .clearUserEmailAndPassword();
        }
        // email = email.replaceAll("+91", "");
        loginBody.email = email;
        loginBody.password = password;
        await Provider.of<AuthProvider>(context, listen: false)
            .login(loginBody, route);
      }
    }
  }

  route(bool isRoute, String? token, String? temporaryToken,
      String? errorMessage, bool isPurchase) async {
    if (isRoute) {
      if (token == null || token.isEmpty) {
        if (Provider.of<SplashProvider>(context, listen: false)
            .configModel!
            .emailVerification!) {
          Provider.of<AuthProvider>(context, listen: false)
              .checkEmail(_emailController!.text.toString(), temporaryToken!)
              .then((value) async {
            if (value.isSuccess) {
              Provider.of<AuthProvider>(context, listen: false)
                  .updateEmail(_emailController!.text.toString());
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) => VerificationScreen(temporaryToken, '',
                          _emailController!.text.toString())),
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
        if (isPurchase) {
          await Provider.of<ProfileProvider>(context, listen: false)
              .getUserInfo(context);
          if (context.mounted) {}
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const DashBoardScreen()),
              (route) => false);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text("Please Purchase plan"),
              backgroundColor: Colors.red));
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => PlansScreen()),
              (route) => false);
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage!), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<AuthProvider>(context, listen: false).isRemember;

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
            TextFormField(
              controller: _emailController,
              focusNode: _emailNode,
              keyboardType: TextInputType.phone,
              inputFormatters: AuthFormStyles.phoneFormatters,
              decoration: AuthFormStyles.phoneDecoration(
                context,
                hintText: getTranslated('ENTER_YOUR_EMAIL_or_mobile', context),
              ),
              validator: AuthFormStyles.validatePhone,
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_passNode);
              },
            ),
            const SizedBox(height: 14),
            AuthPasswordField(
              controller: _passwordController,
              focusNode: _passNode,
              hintText: getTranslated('ENTER_YOUR_PASSWORD', context),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, child) => Checkbox(
                        checkColor: ColorResources.white,
                        activeColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        value: authProvider.isRemember,
                        onChanged: authProvider.updateRemember,
                      ),
                    ),
                    Text(getTranslated('REMEMBER', context)!,
                        style: titilliumRegular),
                  ],
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgetPasswordScreen(),
                    ),
                  ),
                  child: Text(
                    getTranslated('FORGET_PASSWORD', context)!,
                    style: titilliumSemiBold.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontSize: Dimensions.fontSizeSmall,
                    ),
                  ),
                ),
              ],
            ),
            AuthPrimaryButton(
              onTap: loginUser,
              buttonText: getTranslated('SIGN_IN', context)!,
              isLoading: Provider.of<AuthProvider>(context).isLoading,
            ),
            // const SizedBox(width: Dimensions.paddingSizeDefault),
            // const SocialLoginWidget(),
            // const SizedBox(width: Dimensions.paddingSizeDefault),
            // Center(
            //     // child: Text(getTranslated('OR', context)!,
            //     //     style: titilliumRegular.copyWith(
            //     //         fontSize: Dimensions.fontSizeDefault))

            //     ),
            // GestureDetector(
            //   onTap: () {
            //     if (!Provider.of<AuthProvider>(context, listen: false)
            //         .isLoading) {
            //       Provider.of<CartProvider>(context, listen: false)
            //           .getCartData();
            //       Navigator.pushAndRemoveUntil(
            //           context,
            //           MaterialPageRoute(
            //               builder: (_) => const DashBoardScreen()),
            //           (route) => false);
            //     }
            //   },
            //   // child: Container(
            //   //   margin: const EdgeInsets.only(
            //   //       left: Dimensions.marginSizeAuth,
            //   //       right: Dimensions.marginSizeAuth,
            //   //       top: Dimensions.marginSizeAuthSmall),
            //   //   width: double.infinity,
            //   //   height: 40,
            //   //   alignment: Alignment.center,
            //   //   decoration: BoxDecoration(
            //   //     color: Colors.transparent,
            //   //     borderRadius: BorderRadius.circular(6),
            //   //   ),
            //   //   child: Text(getTranslated('CONTINUE_AS_GUEST', context)!,
            //   //       style: titleHeader.copyWith(
            //   //           color: ColorResources.getPrimary(context))),
            //   // ),
            // ),
          ],
        ),
      ),
    );
  }
}
