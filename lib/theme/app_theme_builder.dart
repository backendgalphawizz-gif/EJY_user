import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/app_system_ui.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

const String _font = 'Ubuntu';

ThemeData buildAppTheme(Brightness brightness) {
  final bool isDark = brightness == Brightness.dark;

  final Color background =
      isDark ? AppColors.darkBackground : AppColors.lightBackground;
  final Color surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
  final Color surfaceVariant =
      isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant;
  final Color outline = isDark ? AppColors.darkOutline : AppColors.lightOutline;
  final Color textPrimary =
      isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
  final Color textSecondary =
      isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
  final Color textMuted =
      isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

  final ColorScheme scheme = isDark
      ? ColorScheme.dark(
          primary: AppColors.brandPrimary,
          onPrimary: Colors.white,
          secondary: const Color(0xFF78BDFC),
          onSecondary: Colors.black,
          tertiary: const Color(0xFF865C0A),
          tertiaryContainer: const Color(0xFF6C7A8E),
          onTertiaryContainer: const Color(0xFF0F5835),
          primaryContainer: const Color(0xFF208458),
          secondaryContainer: surfaceVariant,
          onSecondaryContainer: textPrimary,
          surface: surface,
          onSurface: textPrimary,
          onSurfaceVariant: textSecondary,
          surfaceContainerHighest: surfaceVariant,
          outline: outline,
          outlineVariant: outline,
          error: const Color(0xFFF87171),
          surfaceTint: AppColors.brandPrimary,
        )
      : ColorScheme.light(
          primary: AppColors.brandPrimary,
          onPrimary: Colors.white,
          secondary: AppColors.brandPrimary,
          onSecondary: Colors.white,
          tertiary: const Color(0xFFF9D4A8),
          tertiaryContainer: const Color(0xFFADC9F3),
          onTertiaryContainer: const Color(0xFF33AF74),
          primaryContainer: const Color(0xFF9AECC6),
          secondaryContainer: const Color(0xFFF2F2F2),
          surface: surface,
          onSurface: textPrimary,
          onSurfaceVariant: textSecondary,
          surfaceContainerHighest: surfaceVariant,
          outline: outline,
          outlineVariant: outline,
          error: AppColors.error,
          surfaceTint: AppColors.brandPrimary,
        );

  final RoundedRectangleBorder roundedDefault = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
  );

  return ThemeData(
    fontFamily: _font,
    brightness: brightness,
    primaryColor: AppColors.brandPrimary,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    canvasColor: surface,
    cardColor: surface,
    // highlightColor is used across the app as the "card / on-primary" surface.
    highlightColor: isDark ? surface : Colors.white,
    hintColor: textMuted,
    dividerColor: outline,
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.standard,
    textTheme: ThemeData(brightness: brightness, fontFamily: _font)
        .textTheme
        .apply(bodyColor: textPrimary, displayColor: textPrimary),
    iconTheme: IconThemeData(color: textSecondary),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.brandPrimary,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: Colors.white, size: 22),
      actionsIconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        fontFamily: _font,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      systemOverlayStyle: AppSystemUi.brand,
    ),
    cardTheme: CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        side: BorderSide(color: outline),
      ),
    ),
    dividerTheme: DividerThemeData(color: outline, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(
        fontFamily: _font,
        color: textMuted,
        fontSize: Dimensions.fontSizeDefault,
      ),
      labelStyle: TextStyle(fontFamily: _font, color: textSecondary),
      floatingLabelStyle: const TextStyle(
        fontFamily: _font,
        color: AppColors.brandPrimary,
      ),
      errorStyle: TextStyle(
        fontFamily: _font,
        color: scheme.error,
        fontSize: Dimensions.fontSizeSmall,
      ),
      prefixIconColor: textMuted,
      suffixIconColor: textMuted,
      focusColor: AppColors.brandPrimary,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: outline,
        disabledForegroundColor: textMuted,
        elevation: 0,
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeLarge,
          vertical: Dimensions.paddingSizeSmall,
        ),
        shape: roundedDefault,
        textStyle: const TextStyle(
          fontFamily: _font,
          fontSize: Dimensions.fontSizeLarge,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.brandPrimary,
        side: const BorderSide(color: AppColors.brandPrimary),
        minimumSize: const Size(64, 44),
        shape: roundedDefault,
        textStyle: const TextStyle(
          fontFamily: _font,
          fontSize: Dimensions.fontSizeDefault,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brandPrimary,
        shape: roundedDefault,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.brandPrimary
              : Colors.transparent),
      side: BorderSide(color: textMuted, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraSmall - 2),
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.brandPrimary
              : textMuted),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.brandPrimary
              : null),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceVariant,
      selectedColor: isDark
          ? AppColors.brandPrimarySoftDark
          : AppColors.brandPrimarySoft,
      side: BorderSide(color: outline),
      labelStyle: TextStyle(fontFamily: _font, color: textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusPill),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      modalBackgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimensions.radiusExtraLarge),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      titleTextStyle: TextStyle(
        fontFamily: _font,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      contentTextStyle: TextStyle(
        fontFamily: _font,
        fontSize: Dimensions.fontSizeDefault,
        color: textSecondary,
        height: 1.4,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? AppColors.darkSurfaceVariant : textPrimary,
      contentTextStyle: const TextStyle(
        fontFamily: _font,
        color: Colors.white,
        fontSize: Dimensions.fontSizeDefault,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: AppColors.brandPrimary,
      unselectedItemColor: textMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.brandPrimary,
      unselectedLabelColor: textSecondary,
      indicatorColor: AppColors.brandPrimary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: outline,
      labelStyle: const TextStyle(
        fontFamily: _font,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSizeDefault,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: _font,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeDefault,
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: textSecondary,
      textColor: textPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brandPrimary,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.brandPrimary,
      foregroundColor: Colors.white,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
    }),
  );
}
