import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/auth_screen.dart';
import 'package:provider/provider.dart';

class SignOutConfirmationDialog extends StatelessWidget {
  final bool isDelete;
  final int? customerId;
  const SignOutConfirmationDialog(
      {Key? key, this.isDelete = false, this.customerId})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraLarge),
          child: Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error.withValues(alpha: .1),
              shape: BoxShape.circle,
            ),
            child: isDelete
                ? Image.asset(Images.delete)
                : Icon(Icons.logout_rounded,
                    color: Theme.of(context).colorScheme.error),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge,
              Dimensions.paddingSizeDefault, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge),
          child: Text(
              isDelete
                  ? getTranslated('want_to_delete_account', context)!
                  : getTranslated('want_to_sign_out', context)!,
              style: AppTextStyles.titleMedium
                  .copyWith(color: AppColors.textPrimary(context)),
              textAlign: TextAlign.center),
        ),
        Consumer<ProfileProvider>(builder: (context, delete, _) {
          return delete.isDeleting
              ? const Padding(
                  padding: EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
                  child: AppLoadingView(),
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault,
                      0, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault),
                  child: Row(children: [
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      if (isDelete) {
                        Navigator.pop(context);
                        Provider.of<ProfileProvider>(context, listen: false)
                            .deleteCustomerAccount(context, customerId)
                            .then((condition) {
                          if (condition.response!.statusCode == 200) {
                            Provider.of<AuthProvider>(context, listen: false)
                                .clearSharedData();
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const AuthScreen(initialPage: 0)),
                                (route) => false);
                          }
                        });
                      } else {
                        Navigator.pop(context);
                        Provider.of<AuthProvider>(context, listen: false)
                            .clearSharedData()
                            .then((condition) {
                          Provider.of<ProfileProvider>(context, listen: false)
                              .clearHomeAddress();
                          Provider.of<ProfileProvider>(context, listen: false)
                              .clearSelectedHomeLocation();
                          Provider.of<ProfileProvider>(context, listen: false)
                              .clearOfficeAddress();
                          Provider.of<AuthProvider>(context, listen: false)
                              .clearSharedData();
                          Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const AuthScreen(initialPage: 0)),
                              (route) => false);
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          border: Border.all(color: Theme.of(context).primaryColor),
                          borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
                      child: Text(getTranslated('YES', context)!,
                          style: titilliumBold.copyWith(
                              color: Theme.of(context).primaryColor)),
                    ),
                  )),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Expanded(
                      child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
                      child: Text(getTranslated('NO', context)!,
                          style: titilliumBold.copyWith(
                              color: ColorResources.white)),
                    ),
                  )),
                ]));
        }),
      ]),
    );
  }
}
