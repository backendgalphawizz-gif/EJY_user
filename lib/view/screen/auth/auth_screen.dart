import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/back_press_handler.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/auth_ui_helpers.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/sign_in_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/sign_in_with_otp.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/widget/sign_up_widget.dart';
import 'package:provider/provider.dart';

class AuthScreen extends StatefulWidget {
  final int initialPage;
  const AuthScreen({Key? key, this.initialPage = 0}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final DoubleBackExitHelper _backExit = DoubleBackExitHelper();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<AuthProvider>(context, listen: false)
          .updateSelectedIndex(widget.initialPage.clamp(0, 2));
    });
  }

  void _goToPage(int index) {
    Provider.of<AuthProvider>(context, listen: false)
        .updateSelectedIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<ProfileProvider>(context, listen: false)
        .initAddressTypeList(context);
    Provider.of<AuthProvider>(context, listen: false).isRemember;

    final hPad = AuthLayout.horizontalPadding(context);
    final headerGap = AuthLayout.headerCardGap(context);

    return WillPopScope(
      onWillPop: () async {
        final authIndex =
            Provider.of<AuthProvider>(context, listen: false).selectedIndex;
        if (authIndex == 2) {
          _backExit.reset();
          _goToPage(0);
          return false;
        }
        return _backExit.handle(context);
      },
      child: Scaffold(
      backgroundColor: AppColors.background(context),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            final isSignUp = auth.selectedIndex == 2;
            final headerTitle = isSignUp
                ? getTranslated('SIGN_UP', context)!
                : 'Sign in to your account';
            final headerSubtitle =
                isSignUp ? 'Create your EJY account' : 'Welcome back to EJY';

            final signUpFooter = AuthFooterLink(
              prefix: "Don't have an account? ",
              linkText: getTranslated('SIGN_UP', context)!,
              onTap: () => _goToPage(2),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeaderSection(
                  title: headerTitle,
                  subtitle: headerSubtitle,
                  onBack: isSignUp ? () => _goToPage(0) : null,
                ),
                SizedBox(height: headerGap),
                Expanded(
                  child: AuthBodyCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!isSignUp)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              hPad,
                              AuthLayout.isCompact(context) ? 12 : 14,
                              hPad,
                              8,
                            ),
                            child: AuthMethodSelector(
                              selectedIndex: auth.selectedIndex.clamp(0, 1),
                              onChanged: _goToPage,
                            ),
                          ),
                        Expanded(
                          child: IndexedStack(
                            index: auth.selectedIndex.clamp(0, 2),
                            sizing: StackFit.expand,
                            children: const [
                              SignInWidget(),
                              SignInWithOTPWidget(),
                              SignUpWidget(),
                            ],
                          ),
                        ),
                        if (!isSignUp)
                          Padding(
                            padding: EdgeInsets.only(
                              top: 12,
                              bottom: AuthLayout.isCompact(context) ? 16 : 28,
                            ),
                            child: signUpFooter,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}
