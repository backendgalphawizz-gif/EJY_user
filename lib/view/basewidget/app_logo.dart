import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';

/// App-wide logo — correct asset + aspect ratio per screen.
enum AppLogoStyle {
  /// Red/dark app bar, splash accent
  onPrimary,
  /// White/light backgrounds (auth card, forms)
  onLight,
  /// Full splash screen (HD asset)
  splash,
  /// Compact toolbar
  compact,
}

class AppLogo extends StatelessWidget {
  final AppLogoStyle style;
  final double? height;
  final double? maxWidth;
  final Alignment alignment;

  const AppLogo({
    Key? key,
    this.style = AppLogoStyle.onLight,
    this.height,
    this.maxWidth,
    this.alignment = Alignment.center,
  }) : super(key: key);

  const AppLogo.appBar({Key? key, double height = 38, double maxWidth = 130})
      : this(
          key: key,
          style: AppLogoStyle.onPrimary,
          height: height,
          maxWidth: maxWidth,
        );

  const AppLogo.splash({Key? key})
      : this(
          key: key,
          style: AppLogoStyle.splash,
          height: 150,
          maxWidth: 260,
        );

  const AppLogo.auth({
    Key? key,
    double height = 72,
    double maxWidth = 200,
  }) : this(
          key: key,
          style: AppLogoStyle.onLight,
          height: height,
          maxWidth: maxWidth,
        );

  static const List<String> _splashFallbacks = [
    Images.logoWithNameWhite,
    Images.logoWithNameDark,
    Images.logoSplash,
  ];

  String _asset() {
    switch (style) {
      case AppLogoStyle.onPrimary:
      case AppLogoStyle.compact:
        return Images.logoWithNameWhite;
      case AppLogoStyle.onLight:
        return Images.logoWithNameDark;
      case AppLogoStyle.splash:
        return Images.logoWithNameWhite;
    }
  }

  double _defaultHeight() {
    switch (style) {
      case AppLogoStyle.onPrimary:
        return 38;
      case AppLogoStyle.compact:
        return 32;
      case AppLogoStyle.onLight:
        return 72;
      case AppLogoStyle.splash:
        return 150;
    }
  }

  double _defaultMaxWidth() {
    switch (style) {
      case AppLogoStyle.onPrimary:
        return 130;
      case AppLogoStyle.compact:
        return 110;
      case AppLogoStyle.onLight:
        return 200;
      case AppLogoStyle.splash:
        return 260;
    }
  }

  Widget _image(String path, double h, double w, {required int fallbackIndex}) {
    final fallbacks = style == AppLogoStyle.splash ||
            style == AppLogoStyle.onPrimary ||
            style == AppLogoStyle.compact
        ? _splashFallbacks
        : [path, Images.logoWithNameDark, Images.logoSplash];
    final index = fallbackIndex.clamp(0, fallbacks.length - 1);
    final next = index + 1;

    return Image.asset(
      fallbacks[index],
      height: h,
      width: w,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) {
        if (next >= fallbacks.length) {
          return Icon(Icons.storefront_outlined, size: h * 0.45);
        }
        return _image(fallbacks[next], h, w, fallbackIndex: next);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = height ?? _defaultHeight();
    final w = maxWidth ?? _defaultMaxWidth();

    return Align(
      alignment: alignment,
      child: SizedBox(
        width: w,
        height: h,
        child: _image(_asset(), h, w, fallbackIndex: 0),
      ),
    );
  }
}
