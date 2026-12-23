import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/loyalty_point_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/transaction_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/repository/wallet_transaction_repo.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_checker.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';

class WalletTransactionProvider extends ChangeNotifier {
  final WalletTransactionRepo? transactionRepo;
  bool _isLoading = false;
  bool _firstLoading = false;
  bool _isConvert = false;
  bool get isConvert => _isConvert;
  bool get isLoading => _isLoading;
  bool get firstLoading => _firstLoading;
  int? _transactionPageSize;
  int? get transactionPageSize => _transactionPageSize;
  TransactionModel? _walletBalance;
  TransactionModel? get walletBalance => _walletBalance;

  /// Primary API balance, with fallbacks when admin adds fund (fund wallet / tx balance).
  double get displayWalletBalance {
    if (_walletBalance == null) return 0;

    final primary = _walletBalance!.totalWalletBalance ?? 0;
    if (primary > 0) return primary;

    final fundWallet = _walletBalance!.total_fund_wallet ?? 0;
    if (fundWallet > 0) return fundWallet;

    if (_transactionList.isNotEmpty) {
      final latestBalance = _transactionList.first.balance ?? 0;
      if (latestBalance > 0) return latestBalance;
    }
    return 0;
  }

  int? _loyaltyPointPageSize;
  int? get loyaltyPointPageSize => _loyaltyPointPageSize;

  WalletTransactionProvider({required this.transactionRepo});

  List<WalletTransactioList> _transactionList = [];
  List<WalletTransactioList> get transactionList => _transactionList;

  List<LoyaltyPointList> _loyaltyPointList = [];
  List<LoyaltyPointList> get loyaltyPointList => _loyaltyPointList;

  int _listRequestId = 0;
  int _transactionListGeneration = 0;
  int get transactionListGeneration => _transactionListGeneration;

  void _mergeTransactions(List<WalletTransactioList> incoming) {
    final existingIds =
        _transactionList.map((e) => e.id).whereType<int>().toSet();
    for (final tx in incoming) {
      final id = tx.id;
      if (id != null && existingIds.contains(id)) continue;
      _transactionList.add(tx);
      if (id != null) existingIds.add(id);
    }
  }

  Future<void> getTransactionList(BuildContext context, int offset,
      {bool reload = true}) async {
    final requestId = ++_listRequestId;
    if (reload) {
      _transactionList = [];
      _walletBalance = null;
      _transactionListGeneration++;
    }
    _isLoading = true;
    notifyListeners();
    ApiResponse apiResponse =
        await transactionRepo!.getWalletTransactionList(offset);
    if (requestId != _listRequestId) return;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final model = TransactionModel.fromJson(apiResponse.response!.data);
      _walletBalance = model;
      if (model.walletTransactioList != null) {
        _mergeTransactions(model.walletTransactioList!);
      }
      _transactionPageSize = model.totalWalletTransactio;
      _isLoading = false;
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<void> getLoyaltyPointList(BuildContext context, int offset,
      {bool reload = false}) async {
    if (reload) {
      _loyaltyPointList = [];
    }
    _isLoading = true;
    ApiResponse apiResponse =
    await transactionRepo!.getLoyaltyPointList(offset);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _loyaltyPointList.addAll(
          LoyaltyPointModel.fromJson(apiResponse.response!.data)
              .loyaltyPointList!);
      _loyaltyPointPageSize =
          LoyaltyPointModel.fromJson(apiResponse.response!.data)
              .totalLoyaltyPoint;
      _isLoading = false;
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future convertPointToCurrency(BuildContext context, int point) async {
    _isConvert = true;
    notifyListeners();
    ApiResponse apiResponse =
    await transactionRepo!.convertPointToCurrency(point);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _isConvert = false;
      ScaffoldMessenger.of(Get.context!).showSnackBar(SnackBar(
        backgroundColor: Colors.green,
        content: Text(
            '${getTranslated('point_converted_successfully', Get.context!)}'),
      ));
    } else {
      _isConvert = false;
      ScaffoldMessenger.of(Get.context!).showSnackBar(SnackBar(
        backgroundColor: Colors.green,
        content:
        Text('${getTranslated('point_converted_failed', Get.context!)}'),
      ));
    }
    notifyListeners();
  }

  /// Returns true when wallet credit API succeeds.
  Future<bool> addWalletBalance(
      String amount, String transactionId, String token) async {
    ApiResponse apiResponse =
        await transactionRepo!.addWalletBalance(amount, transactionId, token);
    final ok = apiResponse.response != null &&
        apiResponse.response!.statusCode == 200;
    if (!ok) {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
    return ok;
  }

  void showBottomLoader() {
    _isLoading = true;
    notifyListeners();
  }

  void removeFirstLoading() {
    _firstLoading = true;
    notifyListeners();
  }
}
