import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/helper/app_system_ui.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';

class CustomAppBar extends StatelessWidget {
  final String? title;
  final String? levelText;
  final bool isBackButtonExist;
  final bool? isSkip;
  final bool? level;
  final IconData? icon;
  final Function? onActionPressed;
  final Function? onBackPressed;
  final Widget? filterIcon;
  final bool centerTitle;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.isBackButtonExist = true,
    this.isSkip,
    this.level,
    this.levelText,
    this.icon,
    this.onActionPressed,
    this.onBackPressed,
    this.filterIcon,
    this.centerTitle = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primary = AppColors.brandPrimary;
    final topPad = MediaQuery.of(context).padding.top;

    final titleWidget = Text(
      title ?? '',
      style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: centerTitle ? TextAlign.center : TextAlign.start,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.brand,
      child: Material(
        color: primary,
        elevation: 0,
        child: SizedBox(
          height: Dimensions.appBarHeight + topPad,
          child: Padding(
            padding: EdgeInsets.only(top: topPad, right: 4),
            child: Row(
              children: [
                if (isBackButtonExist)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: IconButton(
                      splashRadius: 22,
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                      onPressed: () => onBackPressed != null
                          ? onBackPressed!()
                          : Navigator.of(context).pop(),
                    ),
                  )
                else
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                if (isBackButtonExist) const SizedBox(width: 2),
                Expanded(child: titleWidget),
                filterIcon ?? const SizedBox.shrink(),
                if (icon != null)
                  IconButton(
                    splashRadius: 22,
                    icon: Icon(icon, size: 24, color: Colors.white),
                    onPressed: onActionPressed as void Function()?,
                  ),
                if (isSkip == true)
                  TextButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DashBoardScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      'Skip',
                      style: AppTextStyles.titleSmall
                          .copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (level == true)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusPill),
                    ),
                    child: Text(
                      '$levelText',
                      style: AppTextStyles.labelMedium
                          .copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
