import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class CustomizedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isBackButtonExist;
  final Color? color;
  final double? height;
  final Color? iconColor;
  final Color? textColor;
  const CustomizedAppBar({Key? key, required this.title, this.isBackButtonExist = true, this.color, this.height, this.iconColor, this.textColor}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(

      title: Text(
        title,
        style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeLarge,
          color: textColor ?? Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: false,
      leading: isBackButtonExist
          ? GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(
                Icons.arrow_back_ios,
                color: iconColor ?? Colors.white,
              ),
            )
          : const SizedBox(),
      backgroundColor: color ?? Theme.of(context).primaryColor,
      foregroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Colors.white),
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size(double.maxFinite, 50);
}
