import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/product_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/rating_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_detail_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/product/product_details_screen.dart';
import 'package:provider/provider.dart';

import '../../../data/model/response/service_model.dart';
import '../../../helper/service_location_helper.dart';

class ServiceWidget extends StatelessWidget {
  final ServiceData productModel;
  const ServiceWidget({Key? key, required this.productModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String ratting =
        productModel.rating != null && productModel.rating!.isNotEmpty
            ? productModel.rating![0].average!
            : "0";
print('safgfg gdgsdg${AppConstants.baseUrl}/storage/app/public/product/${productModel.thumbnail}',);
    return InkWell(
      onTap: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => ServiceDetailScreen(productModel: productModel,)));
        // Navigator.push(context, PageRouteBuilder(
        //   transitionDuration: const Duration(milliseconds: 1000),
        //   pageBuilder: (context, anim1, anim2) => ProductDetails(productId: productModel.id,slug: productModel.slug),
        // ));
      },
      child: Container(
        //height: MediaQuery.of(context).size.width/5,
        width: MediaQuery.of(context).size.width / 2.4,
        height: Dimensions.cardHeight1,
        margin: const EdgeInsets.all(6),
        decoration: appCardDecoration(context),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Product Image
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant(context),
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(Dimensions.radiusDefault),
                    topRight: Radius.circular(Dimensions.radiusDefault)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(Dimensions.radiusDefault),
                    topRight: Radius.circular(Dimensions.radiusDefault)),
                child: FadeInImage.assetNetwork(
                  placeholder: Images.placeholder,
                  fit: BoxFit.cover,
                  height: MediaQuery.of(context).size.width / 2.45,
                  image:
                      '${AppConstants.baseUrl}/storage/app/public/product/${productModel.thumbnail}',
                  imageErrorBuilder: (c, o, s) => Image.asset(
                      Images.placeholder_1x1,
                      fit: BoxFit.cover,
                      height: MediaQuery.of(context).size.width / 2.45),
                ),
              ),
            ),

            // Product Details
            Padding(
              padding: const EdgeInsets.only(
                  top: Dimensions.paddingSizeSmall,
                  bottom: 6,
                  left: 8,
                  right: 8),
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(productModel.name ?? '',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.titleSmall.copyWith(
                                  color: AppColors.textPrimary(context)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      RatingBar(
                        rating: double.parse(ratting),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text('${(productModel.rating?.isNotEmpty ?? false) ? (productModel.rating?[0].average) : '0' }',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary(context),
                          )),
                    ]),
                    Builder(
                      builder: (context) {
                        final location = ServiceLocationHelper.listLabel(
                            context, productModel);
                        if (location.isEmpty) {
                          return const SizedBox(
                              height: Dimensions.paddingSizeExtraSmall);
                        }
                        return Padding(
                          padding: const EdgeInsets.only(
                              top: Dimensions.paddingSizeExtraSmall),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.location_on_outlined,
                                  size: 12,
                                  color: AppColors.textMuted(context),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  location,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.start,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontSize: Dimensions.fontSizeExtraSmall,
                                    height: 1.25,
                                    color: AppColors.textMuted(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          productModel.discount != null &&
                                  productModel.discount! > 0
                              ? Text(
                                  PriceConverter.convertPrice(
                                      context, double.parse(productModel.unitPrice.toString())),
                                  style: titleRegular.copyWith(
                                    color: AppColors.textMuted(context),
                                    decoration: TextDecoration.lineThrough,
                                    fontSize: Dimensions.fontSizeExtraSmall,
                                  ),
                                )
                              : const SizedBox.shrink(),
                          productModel.discount != null &&
                                  productModel.discount! > 0
                              ? const SizedBox(width: 10)
                              : const SizedBox(),
                          Text(
                            PriceConverter.convertPrice(
                                context,  double.parse(productModel.unitPrice.toString()),
                                discountType: productModel.discountType,
                                discount: double.parse(productModel.discount.toString()),),
                            style: AppTextStyles.titleMedium.copyWith(
                                color: ColorResources.getPrimary(context),
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    // Container(
                    //   height: 30,
                    //   width: 200,
                    //   decoration: BoxDecoration(
                    //     color: ColorResources.primaryMaterial.withOpacity(.4),
                    //       borderRadius: BorderRadius.circular(10),
                    //       border: Border.all(
                    //           color: ColorResources.primaryMaterial)),
                    //   child: Center(child: const Text('Book Now',style: TextStyle(color: ColorResources.white,fontWeight: FontWeight.bold),)),
                    // )
                  ],
                ),
              ),
            ),
          ]),

          // Off

          productModel.discount! > 0
              ? Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    height: 22,
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeSmall),
                    decoration: BoxDecoration(
                      color: ColorResources.getPrimary(context),
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusPill),
                    ),
                    child: Center(
                      child: Text(
                        PriceConverter.percentageCalculation(
                            context,
                            double.parse(productModel.unitPrice.toString()),
                            double.parse(productModel.discount.toString()),
                            productModel.discountType),
                        style: robotoRegular.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: Dimensions.fontSizeSmall),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          // Positioned(
          //     bottom: 110,
          //     left: 20,
          //     child: Text(
          //       ".",
          //       style: TextStyle(
          //           color:
          //               productModel?.productindicator?.toLowerCase() == "veg"
          //                   ? Colors.green
          //                   : Colors.red,
          //           fontSize: 50),
          //     )),
        ]),
      ),
    );
  }
}
