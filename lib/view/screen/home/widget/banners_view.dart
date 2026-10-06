import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/product_model.dart';
import 'package:flutter_sixvalley_ecommerce/provider/banner_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/brand_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/category_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/top_seller_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/product_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/product/brand_and_category_product_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/product/product_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/topSeller/top_seller_product_screen.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class BannersView extends StatelessWidget {
  const BannersView({Key? key}) : super(key: key);

  void _clickBannerRedirect(
      BuildContext context, int? id, Product? product, String? type) {
    final cIndex = Provider.of<CategoryProvider>(context, listen: false)
        .categoryList
        .indexWhere((element) => element.id == id);
    final bIndex = Provider.of<BrandProvider>(context, listen: false)
        .brandList
        .indexWhere((element) => element.id == id);
    final tIndex = Provider.of<TopSellerProvider>(context, listen: false)
        .topSellerList
        .indexWhere((element) => element.id == id);

    if (type == 'category') {
      if (Provider.of<CategoryProvider>(context, listen: false)
              .categoryList[cIndex]
              .name !=
          null) {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BrandAndCategoryProductScreen(
                      isBrand: false,
                      id: id.toString(),
                      name:
                          '${Provider.of<CategoryProvider>(context, listen: false).categoryList[cIndex].name}',
                    )));
      }
    } else if (type == 'product') {
      if (product != null) {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ProductDetails(
                      productId: product.id,
                      slug: product.slug,
                    )));
      }
    } else if (type == 'brand') {
      if (Provider.of<BrandProvider>(context, listen: false)
              .brandList[bIndex]
              .name !=
          null) {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BrandAndCategoryProductScreen(
                      isBrand: true,
                      id: id.toString(),
                      name:
                          '${Provider.of<BrandProvider>(context, listen: false).brandList[bIndex].name}',
                    )));
      }
    } else if (type == 'shop') {
      if (Provider.of<TopSellerProvider>(context, listen: false)
              .topSellerList[tIndex]
              .name !=
          null) {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => TopSellerProductScreen(
                      topSellerId: id,
                      topSeller: Provider.of<TopSellerProvider>(context,
                              listen: false)
                          .topSellerList[tIndex],
                    )));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bannerHeight = width * 0.44;
    final primary = Theme.of(context).primaryColor;

    return Consumer<BannerProvider>(
      builder: (context, bannerProvider, child) {
        if (bannerProvider.mainBannerList == null) {
          return Shimmer.fromColors(
            baseColor: shimmerBase(context),
            highlightColor: shimmerHighlight(context),
            child: Container(
              height: bannerHeight,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                color: shimmerBase(context),
              ),
            ),
          );
        }

        if (bannerProvider.mainBannerList!.isEmpty) {
          return Container(
            height: bannerHeight,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant(context),
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.image_outlined,
                      size: 32, color: AppColors.textMuted(context)),
                  const SizedBox(height: 6),
                  Text(
                    'No banner available',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary(context)),
                  ),
                ],
              ),
            ),
          );
        }

        final count = bannerProvider.mainBannerList!.length;
        final current = bannerProvider.currentIndex ?? 0;

        return Column(
          children: [
            SizedBox(
              height: bannerHeight,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  CarouselSlider.builder(
                    options: CarouselOptions(
                      height: bannerHeight,
                      viewportFraction: 1,
                      autoPlay: count > 1,
                      autoPlayInterval: const Duration(seconds: 4),
                      enlargeCenterPage: false,
                      disableCenter: true,
                      onPageChanged: (index, reason) {
                        Provider.of<BannerProvider>(context, listen: false)
                            .setCurrentIndex(index);
                      },
                    ),
                    itemCount: count,
                    itemBuilder: (context, index, _) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          onTap: () {
                            _clickBannerRedirect(
                              context,
                              bannerProvider.mainBannerList![index].resourceId,
                              bannerProvider.mainBannerList![index]
                                          .resourceType ==
                                      'product'
                                  ? bannerProvider.mainBannerList![index].product
                                  : null,
                              bannerProvider.mainBannerList![index].resourceType,
                            );
                          },
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radiusLarge),
                              boxShadow: AppColors.cardShadow(context),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radiusLarge),
                              child: FadeInImage.assetNetwork(
                                placeholder: Images.placeholder,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: bannerHeight,
                                image:
                                    '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.bannerImageUrl}/${bannerProvider.mainBannerList![index].photo}',
                                imageErrorBuilder: (c, o, s) => Image.asset(
                                  Images.placeholder_3x1,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: bannerHeight,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (count > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(count, (index) {
                          final active = index == current;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: active
                                  ? primary
                                  : Colors.white.withOpacity(0.85),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
