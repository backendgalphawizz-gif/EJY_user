import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:shimmer/shimmer.dart';

/// Theme-aware shimmer colors so skeletons look right in light and dark.
Color shimmerBase(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSurfaceVariant
        : const Color(0xFFE9ECF1);

Color shimmerHighlight(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkOutline
        : const Color(0xFFF7F8FA);

class ProductShimmer extends StatelessWidget {
  final bool isEnabled;
  final bool isHomePage;
  const ProductShimmer({Key? key, required this.isEnabled, required this.isHomePage}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color block = shimmerBase(context);
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: (1 / 1.5),
      ),
      itemCount: 4,
      padding: const EdgeInsets.all(0),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        return Container(
          margin: const EdgeInsets.all(6),
          decoration: appCardDecoration(context),
          child: Shimmer.fromColors(
            baseColor: shimmerBase(context),
            highlightColor: shimmerHighlight(context),
            enabled: isEnabled,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                flex: 6,
                child: Container(
                  decoration: BoxDecoration(
                    color: ColorResources.getIconBg(context),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(Dimensions.radiusDefault),
                      topRight: Radius.circular(Dimensions.radiusDefault),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(4)),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Row(children: [
                        Container(
                          height: 12,
                          width: 60,
                          decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(4)),
                        ),
                        const Spacer(),
                        Container(
                          height: 12,
                          width: 36,
                          decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(4)),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}
