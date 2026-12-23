import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

/// Themed surface container used for list items, sections and summaries.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final double? radius;
  final bool showBorder;
  final bool showShadow;

  const AppCard({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.color,
    this.radius,
    this.showBorder = true,
    this.showShadow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius =
        BorderRadius.circular(radius ?? Dimensions.radiusDefault);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface(context),
        borderRadius: borderRadius,
        border: showBorder
            ? Border.all(color: AppColors.outline(context))
            : null,
        boxShadow: showShadow ? AppColors.cardShadow(context) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: padding ??
                const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Reusable card decoration for widgets that need a plain [BoxDecoration].
BoxDecoration appCardDecoration(
  BuildContext context, {
  Color? color,
  double? radius,
  bool showBorder = true,
  bool showShadow = true,
}) {
  return BoxDecoration(
    color: color ?? AppColors.surface(context),
    borderRadius: BorderRadius.circular(radius ?? Dimensions.radiusDefault),
    border: showBorder ? Border.all(color: AppColors.outline(context)) : null,
    boxShadow: showShadow ? AppColors.cardShadow(context) : null,
  );
}
