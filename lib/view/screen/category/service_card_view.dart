import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/provider/product_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/no_internet_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/product_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_widget.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';

class ServiceCardView extends StatefulWidget {
  final bool isBrand;
  final String id;
  final String? name;
  final String? image;

  const ServiceCardView({
    Key? key,
    required this.isBrand,
    required this.id,
    required this.name,
    this.image,
  }) : super(key: key);

  @override
  State<ServiceCardView> createState() => _ServiceCardViewState();
}

class _ServiceCardViewState extends State<ServiceCardView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<ProductProvider>(context, listen: false)
          .initServiceList(widget.isBrand, widget.id, context);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    Provider.of<ProductProvider>(context, listen: false)
        .filterServiceList(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getIconBg(context),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          final isLoading = productProvider.hasServiceData == true;
          final showEmptySearch = !isLoading &&
              productProvider.serviceList.isEmpty &&
              _searchController.text.trim().isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomAppBar(title: widget.name),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextFormField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10.0,
                      horizontal: 12.0,
                    ),
                  ),
                  style: const TextStyle(fontSize: 14.0),
                  onChanged: (value) {
                    _onSearchChanged(value);
                    setState(() {});
                  },
                ),
              ),
              if (widget.isBrand)
                Container(
                  height: 100,
                  padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                  margin:
                      const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                  color: Theme.of(context).highlightColor,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      FadeInImage.assetNetwork(
                        placeholder: Images.placeholder,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        image:
                            '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.brandImageUrl}/${widget.image}',
                        imageErrorBuilder: (c, o, s) => Image.asset(
                          Images.placeholder,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      Text(
                        widget.name ?? '',
                        style: titilliumSemiBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox.shrink(),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              if (productProvider.serviceList.isNotEmpty)
                Expanded(
                  child: StaggeredGridView.countBuilder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeSmall),
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2,
                    itemCount: productProvider.serviceList.length,
                    shrinkWrap: true,
                    staggeredTileBuilder: (int index) =>
                        const StaggeredTile.fit(1),
                    itemBuilder: (BuildContext context, int index) {
                      return ServiceWidget(
                        productModel: productProvider.serviceList[index],
                      );
                    },
                  ),
                )
              else
                Expanded(
                  child: Center(
                    child: isLoading
                        ? const ProductShimmer(
                            isHomePage: false, isEnabled: true)
                        : showEmptySearch
                            ? Text(
                                'No services found for "${_searchController.text.trim()}"',
                                textAlign: TextAlign.center,
                                style: titilliumRegular.copyWith(
                                  color: Theme.of(context).hintColor,
                                ),
                              )
                            : const NoInternetOrDataScreen(
                                isNoInternet: false),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
