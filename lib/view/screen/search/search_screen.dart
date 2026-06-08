
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/search_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/search_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/search/widget/search_results_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/search/widget/search_service_empty_widget.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<SearchProvider>(context, listen: false).prepareSearchScreen();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _goBack() {
    Provider.of<SearchProvider>(context, listen: false).cleanSearchProduct();
    Navigator.pop(context);
  }

  void _runSearch(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      Fluttertoast.showToast(
        msg: getTranslated('enter_somethings', context)!,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }
    Provider.of<SearchProvider>(context, listen: false).searchServices(trimmed);
    Provider.of<SearchProvider>(context, listen: false)
        .saveSearchAddress(trimmed);
  }

  void _clearSearchField() {
    searchController.clear();
    Provider.of<SearchProvider>(context, listen: false).cleanSearchProduct();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          Provider.of<SearchProvider>(context, listen: false)
              .cleanSearchProduct();
        }
      },
      child: SafeArea(
        child: Scaffold(
          backgroundColor: ColorResources.getIconBg(context),
          resizeToAvoidBottomInset: true,
          body: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).canvasColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          left: Dimensions.paddingSizeDefault),
                      child: InkWell(
                        onTap: _goBack,
                        child: const Icon(Icons.arrow_back_ios),
                      ),
                    ),
                    Expanded(
                      child: SearchWidget(
                        hintText: getTranslated('SEARCH_HINT', context),
                        searchController: searchController,
                        onSubmit: _runSearch,
                        onClearPressed: _clearSearchField,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  if (searchProvider.isClear) {
                    return _buildHistory(context, searchProvider);
                  }
                  if (searchProvider.isSearching) {
                    return const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xffFF3030),
                        ),
                      ),
                    );
                  }
                  if (searchProvider.hasSearchResults) {
                    return Expanded(
                      child: SearchResultsWidget(
                        services: searchProvider.searchServiceList,
                      ),
                    );
                  }
                  return const Expanded(
                    child: SearchServiceEmptyWidget(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistory(BuildContext context, SearchProvider searchProvider) {
    if (searchProvider.historyList.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            getTranslated('SEARCH_HINT', context) ?? 'Search Service...',
            style: titilliumRegular.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeLarge),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(getTranslated('SEARCH_HISTORY', context)!,
                    style: robotoBold),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Provider.of<SearchProvider>(context,
                          listen: false)
                      .clearSearchAddress(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeDefault,
                      vertical: Dimensions.paddingSizeLarge,
                    ),
                    child: Text(
                      getTranslated('REMOVE', context)!,
                      style: titilliumRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: StaggeredGridView.countBuilder(
                crossAxisCount: 2,
                physics: const BouncingScrollPhysics(),
                itemCount: searchProvider.historyList.length,
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    final term = searchProvider.historyList[index];
                    searchController.text = term;
                    _runSearch(term);
                  },
                  borderRadius: BorderRadius.circular(5),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: ColorResources.getGrey(context),
                    ),
                    width: double.infinity,
                    child: Center(
                      child: Text(
                        searchProvider.historyList[index],
                        style: titilliumItalic.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      ),
                    ),
                  ),
                ),
                staggeredTileBuilder: (int index) =>
                    const StaggeredTile.fit(1),
                mainAxisSpacing: 4.0,
                crossAxisSpacing: 4.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
