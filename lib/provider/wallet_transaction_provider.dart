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

  /// Spendable balance exactly as the server has it (0 is a real balance, not "missing").
  double get displayWalletBalance => _walletBalance?.totalWalletBalance ?? 0;

  /// Message of the last failed add-money call.
  String? _addWalletError;
  String? get addWalletError => _addWalletError;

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

  /// False only when this page could not be loaded, so the caller can ask for it again.
  Future<bool> getTransactionList(BuildContext context, int offset,
      {bool reload = true}) async {
    final requestId = ++_listRequestId;
    bool loaded = false;
    // The old balance and rows stay on screen until the new ones arrive.
    _firstLoading = _walletBalance == null;
    _isLoading = true;
    notifyListeners();
    ApiResponse apiResponse =
        await transactionRepo!.getWalletTransactionList(offset);
    if (requestId != _listRequestId) return true;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final model = TransactionModel.fromJson(apiResponse.response!.data);
      _walletBalance = model;
      if (reload) {
        _transactionList = [];
        _transactionListGeneration++;
      }
      if (model.walletTransactioList != null) {
        _mergeTransactions(model.walletTransactioList!);
      }
      _transactionPageSize = model.totalWalletTransactio;
      loaded = true;
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    _isLoading = false;
    _firstLoading = false;
    notifyListeners();
    return loaded;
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
        backgroundColor: Colors.red,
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
    _addWalletError = null;
    if (!ok) {
      final error = apiResponse.error;
      if (error is String && error.trim().isNotEmpty) {
        _addWalletError = error.trim();
      }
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
