import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';

import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/localization_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/wishlist_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/product_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/not_loggedin_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/wishlist/widget/wishlist_widget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class WishListScreen extends StatefulWidget {
  const WishListScreen({Key? key}) : super(key: key);

  @override
  State<WishListScreen> createState() => _WishListScreenState();
}

class _WishListScreenState extends State<WishListScreen> {
  late bool isGuestMode;

  @override
  void initState() {
    super.initState();
    isGuestMode =
        !Provider.of<AuthProvider>(context, listen: false).isLoggedIn();

    if (!isGuestMode) {
      Provider.of<WishListProvider>(context, listen: false).initWishList(
        context,
        Provider.of<LocalizationProvider>(context, listen: false)
            .locale
            .countryCode,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          CustomAppBar(title: getTranslated('FavoriteList', context)),
          Expanded(
            child: isGuestMode
                ? const NotLoggedInWidget()
                : Consumer<WishListProvider>(
                    builder: (context, wishListProvider, child) {
                      return wishListProvider.wishList != null
                          ? wishListProvider.wishList!.isNotEmpty
                              ? RefreshIndicator(
                                  backgroundColor:
                                      Theme.of(context).highlightColor,
                                  onRefresh: () async {
                                    await Provider.of<WishListProvider>(context,
                                            listen: false)
                                        .initWishList(
                                      context,
                                      Provider.of<LocalizationProvider>(context,
                                              listen: false)
                                          .locale
                                          .countryCode,
                                    );
                                  },
                                  child: ListView.builder(
                                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                                    itemCount:
                                        wishListProvider.wishList!.length,
                                    itemBuilder: (context, index) =>
                                        WishListWidget(
                                      product:
                                          wishListProvider.wishList![index],
                                      index: index,
                                    ),
                                  ),
                                )
                              : const AppEmptyView(
                                  icon: Icons.favorite_border_rounded)
                          : const WishListShimmer();
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class WishListShimmer extends StatelessWidget {
  const WishListShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 15,
      padding: const EdgeInsets.all(0),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: shimmerBase(context),
          highlightColor: shimmerHighlight(context),
          enabled: Provider.of<WishListProvider>(context).wishList == null,
          child: ListTile(
            leading:
                Container(height: 50, width: 50, color: shimmerBase(context)),
            title: Container(height: 20, color: shimmerBase(context)),
            subtitle: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(height: 10, width: 70, color: shimmerBase(context)),
                  Container(height: 10, width: 20, color: shimmerBase(context)),
                  Container(height: 10, width: 50, color: shimmerBase(context)),
                ]),
            trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                      height: 15,
                      width: 15,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: shimmerBase(context))),
                  const SizedBox(height: 10),
                  Container(height: 10, width: 50, color: shimmerBase(context)),
                ]),
          ),
        );
      },
    );
  }
}
