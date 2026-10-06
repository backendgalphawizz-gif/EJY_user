import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';

class NoInternetOrDataScreen extends StatelessWidget {
  final bool isNoInternet;
  final Widget? child;
  const NoInternetOrDataScreen({Key? key, required this.isNoInternet, this.child}) : super(key: key);

  String _tr(BuildContext context, String key, String fallback) =>
      getTranslated(key, context) ?? fallback;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeExtraLarge,
        vertical: MediaQuery.of(context).size.height * 0.03,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              decoration: BoxDecoration(
                color: AppColors.primarySoft(context),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                isNoInternet ? Images.noInternet : Images.noData,
                width: 96,
                height: 96,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Text(
              isNoInternet
                  ? _tr(context, 'OPPS', 'Oops!')
                  : _tr(context, 'sorry', 'Sorry!'),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium
                  .copyWith(color: AppColors.textPrimary(context)),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(
              isNoInternet
                  ? _tr(context, 'no_internet_connection', 'No Internet connection')
                  : _tr(context, 'no_data_found', 'No data found'),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary(context)),
            ),
            if (isNoInternet) ...[
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: CustomButton(
                  buttonText: _tr(context, 'RETRY', 'Retry'),
                  icon: Icons.refresh_rounded,
                  onTap: () async {
                    if (await Connectivity().checkConnectivity() != ConnectivityResult.none) {
                      Navigator.pushReplacement(Get.context!, MaterialPageRoute(builder: (_) => child!));
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
