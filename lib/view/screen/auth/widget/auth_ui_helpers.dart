import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_logo.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_validation_messages.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';

/// Responsive sizing for auth screens (all device heights/widths).
class AuthLayout {
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 680;

  static bool isVeryCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 600;

  static double headerHeight(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    if (h < 600) return 150;
    if (h < 680) return 158;
    if (h < 780) return 168;
    return (h * 0.20).clamp(168.0, 185.0);
  }

  /// Gap between header and white card (no overlap).
  static double headerCardGap(BuildContext context) =>
      isVeryCompact(context) ? 10.0 : 12.0;

  static double logoSize(BuildContext context) =>
      isVeryCompact(context) ? 44 : (isCompact(context) ? 50 : 56);

  static double pillFontSize(BuildContext context) =>
      isVeryCompact(context) ? 10 : (isCompact(context) ? 11 : 12);

  static double horizontalPadding(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360 ? 14 : 20;
}

/// Shared auth visuals — EJY red/white theme, same behaviour everywhere.
class AuthTheme {
  static Color primary(BuildContext context) =>
      Theme.of(context).primaryColor;

  static BoxDecoration inputBox(BuildContext context) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: primary(context).withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      );

  static BoxDecoration cardSurface(BuildContext context) => BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      );
}

class AuthFormStyles {
  static final List<TextInputFormatter> phoneFormatters = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(10),
  ];

  static InputDecoration phoneDecoration(
    BuildContext context, {
    String? hintText,
    Widget? prefixIcon,
  }) {
    final primary = AuthTheme.primary(context);
    return InputDecoration(
      hintText: hintText,
      hintStyle: titilliumRegular.copyWith(
        color: ColorResources.getHint(context),
        fontSize: Dimensions.fontSizeSmall,
      ),
      prefixIcon: prefixIcon ??
          Icon(Icons.phone_android_outlined, color: primary, size: 22),
      isDense: true,
      contentPadding:
          const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      filled: true,
      fillColor: Colors.white,
      counterText: '',
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary.withOpacity(0.8)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    );
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AuthValidationMessages.enterPhone;
    }
    if (value.length != 10) {
      return AuthValidationMessages.phoneTenDigits;
    }
    return null;
  }
}

class AuthHeaderSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;

  const AuthHeaderSection({
    Key? key,
    required this.title,
    this.subtitle,
    this.onBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = AuthTheme.primary(context);
    final compact = AuthLayout.isCompact(context);
    final logoH = AuthLayout.logoSize(context);

    return SizedBox(
      height: AuthLayout.headerHeight(context),
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(Images.doodleForAuth),
                fit: BoxFit.cover,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.12),
                  Colors.white.withOpacity(0.88),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.marginSizeLarge,
                4,
                Dimensions.marginSizeLarge,
                10,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppLogo.auth(
                              height: logoH,
                              maxWidth: 180,
                            ),
                            SizedBox(height: compact ? 6 : 8),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: titleH2Header.copyWith(
                                fontWeight: FontWeight.w600,
                                height: 1.1,
                                fontSize: compact ? 17 : 20,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: titilliumRegular.copyWith(
                                  color: ColorResources.getHint(context),
                                  fontSize: Dimensions.fontSizeSmall,
                                ),
                              ),
                            ],
                            const SizedBox(height: 5),
                            Container(
                              width: 32,
                              height: 3,
                              decoration: BoxDecoration(
                                color: primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (onBack != null)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 2),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    color: Colors.white.withOpacity(0.9),
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios_new,
                          size: 18, color: primary),
                      onPressed: onBack,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// White card body that sits under the header (modern auth layout).
class AuthBodyCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AuthBodyCard({Key? key, required this.child, this.padding})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AuthTheme.cardSurface(context),
      child: Padding(
        padding: padding ??
            const EdgeInsets.fromLTRB(
              Dimensions.marginSizeLarge,
              Dimensions.paddingSizeDefault,
              Dimensions.marginSizeLarge,
              0,
            ),
        child: child,
      ),
    );
  }
}

/// Password | OTP pill selector.
class AuthMethodSelector extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const AuthMethodSelector({
    Key? key,
    required this.selectedIndex,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = AuthTheme.primary(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ColorResources.getGrey(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _pill(
            context,
            label: 'Sign in with Password',
            selected: selectedIndex == 0,
            primary: primary,
            onTap: () => onChanged(0),
          ),
          _pill(
            context,
            label: 'Sign in with OTP',
            selected: selectedIndex == 1,
            primary: primary,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }

  Widget _pill(
    BuildContext context, {
    required String label,
    required bool selected,
    required Color primary,
    required VoidCallback onTap,
  }) {
    final fontSize = AuthLayout.pillFontSize(context);
    final vPad = AuthLayout.isCompact(context) ? 10.0 : 12.0;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(vertical: vPad, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? primary : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: primary.withOpacity(0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: (selected ? titilliumSemiBold : titilliumRegular).copyWith(
                color:
                    selected ? Colors.white : ColorResources.getHint(context),
                fontSize: fontSize,
                height: 1.15,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String buttonText;
  final bool isLoading;

  const AuthPrimaryButton({
    Key? key,
    required this.onTap,
    required this.buttonText,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final topPad = AuthLayout.isCompact(context) ? 14.0 : 22.0;
    return Padding(
      padding: EdgeInsets.only(top: topPad, bottom: 4),
      child: isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AuthTheme.primary(context),
                ),
              ),
            )
          : CustomButton(onTap: onTap, buttonText: buttonText, radius: 14),
    );
  }
}

class AuthFooterLink extends StatelessWidget {
  final String prefix;
  final String linkText;
  final VoidCallback onTap;

  const AuthFooterLink({
    Key? key,
    required this.prefix,
    required this.linkText,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = AuthTheme.primary(context);
    final compact = AuthLayout.isCompact(context);
    return Material(
      color: Colors.white,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          vertical: compact ? 6 : 10,
          horizontal: AuthLayout.horizontalPadding(context),
        ),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade100)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                prefix,
                textAlign: TextAlign.center,
                style: titilliumRegular.copyWith(
                  color: ColorResources.getHint(context),
                  fontSize: compact
                      ? Dimensions.fontSizeSmall
                      : Dimensions.fontSizeDefault,
                ),
              ),
            ),
            GestureDetector(
              onTap: onTap,
              child: Text(
                linkText,
                style: titilliumSemiBold.copyWith(
                  color: primary,
                  fontSize: compact
                      ? Dimensions.fontSizeSmall
                      : Dimensions.fontSizeDefault,
                  decoration: TextDecoration.underline,
                  decorationColor: primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Themed password field matching auth inputs.
class AuthPasswordField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;

  const AuthPasswordField({
    Key? key,
    this.controller,
    this.hintText,
    this.focusNode,
    this.textInputAction,
  }) : super(key: key);

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final primary = AuthTheme.primary(context);
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: _obscure,
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      decoration: AuthFormStyles.phoneDecoration(
        context,
        hintText: widget.hintText,
        prefixIcon: Icon(Icons.lock_outline_rounded, color: primary, size: 22),
      ).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: ColorResources.getHint(context),
            size: 22,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}

class AuthOtpDisplayBox extends StatelessWidget {
  final String otp;
  final String label;

  const AuthOtpDisplayBox({
    Key? key,
    required this.otp,
    this.label = 'Your OTP',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = AuthTheme.primary(context);
    final compact = AuthLayout.isCompact(context);
    final display = otp.trim().isNotEmpty ? otp.trim() : '----';
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: compact ? 12 : 16,
        horizontal: compact ? 20 : 28,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primary.withOpacity(0.12),
            primary.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: titilliumRegular.copyWith(
              color: ColorResources.getHint(context),
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            display,
            style: titilliumSemiBold.copyWith(
              fontSize: compact ? 28 : 34,
              letterSpacing: compact ? 8 : 12,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }
}

class AuthPhoneBadge extends StatelessWidget {
  final String phone;

  const AuthPhoneBadge({Key? key, required this.phone}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = AuthTheme.primary(context);
    return Column(
      children: [
        Text(
          'OTP sent to',
          style: titilliumRegular.copyWith(
            color: ColorResources.getHint(context),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.06),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: primary.withOpacity(0.15)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.phone_android_rounded, color: primary, size: 20),
              const SizedBox(width: 8),
              Text(
                phone,
                style: titilliumSemiBold.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
