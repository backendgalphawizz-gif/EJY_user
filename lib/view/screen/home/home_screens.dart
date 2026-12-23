import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/user_info_model.dart';

import 'package:flutter_sixvalley_ecommerce/helper/product_type.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/banner_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/brand_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/cart_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/category_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/featured_deal_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/flash_deal_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/home_category_product_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/product_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/referal_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/search_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/theme_provider.dart';
// import 'package:flutter_sixvalley_ecommerce/provider/top_restaurants_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/top_seller_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/title_row.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/brand/all_brand_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/cart/cart_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/all_category_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/featureddeal/featured_deal_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/announcement.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/banners_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/brand_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/category_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/featured_deal_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/featured_product_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/flash_deals_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/footer_banner.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/home_category_product_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/latest_product_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/main_section_banner.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/products_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/flashdeal/flash_deal_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/recommended_product_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/todys_special_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/top_restaurants_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/top_seller_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/product/view_all_product_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/search/search_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/topSeller/all_top_seller_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/map_location_helper.dart';
// import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:provider/provider.dart';

import '../../../provider/localization_provider.dart';
import '../../../provider/notification_provider.dart';
import '../../../provider/profile_provider.dart';
import '../../../provider/wishlist_provider.dart';
import '../category/all_service_category_screen.dart';
import '../category/service_view_screen.dart';
import '../notification/notification_screen.dart';
import '../profile/address_list_screen.dart';

String? lat;
String? long;
String? state;
String? city;
String? area;
String? pincode;
String? address;

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  bool _isRefreshing = false;

  void _applyLocationFromMap(Map<String, String> data) {
    address = data['address'] ?? '';
    lat = data['lat'] ?? '';
    long = data['long'] ?? '';
    area = data['area'] ?? '';
    city = data['city'] ?? '';
    state = data['state'] ?? '';
    pincode = data['pincode'] ?? '';
    if (city != null && city!.isNotEmpty) {
      Provider.of<ProfileProvider>(Get.context!, listen: false)
          .setSelectCity(city!);
    }
  }

  Map<String, String> _currentLocationMap() {
    return {
      'address': address ?? '',
      'lat': lat ?? '',
      'long': long ?? '',
      'area': area ?? '',
      'city': city ?? '',
      'state': state ?? '',
      'pincode': pincode ?? '',
    };
  }

  void _persistSelectedLocation() {
    if (address == null || address!.trim().isEmpty) return;
    Provider.of<ProfileProvider>(Get.context!, listen: false)
        .saveSelectedHomeLocation(_currentLocationMap());
  }

  /// Saved map location wins over profile API (profile may not store picker address).
  void _restoreLocationAfterProfileLoad() {
    final saved = Provider.of<ProfileProvider>(Get.context!, listen: false)
        .getSelectedHomeLocation();
    if (saved != null && (saved['address'] ?? '').trim().isNotEmpty) {
      _applyLocationFromMap(saved);
      return;
    }

    final profile =
        Provider.of<ProfileProvider>(Get.context!, listen: false).userInfoModel;
    address = profile?.address ?? '';
    lat = profile?.lat ?? '';
    long = profile?.long ?? '';
    area = profile?.area ?? '';
    city = profile?.city ?? '';
    state = profile?.state ?? '';
    pincode = profile?.zipcode ?? '';
    if (city != null && city!.isNotEmpty) {
      Provider.of<ProfileProvider>(Get.context!, listen: false)
          .setSelectCity(city!);
    }
  }

  void _loadSavedLocationFromPrefs() {
    final saved = Provider.of<ProfileProvider>(context, listen: false)
        .getSelectedHomeLocation();
    if (saved != null && (saved['address'] ?? '').trim().isNotEmpty) {
      _applyLocationFromMap(saved);
      if (mounted) setState(() {});
    }
  }

  Future<void> _loadData(bool reload) async {
    _loadSavedLocationFromPrefs();

    Provider.of<ProfileProvider>(Get.context!, listen: false)
        .getUserInfo(Get.context!)
        .then((value) {
      _restoreLocationAfterProfileLoad();
      if (mounted) setState(() {});
    });

    await Provider.of<NotificationProvider>(context, listen: false)
        .initNotificationList(context);
    // await Provider.of<ReferalProvider>(context, listen: false).initReferalList(context);
    Provider.of<WishListProvider>(context, listen: false).initWishList(
      context,
      Provider.of<LocalizationProvider>(context, listen: false)
          .locale
          .countryCode,
    );
    await Provider.of<BannerProvider>(Get.context!, listen: false)
        .getBannerList(reload);
    await Provider.of<BannerProvider>(Get.context!, listen: false)
        .getFooterBannerList();
    await Provider.of<BannerProvider>(Get.context!, listen: false)
        .getMainSectionBanner();
    await Provider.of<CategoryProvider>(Get.context!, listen: false)
        .getCategoryList(reload);
    await Provider.of<CategoryProvider>(Get.context!, listen: false)
        .getServiceCategoryList(reload);
    await Provider.of<HomeCategoryProductProvider>(Get.context!, listen: false)
        .getHomeCategoryProductList(reload);
    await Provider.of<TopSellerProvider>(Get.context!, listen: false)
        .getTopSellerList(reload);
    await Provider.of<BrandProvider>(Get.context!, listen: false)
        .getBrandList(reload);
    await Provider.of<ProductProvider>(Get.context!, listen: false)
        .getLatestProductList(1, reload: reload);
    await Provider.of<ProductProvider>(Get.context!, listen: false)
        .getFeaturedProductList('1', reload: reload);
    await Provider.of<FeaturedDealProvider>(Get.context!, listen: false)
        .getFeaturedDealList(reload);
    await Provider.of<ProductProvider>(Get.context!, listen: false)
        .getLProductList('1', reload: reload);
    await Provider.of<ProductProvider>(Get.context!, listen: false)
        .getRecommendedProduct();

    // await Provider.of<TopRestaurantsProvider>(Get.context!, listen: false).getTopRestaurantsList(reload);
    // await Provider.of<TopRestaurantsProvider>(Get.context!, listen: false).getTodaysSpecialList(reload);
  }

  void passData(int index, String title) {
    index = index;
    title = title;
  }

  bool singleVendor = false;

  /// Call from dashboard when user taps Home tab again.
  Future<void> refreshHome({bool showIndicator = false}) async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    try {
      await _loadData(true);
      if (mounted) {
        await Provider.of<FlashDealProvider>(context, listen: false)
            .getMegaDealList(true, false);
      }
    } finally {
      _isRefreshing = false;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    singleVendor = Provider.of<SplashProvider>(context, listen: false)
            .configModel!
            .businessMode ==
        "single";
    Provider.of<FlashDealProvider>(context, listen: false)
        .getMegaDealList(true, true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadSavedLocationFromPrefs();
    });

    _loadData(false);

    if (Provider.of<AuthProvider>(context, listen: false).isLoggedIn()) {
      Provider.of<CartProvider>(context, listen: false).uploadToServer(context);
      Provider.of<CartProvider>(context, listen: false).getCartDataAPI(context);
    } else {
      Provider.of<CartProvider>(context, listen: false).getCartData();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String?> types = [
      getTranslated('new_arrival', context),
      getTranslated('top_product', context),
      getTranslated('best_selling', context),
      getTranslated('discounted_product', context)
    ];
    final primaryColor = Theme.of(context).primaryColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: primaryColor,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: ColorResources.getHomeBg(context),
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            backgroundColor: Theme.of(context).highlightColor,
            onRefresh: () => refreshHome(),
            child: Stack(
              children: [
                CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    // App Bar
                    SliverAppBar(
                      pinned: true,
                      toolbarHeight: 56,
                      elevation: 0,
                      centerTitle: false,
                      automaticallyImplyLeading: false,
                      backgroundColor: primaryColor,
                      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
                        statusBarColor: primaryColor,
                        statusBarIconBrightness: Brightness.light,
                      ),
                      title: Row(
                        children: [
                          Image.asset(
                            Images.ejyHeader,
                            height: 38,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Image.asset(
                              Images.logoWithNameWhite,
                              height: 38,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                            onPressed: () {
                              Provider.of<SearchProvider>(context,
                                      listen: false)
                                  .prepareSearchScreen();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SearchScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.search,
                              color: ColorResources.white,
                              size: 26,
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const NotificationScreen(),
                              ),
                            ),
                            icon: const Icon(
                              Icons.notifications_none_outlined,
                              color: ColorResources.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(Dimensions.radiusLarge),
                        ),
                      ),
                      bottom: PreferredSize(
                        preferredSize: const Size.fromHeight(62),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Dimensions.homePagePadding,
                            4,
                            Dimensions.homePagePadding,
                            14,
                          ),
                          child: _buildLocationField(context),
                        ),
                      ),
                    ),

                    /// Search Button For Location
                    // SliverPersistentHeader(
                    //     pinned: true,
                    //     delegate: SliverDelegate(
                    //         child: InkWell(
                    //       onTap: () => Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //               builder: (_) => const AddressListScreen())),
                    //       child: Container(
                    //         padding: const EdgeInsets.symmetric(
                    //           horizontal: Dimensions
                    //               .homePagePadding, /*vertical: Dimensions.paddingSizeExtraExtraSmall*/
                    //         ),
                    //         // color: Colors.black,
                    //         alignment: Alignment.center,
                    //         child: Container(
                    //           padding: const EdgeInsets.only(
                    //             left: Dimensions.homePagePadding,
                    //             right: Dimensions.paddingSizeExtraSmall,
                    //             /*top: Dimensions.paddingSizeExtraSmall, bottom: Dimensions.paddingSizeExtraExtraSmall,*/
                    //           ),
                    //           height: 40,
                    //           alignment: Alignment.centerLeft,
                    //           decoration: BoxDecoration(
                    //             color: Theme.of(context).cardColor,
                    //             border: Border.all(color: Colors.grey, width: 2),
                    //             boxShadow: [
                    //               BoxShadow(
                    //                   color: Colors.grey[
                    //                       Provider.of<ThemeProvider>(context)
                    //                               .darkTheme
                    //                           ? 900
                    //                           : 200]!,
                    //                   spreadRadius: 1,
                    //                   blurRadius: 1)
                    //             ],
                    //             borderRadius: BorderRadius.circular(
                    //                 Dimensions.paddingSizeSmall),
                    //           ),
                    //           child: Row(
                    //               // mainAxisAlignment : MainAxisAlignment.spaceBetween,
                    //               children: [
                    //                 // Text(getTranslated('SEARCH_HINT', context)!,
                    //                 //     style: robotoRegular.copyWith(color: Theme.of(context).hintColor)),
                    //
                    //                 Container(
                    //                   //width: 40,
                    //                   // height: 40,
                    //                   decoration: BoxDecoration(
                    //                       //color: Theme.of(context).primaryColor,
                    //                       borderRadius: const BorderRadius.all(
                    //                           Radius.circular(Dimensions
                    //                               .paddingSizeExtraSmall))),
                    //                   child: Icon(
                    //                     Icons.location_on_outlined,
                    //                     size: 30,
                    //                     color: Colors
                    //                         .grey, /*color: Theme.of(context).cardColor, size: Dimensions.iconSizeSmall*/
                    //                   ),
                    //                 ),
                    //                 SizedBox(
                    //                   width: 10,
                    //                 ),
                    //
                    //                 Text(
                    //                   getTranslated('Location', context)!,
                    //                   style: robotoRegular.copyWith(
                    //                       color: Theme.of(context).hintColor,
                    //                       fontSize: 15),
                    //                 ),
                    //               ]),
                    //         ),
                    //       ),
                    //     ))),

                    // SliverPersistentHeader(
                    //     pinned: true,
                    //     delegate: SliverDelegate(
                    //         child: InkWell(
                    //       onTap: () {
                    //         // Navigator.push(
                    //         //   context,
                    //         //   MaterialPageRoute(
                    //         //       builder: (_) => const AddressListScreen()));
                    //       },
                    //       child: Container(
                    //         height: 15,
                    //       ),
                    //     ))),

                    ///
                    // SliverPersistentHeader(
                    //     pinned: true,
                    //     delegate: SliverDelegate(
                    //         child: InkWell(
                    //       onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                    //           child: Container(
                    //
                    //             padding: const EdgeInsets.symmetric(
                    //               horizontal: Dimensions.homePagePadding, vertical: Dimensions.paddingSizeSmall),
                    //             color: ColorResources.getHomeBg(context),
                    //             alignment: Alignment.center,
                    //             child: Container(padding: const EdgeInsets.only(
                    //               left: Dimensions.homePagePadding, right: Dimensions.paddingSizeExtraSmall,
                    //               top: Dimensions.paddingSizeExtraSmall, bottom: Dimensions.paddingSizeExtraSmall,
                    //             ),
                    //               height: 60, alignment: Alignment.centerLeft,
                    //               decoration: BoxDecoration(color: Theme.of(context).cardColor,
                    //                 boxShadow: [BoxShadow(color: Colors.grey[Provider.of<ThemeProvider>(context).darkTheme ?
                    //                 900 : 200]!, spreadRadius: 1, blurRadius: 1)],
                    //                 borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),),
                    //               child: Row(mainAxisAlignment : MainAxisAlignment.spaceBetween, children: [
                    //
                    //                 Text(getTranslated('SEARCH_HINT', context)!,
                    //                     style: robotoRegular.copyWith(color: Theme.of(context).hintColor)),
                    //
                    //                 Container(
                    //                   width: 40,height: 40,decoration: BoxDecoration(color: Theme.of(context).primaryColor,
                    //                     borderRadius: const BorderRadius.all(Radius.circular(Dimensions.paddingSizeExtraSmall))
                    //                 ),
                    //                   child: Icon(Icons.search, color: Theme.of(context).cardColor, size: Dimensions.iconSizeSmall),
                    //                 ),
                    //           ]),
                    //         ),
                    //       ),
                    //     ))),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            Dimensions.homePagePadding,
                            16,
                            Dimensions.homePagePadding,
                            0),
                        child: Column(
                          children: [
                            const BannersView(),
                            const SizedBox(
                                height: Dimensions.paddingSizeExtraSmall),
                            // Category
                            Consumer<CategoryProvider>(
                              builder: (context, categoryProvider, _) {
                                final showViewAll = categoryProvider
                                        .serviceCategoryList.length >
                                    6;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal:
                                        Dimensions.paddingSizeExtraExtraSmall,
                                    vertical:
                                        Dimensions.paddingSizeExtraExtraSmall,
                                  ),
                                  child: TitleRow(
                                    title: 'Service Categories',
                                    onTap: showViewAll
                                        ? () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AllServiceCategoryScreen(
                                                  fromWhere: true,
                                                ),
                                              ),
                                            )
                                        : null,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            const ServiceViewScreen(isHomePage: true),
                            const SizedBox(height: 16),
                            // Padding(
                            //   padding: const EdgeInsets.symmetric(
                            //       horizontal:
                            //           Dimensions.paddingSizeExtraExtraSmall,
                            //       vertical:
                            //           Dimensions.paddingSizeExtraExtraSmall),
                            //   child: TitleRow(
                            //       title: 'Product Categories',
                            //       onTap: () => Navigator.push(
                            //           context,
                            //           MaterialPageRoute(
                            //               builder: (_) => AllCategoryScreen(
                            //                     fromWhere: true,
                            //                   )))),
                            // ),

                            // const SizedBox(
                            //     height: Dimensions.paddingSizeExtraSmall),
                            //
                            // SizedBox(
                            //   height: 10,
                            // ),
                            // CategoryView(isHomePage: true),
                            //Today's Special
                            // Padding(
                            //   padding: const EdgeInsets.symmetric(
                            //       horizontal:
                            //           Dimensions.paddingSizeExtraExtraSmall,
                            //       vertical: 0),
                            //   child: TitleRow(
                            //     title: getTranslated("Today's Special", context),
                            //     // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllCategoryScreen()))
                            //   ),
                            // ),
                            // const SizedBox(height: Dimensions.paddingSizeSmall),

                            // const Padding(
                            //   padding: EdgeInsets.only(
                            //       bottom: Dimensions.paddingSizeExtraSmall,
                            //       top: Dimensions.paddingSizeExtraSmall),
                            //   child: TodaysSpecialView(),
                            // ),

                            // Padding(
                            //   padding: const EdgeInsets.symmetric(
                            //       horizontal:
                            //           Dimensions.paddingSizeExtraExtraSmall,
                            //       vertical: Dimensions.paddingSizeExtraSmall),
                            //   child: TitleRow(
                            //     title: getTranslated(
                            //         'Top Rated Restaurants', context),
                            //     // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllCategoryScreen()))
                            //   ),
                            // ),
                            //   const SizedBox(height: Dimensions.paddingSizeSmall),
                            // const Padding(
                            //   padding: EdgeInsets.only(
                            //       bottom: Dimensions.homePagePadding),
                            //   child: TopRestaurantsView(isHomePage: true),
                            // ),
                            // Mega Deal
                            // Consumer<FlashDealProvider>(
                            //   builder: (context, flashDeal, child) {
                            //     return (flashDeal.flashDeal != null &&
                            //             flashDeal.flashDealList.isNotEmpty)
                            //         ? TitleRow(
                            //             title:
                            //                 getTranslated('flash_deal', context),
                            //             eventDuration: flashDeal.flashDeal != null
                            //                 ? flashDeal.duration
                            //                 : null,
                            //             onTap: () {
                            //               Navigator.push(
                            //                   context,
                            //                   MaterialPageRoute(
                            //                       builder: (_) =>
                            //                           const FlashDealScreen()));
                            //             },
                            //             isFlash: true,
                            //           )
                            //         : const SizedBox.shrink();
                            //   },
                            // ),
                            //
                            // const SizedBox(height: Dimensions.paddingSizeSmall),
                            // Consumer<FlashDealProvider>(
                            //   builder: (context, megaDeal, child) {
                            //     return (megaDeal.flashDeal != null &&
                            //             megaDeal.flashDealList.isNotEmpty)
                            //         ? SizedBox(
                            //             height:
                            //                 MediaQuery.of(context).size.width *
                            //                     .77,
                            //             child: const Padding(
                            //               padding: EdgeInsets.only(
                            //                   bottom: Dimensions.homePagePadding),
                            //               child: FlashDealsView(),
                            //             ))
                            //         : const SizedBox.shrink();
                            //   },
                            // ),

                            // Brand
                            // Provider.of<SplashProvider>(context, listen: false)
                            //             .configModel!
                            //             .brandSetting ==
                            //         "1"
                            //     ? Padding(
                            //         padding: const EdgeInsets.only(
                            //             left: Dimensions.paddingSizeExtraSmall,
                            //             right: Dimensions.paddingSizeExtraSmall,
                            //             bottom: Dimensions.paddingSizeExtraSmall),
                            //         child: TitleRow(
                            //             title: getTranslated('brand', context),
                            //             onTap: () {
                            //               Navigator.push(
                            //                   context,
                            //                   MaterialPageRoute(
                            //                       builder: (_) =>
                            //                           const AllBrandScreen()));
                            //             }),
                            //       )
                            //     : const SizedBox(),
                            // SizedBox(
                            //     height: Provider.of<SplashProvider>(context,
                            //                     listen: false)
                            //                 .configModel!
                            //                 .brandSetting ==
                            //             "1"
                            //         ? Dimensions.paddingSizeSmall
                            //         : 0),
                            // Provider.of<SplashProvider>(context, listen: false)
                            //             .configModel!
                            //             .brandSetting ==
                            //         "1"
                            //     ? const BrandView(isHomePage: true)
                            //     : const SizedBox(),

                            //top seller

                            // singleVendor?const SizedBox():
                            // TitleRow(title: getTranslated('top_seller', context),
                            //   onTap: () {Navigator.push(context, MaterialPageRoute(builder: (_) => const AllTopSellerScreen(topSeller: null,)));},),
                            // singleVendor?const SizedBox(height: 0):const SizedBox(height: Dimensions.paddingSizeSmall),
                            // singleVendor?const SizedBox():
                            // const Padding(
                            //   padding: EdgeInsets.only(bottom: Dimensions.homePagePadding),
                            //   child: TopSellerView(isHomePage: true),
                            // ),

                            //footer banner
                            // Consumer<BannerProvider>(builder: (context, footerBannerProvider, child){
                            //   return footerBannerProvider.footerBannerList != null && footerBannerProvider.footerBannerList!.isNotEmpty?
                            //   const Padding(
                            //     padding: EdgeInsets.only(bottom: Dimensions.homePagePadding),
                            //     child: FooterBannersView(index: 0,),
                            //   ):const SizedBox();
                            // }),
                            //

                            // Featured Products
                            // Consumer<ProductProvider>(
                            //     builder: (context, featured, _) {
                            //   return featured.featuredProductList.isNotEmpty
                            //       ? Padding(
                            //           padding: const EdgeInsets.symmetric(
                            //               horizontal:
                            //                   Dimensions.paddingSizeExtraSmall,
                            //               vertical: Dimensions
                            //                   .paddingSizeExtraExtraSmall),
                            //           child: Padding(
                            //             padding: const EdgeInsets.only(
                            //                 bottom: Dimensions.paddingSizeSmall),
                            //             child: TitleRow(
                            //                 title: getTranslated(
                            //                     'featured_products', context),
                            //                 onTap: () {
                            //                   Navigator.push(
                            //                       context,
                            //                       MaterialPageRoute(
                            //                           builder: (_) => AllProductScreen(
                            //                               productType: ProductType
                            //                                   .featuredProduct)));
                            //                 }),
                            //           ),
                            //         )
                            //       : const SizedBox();
                            // }),
                            // SizedBox(
                            //   height: 20,
                            // ),
                            //
                            // Padding(
                            //   padding: const EdgeInsets.only(
                            //       bottom: Dimensions.homePagePadding),
                            //   child: FeaturedProductView(
                            //     scrollController: _scrollController,
                            //     isHome: true,
                            //   ),
                            // ),

                            // Featured Deal

                            // Consumer<FeaturedDealProvider>(
                            //   builder: (context, featuredDealProvider, child) {
                            //     return  featuredDealProvider.featuredDealProductList.isNotEmpty ?
                            //     Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                            //       child: TitleRow(title: getTranslated('featured_deals', context),
                            //           onTap: () {Navigator.push(context, MaterialPageRoute(builder: (_) => const FeaturedDealScreen()));}),
                            //     ) : const SizedBox.shrink();},),
                            //
                            // Consumer<FeaturedDealProvider>(
                            //   builder: (context, featuredDealProvider, child) {
                            //     return  featuredDealProvider.featuredDealProductList.isNotEmpty ?
                            //    SizedBox(height: featuredDealProvider.featuredDealProductList.length> 4 ? 120 * 4.0 : 120 * (double.parse(featuredDealProvider.featuredDealProductList.length.toString())),
                            //         child: const Padding(
                            //           padding: EdgeInsets.only(bottom: Dimensions.homePagePadding),
                            //           child: FeaturedDealsView(),
                            //         )) : const SizedBox.shrink();},),
                            //
                            //

                            // const Padding(
                            //   padding: EdgeInsets.only(
                            //       bottom: Dimensions.homePagePadding),
                            //   child: RecommendedProductView(),
                            // ),

                            //footer banner
                            // Consumer<BannerProvider>(builder: (context, footerBannerProvider, child){
                            //   return footerBannerProvider.mainSectionBannerList != null &&
                            //       footerBannerProvider.mainSectionBannerList!.isNotEmpty?
                            //   const Padding(
                            //     padding: EdgeInsets.only(bottom: Dimensions.homePagePadding),
                            //     child: MainSectionBannersView(index: 0,),
                            //   ):const SizedBox();
                            //
                            // }),
                            //

                            // Latest Products

                            // Padding(
                            //   padding: const EdgeInsets.symmetric(horizontal: 7,vertical: Dimensions.paddingSizeExtraSmall),
                            //   child: TitleRow(title: getTranslated('latest_products', context),
                            //       onTap: () {Navigator.push(context, MaterialPageRoute(builder: (_) => AllProductScreen(
                            //           productType: ProductType.latestProduct)));}),
                            // ),
                            // const SizedBox(height: Dimensions.paddingSizeSmall),
                            // LatestProductView(scrollController: _scrollController),
                            // const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                            //Home category
                            // const HomeCategoryProductView(isHomePage: true),
                            // const SizedBox(height: Dimensions.homePagePadding),

                            //footer banner
                            // Consumer<BannerProvider>(builder: (context, footerBannerProvider, child){
                            //   return footerBannerProvider.footerBannerList != null && footerBannerProvider.footerBannerList!.length>1?
                            //   const FooterBannersView(index: 1):const SizedBox();
                            // }),
                            // const SizedBox(height: Dimensions.homePagePadding),

                            //Category filter
                            // Consumer<ProductProvider>(
                            //     builder: (ctx, prodProvider, child) {
                            //   return Padding(
                            //     padding: const EdgeInsets.symmetric(
                            //         horizontal: Dimensions.paddingSizeExtraSmall,
                            //         vertical: Dimensions.paddingSizeExtraSmall),
                            //     child: Row(children: [
                            //       Expanded(
                            //           child: Text(
                            //               prodProvider.title == 'xyz'
                            //                   ? getTranslated(
                            //                       'new_arrival', context)!
                            //                   : prodProvider.title!,
                            //               style: titleHeader)),
                            //       prodProvider.latestProductList != null
                            //           ? PopupMenuButton(
                            //               itemBuilder: (context) {
                            //                 return [
                            //                   PopupMenuItem(
                            //                       value: ProductType.newArrival,
                            //                       textStyle:
                            //                           robotoRegular.copyWith(
                            //                         color: Theme.of(context)
                            //                             .hintColor,
                            //                       ),
                            //                       child: Text(getTranslated(
                            //                           'new_arrival', context)!)),
                            //                   PopupMenuItem(
                            //                       value: ProductType.topProduct,
                            //                       textStyle:
                            //                           robotoRegular.copyWith(
                            //                         color: Theme.of(context)
                            //                             .hintColor,
                            //                       ),
                            //                       child: Text(getTranslated(
                            //                           'top_product', context)!)),
                            //                   PopupMenuItem(
                            //                       value: ProductType.bestSelling,
                            //                       textStyle:
                            //                           robotoRegular.copyWith(
                            //                         color: Theme.of(context)
                            //                             .hintColor,
                            //                       ),
                            //                       child: Text(getTranslated(
                            //                           'best_selling', context)!)),
                            //                   PopupMenuItem(
                            //                       value: ProductType
                            //                           .discountedProduct,
                            //                       textStyle:
                            //                           robotoRegular.copyWith(
                            //                         color: Theme.of(context)
                            //                             .hintColor,
                            //                       ),
                            //                       child: Text(getTranslated(
                            //                           'discounted_product',
                            //                           context)!)),
                            //                 ];
                            //               },
                            //               shape: RoundedRectangleBorder(
                            //                   borderRadius: BorderRadius.circular(
                            //                       Dimensions.paddingSizeSmall)),
                            //               child: Padding(
                            //                 padding: const EdgeInsets.symmetric(
                            //                     horizontal:
                            //                         Dimensions.paddingSizeSmall,
                            //                     vertical:
                            //                         Dimensions.paddingSizeSmall),
                            //                 child: Image.asset(
                            //                   Images.dropdown,
                            //                   scale: 3,
                            //                 ),
                            //               ),
                            //               onSelected: (dynamic value) {
                            //                 if (value == ProductType.newArrival) {
                            //                   Provider.of<ProductProvider>(
                            //                           context,
                            //                           listen: false)
                            //                       .changeTypeOfProduct(
                            //                           value, types[0]);
                            //                 } else if (value ==
                            //                     ProductType.topProduct) {
                            //                   Provider.of<ProductProvider>(
                            //                           context,
                            //                           listen: false)
                            //                       .changeTypeOfProduct(
                            //                           value, types[1]);
                            //                 } else if (value ==
                            //                     ProductType.bestSelling) {
                            //                   Provider.of<ProductProvider>(
                            //                           context,
                            //                           listen: false)
                            //                       .changeTypeOfProduct(
                            //                           value, types[2]);
                            //                 } else if (value ==
                            //                     ProductType.discountedProduct) {
                            //                   Provider.of<ProductProvider>(
                            //                           context,
                            //                           listen: false)
                            //                       .changeTypeOfProduct(
                            //                           value, types[3]);
                            //                 }
                            //
                            //                 ProductView(
                            //                     isHomePage: false,
                            //                     productType: value,
                            //                     scrollController:
                            //                         _scrollController);
                            //                 Provider.of<ProductProvider>(context,
                            //                         listen: false)
                            //                     .getLatestProductList(1,
                            //                         reload: true);
                            //               })
                            //           : const SizedBox(),
                            //     ]),
                            //   );
                            // }),
                            // ProductView(
                            //     isHomePage: false,
                            //     productType: ProductType.newArrival,
                            //     scrollController: _scrollController),
                            // const SizedBox(height: Dimensions.homePagePadding),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
                Provider.of<SplashProvider>(context, listen: false)
                            .configModel!
                            .announcement!
                            .status ==
                        '1'
                    ? Positioned(
                        top: MediaQuery.of(context).size.height - 128,
                        left: 0,
                        right: 0,
                        child: Consumer<SplashProvider>(
                          builder: (context, announcement, _) {
                            return (announcement.configModel!.announcement!
                                            .announcement !=
                                        null &&
                                    announcement.onOff)
                                ? AnnouncementScreen(
                                    announcement:
                                        announcement.configModel!.announcement)
                                : const SizedBox();
                          },
                        ),
                      )
                    : const SizedBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refreshForNewLocation() async {
    Provider.of<ProductProvider>(Get.context!, listen: false)
        .clearServiceListCache();
    await Provider.of<CategoryProvider>(Get.context!, listen: false)
        .getServiceCategoryList(true);
    if (mounted) setState(() {});
  }

  void _openLocationPicker(BuildContext context) {
    MapLocationHelper.openPicker(
      context,
      lat: double.tryParse(lat ?? ''),
      lng: double.tryParse(long ?? ''),
      existingAddress: address,
      autoFillIfEmpty: true,
      onPicked: (picked) {
        setState(() {
          state = picked.state;
          city = picked.city;
          area = picked.area;
          pincode = picked.pincode;
          address = picked.formattedAddress;
          lat = picked.lat.toString();
          long = picked.lng.toString();
        });
        Provider.of<ProfileProvider>(Get.context!, listen: false)
            .setSelectCity(city ?? '');
        _persistSelectedLocation();
        _refreshForNewLocation();
      },
    );
  }

  Widget _buildLocationField(BuildContext context) {
    final hasAddress = address?.isNotEmpty == true;
    return Material(
      color: AppColors.surface(context),
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        onTap: () => _openLocationPicker(context),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: Theme.of(context).primaryColor,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasAddress ? address! : 'Select your location',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: hasAddress
                        ? AppColors.textPrimary(context)
                        : AppColors.textMuted(context),
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textMuted(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  SliverDelegate({required this.child});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 70;

  @override
  double get minExtent => 70;

  @override
  bool shouldRebuild(SliverDelegate oldDelegate) {
    return oldDelegate.maxExtent != 70 ||
        oldDelegate.minExtent != 70 ||
        child != oldDelegate.child;
  }
}
