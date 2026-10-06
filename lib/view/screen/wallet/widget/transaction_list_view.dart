import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/transaction_model.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/wallet_transaction_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/product_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/wallet/widget/transaction_widget.dart';
import 'package:provider/provider.dart';

class TransactionListView extends StatefulWidget {
  final ScrollController? scrollController;
  const TransactionListView({Key? key, this.scrollController})
      : super(key: key);

  @override
  State<TransactionListView> createState() => _TransactionListViewState();
}

class _TransactionListViewState extends State<TransactionListView> {
  int _offset = 1;
  int _lastListGeneration = 0;

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return;

    final provider =
        Provider.of<WalletTransactionProvider>(context, listen: false);
    if (controller.position.maxScrollExtent != controller.position.pixels ||
        provider.transactionList.isEmpty ||
        provider.isLoading) {
      return;
    }

    final pageSize = provider.transactionPageSize;
    if (pageSize == null || _offset >= pageSize) return;

    _offset++;
    if (kDebugMode) {
      print('end of the page');
    }
    provider.showBottomLoader();
    provider.getTransactionList(context, _offset, reload: false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletTransactionProvider>(
      builder: (context, transactionProvider, child) {
        final transactionList = transactionProvider.transactionList;
        if (transactionProvider.transactionListGeneration != _lastListGeneration) {
          _lastListGeneration = transactionProvider.transactionListGeneration;
          _offset = 1;
        }

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(
            height: Dimensions.paddingSizeLarge,
          ),
          Padding(
            padding: const EdgeInsets.only(
                left: Dimensions.homePagePadding,
                right: Dimensions.homePagePadding,
                bottom: Dimensions.paddingSizeSmall),
            child: Text(
              '${getTranslated('transaction_history', context)}',
              style: AppTextStyles.titleMedium
                  .copyWith(color: AppColors.textPrimary(context)),
            ),
          ),
          !transactionProvider.firstLoading
              ? (transactionList.isNotEmpty)
                  ? ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      scrollDirection: Axis.vertical,
                      itemCount: transactionList.length,
                      itemBuilder: (ctx, index) {
                        return SizedBox(
                            width: (MediaQuery.of(context).size.width / 2) - 20,
                            child: TransactionWidget(
                                transactionModel: transactionList[index]));
                      })
                  : const AppEmptyView(
                      compact: true,
                      icon: Icons.receipt_long_outlined)
              : ProductShimmer(
                  isHomePage: true,
                  isEnabled: transactionProvider.firstLoading),
          transactionProvider.isLoading
              ? Center(
                  child: Padding(
                  padding: const EdgeInsets.all(Dimensions.iconSizeExtraSmall),
                  child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor)),
                ))
              : const SizedBox.shrink(),
        ]);
      },
    );
  }
}
