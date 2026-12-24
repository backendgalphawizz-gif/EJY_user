import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

const titilliumRegular = TextStyle(
  fontFamily: 'Ubuntu',
  fontSize: Dimensions.fontSizeSmall,
);
const titleRegular = TextStyle(
  fontFamily: 'Ubuntu',
  fontWeight: FontWeight.w500,
  fontSize: Dimensions.fontSizeDefault,
);
const titleHeader = TextStyle(
  fontFamily: 'Ubuntu',
  fontWeight: FontWeight.w600,
  fontSize: Dimensions.fontSizeDefault,
);
const titleHeaderwhite = TextStyle(
    fontFamily: 'Ubuntu',
    fontWeight: FontWeight.w600,
    fontSize: Dimensions.fontSizeDefault,
    color: Colors.white);

const titleH2Header = TextStyle(
  fontFamily: 'Ubuntu',
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.topSpace,
);
const titilliumSemiBold = TextStyle(
  fontFamily: 'Ubuntu',
  fontSize: Dimensions.fontSizeSmall,
  fontWeight: FontWeight.w600,
);

const titilliumBold = TextStyle(
  fontFamily: 'Ubuntu',
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w700,
);
const titilliumItalic = TextStyle(
  fontFamily: 'Ubuntu',
  fontSize: Dimensions.fontSizeDefault,
  fontStyle: FontStyle.italic,
);

const robotoRegular = TextStyle(
  fontFamily: 'Ubuntu',
  fontSize: Dimensions.fontSizeDefault,
);

const robotoBold = TextStyle(
  fontFamily: 'Ubuntu',
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w700,
);

const robotoBoldRed = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: Dimensions.fontSizeDefault,
    fontWeight: FontWeight.w700,
    color: Colors.red);

const robotoBoldwhite = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: Dimensions.fontSizeDefault,
    fontWeight: FontWeight.w700,
    color: Colors.white);

/// Semantic type scale used by the refreshed design system.
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );
  static const TextStyle titleSmall = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );
  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: 'Ubuntu',
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );
}
