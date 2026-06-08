import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/helper/config_api_log.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  SplashRepo({required this.dioClient, required this.sharedPreferences});

  Future<ApiResponse> getConfig() async {
    final url = '${AppConstants.baseUrl}${AppConstants.configUri}';
    ConfigApiLog.request(
      step: 'Privacy, Terms, About Us, FAQ, Policies',
      method: 'GET',
      url: url,
    );
    try {
      final response = await dioClient!.get(AppConstants.configUri);
      ConfigApiLog.logDynamicContentFields(response.data);
      ConfigApiLog.response(
        step: 'GET CONFIG',
        statusCode: response.statusCode ?? 0,
        bodyPreview: response.data?.toString(),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      ConfigApiLog.response(
        step: 'GET CONFIG — ERROR',
        statusCode: 0,
        bodyPreview: e.toString(),
      );
      dynamic message;
      try {
        message = ApiErrorHandler.getMessage(e);
      } catch (_) {
        message = e.toString();
      }
      return ApiResponse.withError(message);
    }
  }

  void initSharedData() async {
    if (!sharedPreferences!.containsKey(AppConstants.cartList)) {
      sharedPreferences!.setStringList(AppConstants.cartList, []);
    }
    if (!sharedPreferences!.containsKey(AppConstants.searchAddress)) {
      sharedPreferences!.setStringList(AppConstants.searchAddress, []);
    }
    if (!sharedPreferences!.containsKey(AppConstants.intro)) {
      sharedPreferences!.setBool(AppConstants.intro, true);
    }
    if(!sharedPreferences!.containsKey(AppConstants.currency)) {
      sharedPreferences!.setString(AppConstants.currency, '');
    }
  }

  String getCurrency() {
    return sharedPreferences!.getString(AppConstants.currency) ?? '';
  }

  void setCurrency(String currencyCode) {
    sharedPreferences!.setString(AppConstants.currency, currencyCode);
  }

  void disableIntro() {
    sharedPreferences!.setBool(AppConstants.intro, false);
  }

  bool? showIntro() {
    return sharedPreferences!.getBool(AppConstants.intro);
  }


}
