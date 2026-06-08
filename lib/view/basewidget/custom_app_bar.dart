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
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primary = AppColors.brandPrimary;
    final topPad = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.brand,
      child: Material(
      color: primary,
      child: SizedBox(
        height: 50 + topPad,
        child: Padding(
          padding: EdgeInsets.only(top: topPad),
          child: Row(
            children: [
              if (isBackButtonExist)
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios,
                    size: 20,
                    color: Colors.white,
                  ),
                  onPressed: () => onBackPressed != null
                      ? onBackPressed!()
                      : Navigator.of(context).pop(),
                )
              else
                const SizedBox(width: 8),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: Text(
                  title ?? '',
                  style: titilliumRegular.copyWith(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              filterIcon ?? const SizedBox.shrink(),
              if (icon != null)
                IconButton(
                  icon: Icon(icon, size: Dimensions.iconSizeLarge, color: Colors.white),
                  onPressed: onActionPressed as void Function()?,
                ),
              if (isSkip == true)
                InkWell(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashBoardScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Text(
                      'Skip',
                      style: titilliumRegular.copyWith(
                        fontSize: 20,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              if (level == true)
                Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(
                    '$levelText',
                    style: titilliumRegular.copyWith(
                      fontSize: 20,
                      color: Colors.white,
                    ),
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
