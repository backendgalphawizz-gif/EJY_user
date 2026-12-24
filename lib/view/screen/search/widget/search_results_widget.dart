import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_widget.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class SearchResultsWidget extends StatelessWidget {
  final List<ServiceData> services;

  const SearchResultsWidget({
    Key? key,
    required this.services,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      child: Column(
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: getTranslated('searched_services', context) ??
                      'Searched Services',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.textPrimary(context),
                  ),
                ),
                TextSpan(
                  text:
                      ' (${services.length} ${getTranslated('item_found', context)})',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Expanded(
            child: StaggeredGridView.countBuilder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.zero,
              crossAxisCount: 2,
              itemCount: services.length,
              staggeredTileBuilder: (_) => const StaggeredTile.fit(1),
              itemBuilder: (context, index) =>
                  ServiceWidget(productModel: services[index]),
            ),
          ),
        ],
      ),
    );
  }
}
