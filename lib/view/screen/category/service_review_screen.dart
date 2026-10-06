import 'package:flutter/material.dart';

import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/section_header.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_review_widget.dart';

import '../../../data/model/response/service_model.dart';

class ServiceReviewScreen extends StatelessWidget {
  final List<Review>? reviewList;
  const ServiceReviewScreen({Key? key, this.reviewList}) : super(key: key);

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        CustomAppBar(title: getTranslated('reviews', context)),

        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeSmall,
            Dimensions.paddingSizeDefault,
            0,
          ),
          child: SectionHeader(title: '${getTranslated('reviews', context)!} (${reviewList!.length})'),
        ),

        Expanded(child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
          itemCount: reviewList!.length,
          itemBuilder: (context, index) {
            return AppCard(
              margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              child: ServiceReviewWidget(reviewModel: reviewList![index]),
            );
          },
        )),

      ]),
    );
  }
}
