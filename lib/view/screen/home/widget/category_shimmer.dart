import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/provider/category_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/product_shimmer.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
class CategoryShimmer extends StatelessWidget {
  const CategoryShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final block = shimmerBase(context);
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      itemCount: 6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        return Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: appCardDecoration(context, showShadow: false),
          child: Shimmer.fromColors(
            baseColor: block,
            highlightColor: shimmerHighlight(context),
            enabled: Provider.of<CategoryProvider>(context).categoryList.isEmpty,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: MediaQuery.of(context).size.width / 5.6,
                  width: MediaQuery.of(context).size.width / 5.6,
                  decoration: BoxDecoration(
                    color: block,
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Container(height: 10, color: block, margin: const EdgeInsets.symmetric(horizontal: 10)),
              ],
            ),
          ),
        );
      },
    );
  }
}
