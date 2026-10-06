import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/provider/theme_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:provider/provider.dart';

class ColorResources {
  static Color getColombiaBlue(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFF678cb5)
        : const Color(0xFF92C6FF);
  }

  static Color getSecondary(BuildContext context) {
    return AppColors.brandPrimary;
  }

  static Color getLightSkyBlue(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFc7c7c7)
        : const Color(0xFF8DBFF6);
  }

  static Color getHarlequin(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFF22A355)
        : AppColors.success;
  }

  static Color getCheris(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFF941546)
        : const Color(0xFFE2206B);
  }

  static Color getTextTitle(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
  }

  static Color getGrey(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkSurfaceVariant
        : AppColors.lightSurfaceVariant;
  }

  static Color getRed(BuildContext context) {
    return AppColors.brandPrimary;
  }

  static Color getYellow(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFB7791F)
        : const Color(0xFFFFAA47);
  }

  static Color getHint(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;
  }

  static Color getGainsBoro(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkOutline
        : AppColors.lightOutline;
  }

  static Color getTextBg(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkSurfaceVariant
        : const Color(0xFFF8FAFC);
  }

  static Color getIconBg(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkSurface
        : AppColors.lightBackground;
  }

  static Color getHomeBg(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkBackground
        : AppColors.lightBackground;
  }

  static Color getImageBg(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkSurfaceVariant
        : const Color(0xFFF1F4F8);
  }

  static Color getSellerTxt(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFF7C9CC0)
        : const Color(0xFF5B8DD6);
  }

  static Color getChatIcon(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFebebeb)
        : const Color(0xFFD4D4D4);
  }

  static Color getLowGreen(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkSurfaceVariant
        : const Color(0xFFEFF6FE);
  }

  static Color getGreen(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFF22A355)
        : AppColors.success;
  }

  static Color getFloatingBtn(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFF49698c)
        : const Color(0xFF7DB6F5);
  }

  static Color getPrimary(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFFF5A5A)
        : Theme.of(context).primaryColor;
  }

  static Color getSearchBg(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkSurfaceVariant
        : AppColors.lightSurfaceVariant;
  }

  static Color getArrowButtonColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFBE8551)
        : const Color(0xFFFE8551);
  }

  static Color getReviewRattingColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFF4F7FC)
        : const Color(0xFF66717C);
  }

  static Color visitShop(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? AppColors.darkSurfaceVariant
        : const Color(0xFFF3F5F9);
  }

  static Color couponColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFC8E4FF)
        : const Color(0xFFC8E4FF);
  }

  static Color debitCreditColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? const Color(0xFFC8E4FF)
        : const Color(0xFFC8E4FF);
  }

  static const Color black = Color(0xff000000);
  static const Color white = Color(0xffFFFFFF);
  static const Color lightSkyBlue = Color(0xff8DBFF6);
  static const Color harlequin = Color(0xff3FCC01);
  static const Color cris = Color(0xffE2206B);
  static const Color grey = Color(0xffF1F1F1);
  static const Color red = Color(0xFFD32F2F);
  static const Color redLight = Color(0xFFE50019);
  static const Color redFDark = Color(0xFFBF3526);
  static const Color yellow = Color(0xFFFFAA47);
  static const Color hintTextColor = Color(0xff9CA3AF);
  static const Color gainsBg = Color(0xffE4E7EC);
  static const Color textBg = Color(0xffF3F9FF);
  static const Color iconBg = Color(0xffF6F7F9);
  static const Color homeBg = Color(0xffF6F7F9);
  static const Color imageBg = Color(0xffF1F4F8);
  static const Color sellerText = Color(0xff92C6FF);
  static const Color chatIconColor = Color(0xffD4D4D4);
  static const Color lowGreen = Color(0xffEFF6FE);
  static const Color green = Color(0xff16A34A);

  static const Map<int, Color> colorMap = {
    50: Color(0xFFFFECEC),
    100: Color(0xFFFFCFCF),
    200: Color(0xFFFFA8A8),
    300: Color(0xFFFF8080),
    400: Color(0xFFFF5A5A),
    500: Color(0xFFFF3030),
    600: Color(0xFFE62929),
    700: Color(0xFFCC2222),
    800: Color(0xFFB21B1B),
    900: Color(0xFF8C1414)
  };

  static const MaterialColor primaryMaterial =
      MaterialColor(0xffFF3030, colorMap);
}
