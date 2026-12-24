import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/section_header.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_from_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_review_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_review_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';
import 'package:provider/provider.dart';
import '../../../data/model/response/service_model.dart';
import '../../../helper/price_converter.dart';
import '../../../helper/seller_details_helper.dart';
import '../../../helper/service_location_helper.dart';
import '../../../provider/product_provider.dart';
import '../../../provider/seller_provider.dart';
import '../../../provider/service_review_provider.dart';
import '../../../localization/language_constrants.dart';
import '../../../provider/splash_provider.dart';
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

  late ServiceData _service;
  String? _locationText;
  bool _loadingLocation = false;
  ResolvedSellerInfo? _sellerInfo;
  bool _loadingSeller = false;
  int _currentImage = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.productModel;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveLocation();
      _resolveSeller();
      final serviceId = _service.id?.toString();
      if (serviceId != null && serviceId.isNotEmpty) {
        Provider.of<ServiceReviewProvider>(context, listen: false)
            .loadServiceReviews(serviceId);
      }
    });
  }

  Future<void> _refreshServiceDetails() async {
    final serviceId = _service.id;
    final categoryId = _service.categoryId ?? '';
    if (serviceId != null && categoryId.isNotEmpty) {
      final fresh = await Provider.of<ProductProvider>(context, listen: false)
          .fetchServiceById(categoryId: categoryId, serviceId: serviceId);
      if (!mounted) return;
      if (fresh != null) {
        setState(() {
          _service = fresh;
          _currentImage = 0;
        });
      }
    }
    if (!mounted) return;
    final idStr = _service.id?.toString();
    await Future.wait([
      _resolveLocation(force: true),
      _resolveSeller(force: true),
      if (idStr != null && idStr.isNotEmpty)
        Provider.of<ServiceReviewProvider>(context, listen: false)
            .loadServiceReviews(idStr),
    ]);
  }

  Future<void> _resolveSeller({bool force = false}) async {
    if (!mounted) return;
    final sellerId = ServiceLocationHelper.sellerIdFor(_service);
    setState(() => _loadingSeller = true);

    final seed = SellerDetailsHelper.fromServiceSeller(_service.seller);
    final resolved = await SellerDetailsHelper.resolve(
      context,
      sellerId: sellerId,
      seed: seed,
      force: force,
    );

    if (!mounted) return;
    setState(() {
      _sellerInfo = resolved;
      _loadingSeller = false;
    });
  }

  Future<void> _resolveLocation({bool force = false}) async {
    if (!mounted) return;
    var text = ServiceLocationHelper.resolve(context, _service);
    if (text.isNotEmpty && !force) {
      setState(() => _locationText = text);
      return;
    }

    final sellerId = ServiceLocationHelper.sellerIdFor(_service);
    if (sellerId == null) {
      if (text.isNotEmpty) setState(() => _locationText = text);
      return;
    }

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

  List<String> _serviceImages() {
    try {
      return List<String>.from(json.decode(_service.images ?? ''));
    } catch (_) {
      return <String>[];
    }
  }

  void _openBookingForm() {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ServiceFromScreen(
            productModel: _service,
            sellerId: _service.seller?.id.toString() ?? '',
            serviceId: _service.id.toString(),
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final images = _serviceImages();
    final hasDiscount = _service.discount != null && _service.discount! > 0;
    final finalPrice = PriceConverter.convertPrice(
      context,
      double.parse(_service.unitPrice.toString()),
      discountType: _service.discountType,
      discount: double.parse(_service.discount.toString()),
    );
    final addressText = _locationText ??
        ServiceLocationHelper.formatFromSeller(_service.seller);
    final kmText = ServiceLocationHelper.formatKm(
        ServiceLocationHelper.distanceKm(_service));
    final locationLabel = kmText.isNotEmpty && addressText.isNotEmpty
        ? '$kmText · $addressText'
        : (kmText.isNotEmpty ? kmText : addressText);

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: AppColors.background(context),
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(children: [
            IconButton(
              tooltip: 'Home',
              onPressed: () {
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DashBoardScreen(),
                    ));
              },
              icon:
                  const Icon(Icons.home_rounded, color: Colors.white, size: 22),
            ),
            Text(
              'Service Details',
              style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
            ),
          ]),
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: primary,
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeSmall,
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeSmall,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            border: Border(top: BorderSide(color: AppColors.outline(context))),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getTranslated('total', context) ?? 'Price',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary(context)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      finalPrice,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: ColorResources.getPrimary(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              Expanded(
                child: CustomButton(
                  buttonText: 'Book Now',
                  icon: Icons.event_available_rounded,
                  radius: Dimensions.radiusDefault,
                  onTap: _openBookingForm,
                ),
              ),
            ],
          ),
        ),
        body: RefreshIndicator(
          color: primary,
          onRefresh: _refreshServiceDetails,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (images.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        CarouselSlider(
                          options: CarouselOptions(
                            height: 210.0,
                            autoPlay: images.length > 1,
                            enlargeCenterPage: false,
                            aspectRatio: 16 / 9,
                            viewportFraction: 1,
                            onPageChanged: (index, _) =>
                                setState(() => _currentImage = index),
                          ),
                          items: images.map((url) {
                            return Container(
                              width: MediaQuery.of(context).size.width,
                              color: AppColors.surfaceVariant(context),
                              child: Image.network(
                                '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.productImageUrl}/${url}',
                                fit: BoxFit.cover,
                                errorBuilder: (c, o, s) => Image.asset(
                                  Images.placeholder_3x1,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        if (images.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(images.length, (i) {
                                final active = i == _currentImage;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: active ? 18 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? primary
                                        : Colors.white.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusPill),
                                  ),
                                );
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _service.name ?? '',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          Text(
                            finalPrice,
                            style: AppTextStyles.titleLarge.copyWith(
                              color: ColorResources.getPrimary(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (hasDiscount)
                            Text(
                              PriceConverter.convertPrice(
                                context,
                                double.parse(_service.unitPrice.toString()),
                              ),
                              style: titleRegular.copyWith(
                                color: AppColors.textMuted(context),
                                decoration: TextDecoration.lineThrough,
                                fontSize: Dimensions.fontSizeDefault,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      Divider(height: 1, color: AppColors.outline(context)),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _loadingLocation && (_locationText == null)
                                ? Text(
                                    getTranslated('loading', context) ??
                                        'Loading...',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                        color:
                                            AppColors.textSecondary(context)),
                                  )
                                : Text(
                                    locationLabel,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                        color:
                                            AppColors.textSecondary(context)),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                const SectionHeader(title: 'Details'),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeExtraSmall,
                    vertical: Dimensions.paddingSizeExtraSmall,
                  ),
                  child: Html(
                    data: _service.details ?? '',
                    style: {
                      "body": Style(
                        fontSize: FontSize(15),
                        color: AppColors.textSecondary(context),
                        lineHeight: const LineHeight(1.5),
                      ),
                    },
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                const SectionHeader(title: 'Seller Details'),
                Builder(
                  builder: (context) {
                    final seller = _sellerInfo ??
                        SellerDetailsHelper.fromServiceSeller(_service.seller);
                    final sellerImage = seller.image ?? _service.seller?.image;
                    return AppCard(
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
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  seller.display(seller.name,
                                      fallback: 'Seller'),
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: AppColors.textPrimary(context),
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
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          _sellerInfoRow(
                            context,
                            Icons.phone_outlined,
                            seller.display(
                              seller.phone.isNotEmpty
                                  ? seller.phone
                                  : _service.seller?.phone,
                            ),
                          ),
                          _sellerInfoRow(
                            context,
                            Icons.email_outlined,
                            seller.display(
                              seller.email.isNotEmpty
                                  ? seller.email
                                  : _service.seller?.email,
                            ),
                            maxLines: 2,
                          ),
                          _sellerInfoRow(
                            context,
                            Icons.location_on_outlined,
                            seller.display(
                              seller.address.isNotEmpty
                                  ? seller.address
                                  : ServiceLocationHelper.formatFromSeller(
                                      _service.seller),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                SectionHeader(
                    title: getTranslated('customer_reviews', context)!),
                AppCard(
                  child: Consumer<ServiceReviewProvider>(
                    builder: (context, reviewProvider, _) {
                      final fallbackAvg = (_service.rating?.isNotEmpty ?? false)
                          ? double.tryParse(widget
                                  .productModel.rating![0].average
                                  .toString()) ??
                              0.0
                          : 0.0;
                      final double avg = reviewProvider.averageRating > 0
                          ? reviewProvider.averageRating
                          : fallbackAvg;
                      final reviews =
                          reviewProvider.reviews ?? _service.reviews ?? [];
                      final total = reviewProvider.totalReviews > 0
                          ? reviewProvider.totalReviews
                          : reviews.length;

                      return Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                avg.toStringAsFixed(1),
                                style: AppTextStyles.headlineLarge.copyWith(
                                  color: AppColors.textPrimary(context),
                                ),
                              ),
                              const SizedBox(
                                  width: Dimensions.paddingSizeSmall),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RatingBar(rating: avg, size: 18),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${getTranslated('total', context)} $total ${getTranslated('reviews', context)}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft(context),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusPill),
                                ),
                                child: Text(
                                  '${avg.toStringAsFixed(1)} ${getTranslated('out_of_5', context)}',
                                  style: AppTextStyles.labelMedium
                                      .copyWith(color: primary),
                                ),
                              ),
                            ],
                          ),
                          if (reviewProvider.isLoading)
                            const ReviewShimmer()
                          else if (reviews.isNotEmpty)
                            ServiceReviewWidget(reviewModel: reviews.first)
                          else
                            const SizedBox(),
                          if (reviews.length > 1)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ServiceReviewScreen(
                                        reviewList: reviews,
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  getTranslated('view_more', context)!,
                                  style: AppTextStyles.labelMedium
                                      .copyWith(color: primary),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sellerInfoRow(BuildContext context, IconData icon, String text,
      {int? maxLines}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primarySoft(context),
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            ),
            child: Icon(icon, color: Theme.of(context).primaryColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                text,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textPrimary(context)),
                maxLines: maxLines,
                overflow: maxLines != null ? TextOverflow.ellipsis : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
