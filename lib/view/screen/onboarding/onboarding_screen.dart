import 'package:flutter/material.dart';

import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/onboarding_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/theme_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/auth_screen.dart';
import 'package:provider/provider.dart';

class OnBoardingScreen extends StatelessWidget {
  final Color indicatorColor;
  final Color selectedIndicatorColor;

  OnBoardingScreen({Key? key,
    this.indicatorColor = Colors.grey,
    this.selectedIndicatorColor = Colors.black,
  }) : super(key: key);

  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    Provider.of<OnBoardingProvider>(context, listen: false).initBoardingList(context);


    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Provider.of<ThemeProvider>(context).darkTheme ? const SizedBox() : SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Image.asset(Images.background, fit: BoxFit.fill),
          ),
          Consumer<OnBoardingProvider>(
            builder: (context, onBoardingList, child) => SafeArea(
              child: ListView(
                children: [
                  SizedBox(
                    height: height*0.7,
                    child: PageView.builder(
                      itemCount: onBoardingList.onBoardingList.length,
                      controller: _pageController,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeExtraLarge,
                            vertical: Dimensions.paddingSizeDefault,
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: Image.asset(
                                  onBoardingList.onBoardingList[index].imageUrl,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: Dimensions.paddingSizeLarge),
                              Text(
                                onBoardingList.onBoardingList[index].title,
                                style: AppTextStyles.headlineMedium.copyWith(
                                  color: AppColors.textPrimary(context),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: Dimensions.paddingSizeSmall),
                              Text(
                                onBoardingList.onBoardingList[index].description,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary(context),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      onPageChanged: (index) {
                        onBoardingList.changeSelectIndex(index);
                      },
                    ),
                  ),
                  const SizedBox(height: 36),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _pageIndicators(onBoardingList.onBoardingList, context),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: CustomButton(
                      radius: Dimensions.radiusDefault,
                      buttonText: onBoardingList.selectedIndex == onBoardingList.onBoardingList.length - 1
                          ? getTranslated('GET_STARTED', context)!
                          : getTranslated('NEXT', context)!,
                      onTap: () {
                        if (Provider.of<OnBoardingProvider>(context, listen: false).selectedIndex == onBoardingList.onBoardingList.length - 1) {
                          Provider.of<SplashProvider>(context, listen: false).disableIntro();
                          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const AuthScreen()));
                        } else {
                          _pageController.animateToPage(Provider.of<OnBoardingProvider>(context, listen: false).selectedIndex+1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _pageIndicators(var onBoardingList, BuildContext context) {
    List<Widget> indicators = [];
    final selected = Provider.of<OnBoardingProvider>(context).selectedIndex;

    for (int i = 0; i < onBoardingList.length; i++) {
      final isSelected = i == selected;
      indicators.add(
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: isSelected ? 22 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).primaryColor : AppColors.outline(context),
            borderRadius: BorderRadius.circular(Dimensions.radiusPill),
          ),
        ),
      );
    }
    return indicators;
  }
}
