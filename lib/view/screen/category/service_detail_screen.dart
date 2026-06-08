import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_from_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_review_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_review_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';
import 'package:provider/provider.dart';
import '../../../data/model/response/service_model.dart';
import '../../../helper/price_converter.dart';
import '../../../helper/seller_details_helper.dart';
import '../../../helper/service_location_helper.dart';
import '../../../provider/seller_provider.dart';
import '../../../provider/service_review_provider.dart';
import '../../../localization/language_constrants.dart';
import '../../../provider/splash_provider.dart';
import '../../../provider/theme_provider.dart';
import '../../../utill/custom_themes.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../basewidget/rating_bar.dart';
import '../product/widget/review_widget.dart';

class ServiceDetailScreen extends StatefulWidget {
  final ServiceData productModel;
  ServiceDetailScreen({Key? key, required this.productModel}) : super(key: key);

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final List<String> imageUrls = [
    'https://via.placeholder.com/600x300',
    'https://via.placeholder.com/600x300?text=Second',
    'https://via.placeholder.com/600x300?text=Third',
  ];

  String? _locationText;
  bool _loadingLocation = false;
  ResolvedSellerInfo? _sellerInfo;
  bool _loadingSeller = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveLocation();
      _resolveSeller();
      final serviceId = widget.productModel.id?.toString();
      if (serviceId != null && serviceId.isNotEmpty) {
        Provider.of<ServiceReviewProvider>(context, listen: false)
            .loadServiceReviews(serviceId);
      }
    });
  }

  Future<void> _resolveSeller() async {
    if (!mounted) return;
    final sellerId = ServiceLocationHelper.sellerIdFor(widget.productModel);
    setState(() => _loadingSeller = true);

    final seed =
        SellerDetailsHelper.fromServiceSeller(widget.productModel.seller);
    final resolved = await SellerDetailsHelper.resolve(
      context,
      sellerId: sellerId,
      seed: seed,
    );

    if (!mounted) return;
    setState(() {
      _sellerInfo = resolved;
      _loadingSeller = false;
    });
  }

  Future<void> _resolveLocation() async {
    if (!mounted) return;
    var text = ServiceLocationHelper.resolve(context, widget.productModel);
    if (text.isNotEmpty) {
      setState(() => _locationText = text);
      return;
    }

    final sellerId = ServiceLocationHelper.sellerIdFor(widget.productModel);
    if (sellerId == null) return;

    setState(() => _loadingLocation = true);
    await Provider.of<SellerProvider>(context, listen: false)
        .initSeller(sellerId.toString(), context);
    if (!mounted) return;

    final shopAddress = ServiceLocationHelper.clean(
      Provider.of<SellerProvider>(context, listen: false)
          .sellerModel
          ?.seller
          ?.shop
          ?.address,
    );
    if (shopAddress.isNotEmpty) {
      text = shopAddress;
    }

    setState(() {
      _loadingLocation = false;
      if (text.isNotEmpty) _locationText = text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            InkWell(
              onTap: () {
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DashBoardScreen(),
                    ));
              },
              // onTap: widget.isFromWishList? () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const WishListScreen())):
              //     () => Navigator.pop(context),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: const Icon(Icons.home, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Text(
              'Service Details',
              style: robotoRegular.copyWith(
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ]),
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 20,
                ),
                CarouselSlider(
                  options: CarouselOptions(
                    height: 200.0,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    aspectRatio: 16 / 9,
                    viewportFraction: 1,
                  ),
                  items: List<String>.from(
                          json.decode(widget.productModel.images ?? ''))
                      .map((url) {
                    return Builder(
                      builder: (BuildContext context) {
                        return Card(
                          elevation: 7,
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            margin: EdgeInsets.symmetric(horizontal: 5.0),
                            // decoration: BoxDecoration(color: Colors.amber),
                            child: Image.network(
                              '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.productImageUrl}/${url}',
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  PriceConverter.convertPrice(
                    context,
                    double.parse(widget.productModel.unitPrice.toString()),
                    discountType: widget.productModel.discountType,
                    discount:
                        double.parse(widget.productModel.discount.toString()),
                  ),
                  style: titilliumSemiBold.copyWith(
                    color: ColorResources.getPrimary(context),
                    fontSize: 18,
                  ),
                ),
                widget.productModel.discount != null &&
                        widget.productModel.discount! > 0
                    ? const SizedBox(width: 10)
                    : SizedBox(),
                widget.productModel.discount != null &&
                        widget.productModel.discount! > 0
                    ? Text(
                        PriceConverter.convertPrice(
                          context,
                          double.parse(
                              widget.productModel.unitPrice.toString()),
                        ),
                        style: titleRegular.copyWith(
                          color: ColorResources.getRed(context),
                          decoration: TextDecoration.lineThrough,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      )
                    : const SizedBox.shrink(),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  widget.productModel.name ?? '',
                  style: robotoRegular.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColorResources.black,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _loadingLocation && (_locationText == null)
                          ? Text(
                              getTranslated('loading', context) ?? 'Loading...',
                              style: robotoRegular.copyWith(
                                  fontSize: 16, color: Colors.grey),
                            )
                          : Text(
                              _locationText ??
                                  ServiceLocationHelper.formatFromSeller(
                                      widget.productModel.seller),
                              style: robotoRegular.copyWith(
                                  fontSize: 16, color: Colors.grey),
                            ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 15,
                ),
                Text(
                  'Details',
                  style: robotoRegular.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
                Html(
                  data: widget.productModel.details ?? '',
                  style: {
                    "body": Style(
                      fontSize: FontSize(16),
                      color: Colors.grey,
                      fontFamily: 'Roboto',
                    ),
                  },
                ),
                // Text(widget.productModel.details ?? '',
                //     style:
                //         robotoRegular.copyWith(fontSize: 16, color: Colors.grey)),
                SizedBox(
                  height: 10,
                ),
                Text(
                  'Seller Details',
                  style: robotoRegular.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColorResources.black,
                  ),
                ),
                Builder(
                  builder: (context) {
                    final seller = _sellerInfo ??
                        SellerDetailsHelper.fromServiceSeller(
                            widget.productModel.seller);
                    final sellerImage =
                        seller.image ?? widget.productModel.seller?.image;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: FadeInImage.assetNetwork(
                                    placeholder: Images.placeholder,
                                    height: Dimensions.chooseReviewImageSize,
                                    width: Dimensions.chooseReviewImageSize,
                                    fit: BoxFit.cover,
                                    image:
                                        '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.sellerImageUrl}/${sellerImage ?? ''}',
                                    imageErrorBuilder:
                                        (context, error, stackTrace) =>
                                            Image.asset(
                                      Images.placeholder,
                                      height: Dimensions.chooseReviewImageSize,
                                      width: Dimensions.chooseReviewImageSize,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Text(
                                    seller.display(seller.name,
                                        fallback: 'Seller'),
                                    style: robotoRegular.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if (_loadingSeller) ...[
                              const SizedBox(height: 12),
                              const LinearProgressIndicator(minHeight: 2),
                            ],
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Icon(Icons.phone,
                                    color: ColorResources.primaryMaterial,
                                    size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    seller.display(
                                      seller.phone.isNotEmpty
                                          ? seller.phone
                                          : widget.productModel.seller?.phone,
                                    ),
                                    style: robotoRegular.copyWith(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(Icons.email_outlined,
                                    color: ColorResources.primaryMaterial,
                                    size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    seller.display(
                                      seller.email.isNotEmpty
                                          ? seller.email
                                          : widget.productModel.seller?.email,
                                    ),
                                    style: robotoRegular.copyWith(fontSize: 16),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.location_on_outlined,
                                    color: ColorResources.primaryMaterial,
                                    size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    seller.display(
                                      seller.address.isNotEmpty
                                          ? seller.address
                                          : ServiceLocationHelper
                                              .formatFromSeller(
                                                  widget.productModel.seller),
                                    ),
                                    style: robotoRegular.copyWith(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Container(
                  width: MediaQuery.of(context).size.width,
                  margin:
                      const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  color: Theme.of(context).cardColor,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          getTranslated('customer_reviews', context)!,
                          style: titilliumSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeLarge),
                        ),
                        const SizedBox(
                          height: Dimensions.paddingSizeDefault,
                        ),
                        Consumer<ServiceReviewProvider>(
                          builder: (context, reviewProvider, _) {
                            final fallbackAvg =
                                (widget.productModel.rating?.isNotEmpty ??
                                        false)
                                    ? double.tryParse(widget
                                            .productModel.rating![0].average
                                            .toString()) ??
                                        0.0
                                    : 0.0;
                            final double avg = reviewProvider.averageRating > 0
                                ? reviewProvider.averageRating
                                : fallbackAvg;
                            final reviews = reviewProvider.reviews ??
                                widget.productModel.reviews ??
                                [];
                            final total = reviewProvider.totalReviews > 0
                                ? reviewProvider.totalReviews
                                : reviews.length;

                            return Column(
                              children: [
                                Container(
                                  width: 230,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: ColorResources.visitShop(context),
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.paddingSizeExtraLarge),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      RatingBar(rating: avg, size: 18),
                                      const SizedBox(
                                          width: Dimensions.paddingSizeDefault),
                                      Text(
                                          '${avg.toStringAsFixed(1)} ${getTranslated('out_of_5', context)}'),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                    height: Dimensions.paddingSizeDefault),
                                Text(
                                    '${getTranslated('total', context)} $total ${getTranslated('reviews', context)}'),
                                if (reviewProvider.isLoading)
                                  const ReviewShimmer()
                                else if (reviews.isNotEmpty)
                                  ServiceReviewWidget(
                                      reviewModel: reviews.first)
                                else
                                  const SizedBox(),
                                InkWell(
                                  onTap: () {
                                    if (reviews.length > 1) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ServiceReviewScreen(
                                            reviewList: reviews,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: reviews.length > 1
                                      ? Text(
                                          getTranslated('view_more', context)!,
                                          style: titilliumRegular.copyWith(
                                            color:
                                                Theme.of(context).primaryColor,
                                          ),
                                        )
                                      : const SizedBox(),
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(
                          height: 30,
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ServiceFromScreen(
                                    productModel: widget.productModel,
                                    sellerId: widget.productModel.seller?.id
                                            .toString() ??
                                        '',
                                    serviceId:
                                        widget.productModel.id.toString() ?? '',
                                    // amount: PriceConverter.convertPrice1(
                                    //     context,
                                    //     double.parse(widget.productModel.unitPrice
                                    //         .toString()),
                                    //     discountType:
                                    //         widget.productModel.discountType,
                                    //     discount: double.parse(widget
                                    //         .productModel.discount
                                    //         .toString())),
                                  ),
                                ));
                          },
                          child: Center(
                              child: Container(
                            height: 50,
                            width: 250,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                                child: Text(
                              'Book Now',
                              style: TextStyle(
                                  color: ColorResources.white,
                                  fontWeight: FontWeight.bold),
                            )),
                          )),
                        )
                      ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
