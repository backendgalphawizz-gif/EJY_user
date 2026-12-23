import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/login_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/register_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/social_login_model.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_api_log.dart';
import 'package:flutter_sixvalley_ecommerce/helper/auth_api_message.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  AuthRepo({required this.dioClient, required this.sharedPreferences});

  Future<ApiResponse> socialLogin(SocialLoginModel socialLogin) async {
    try {
      Response response = await dioClient!.post(
        AppConstants.socialLoginUri,
        data: socialLogin.toJson(),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> registration(RegisterModel register) async {
    try {
      Response response = await dioClient!.post(
        AppConstants.registrationUri,
        data: register.toJson(),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> login(LoginModel loginBody) async {
    try {
      Response response = await dioClient!.post(
        AppConstants.loginUri,
        data: loginBody.toJson(),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> loginWithOtp(LoginWithOtpModel loginBody) async {
    const verifyPath = '/api/v1/auth/verify-phone';
    final url = '${AppConstants.baseUrl}$verifyPath';
    final params = loginBody.toJson();
    params['purpose'] = 'login';
    params['otp'] = loginBody.otp?.trim();

    AuthApiLog.request(
      step: '2-VERIFY OTP & SIGN IN (verify-phone)',
      method: 'POST',
      url: url,
      params: params,
      bodyType: 'JSON',
    );

    try {
      Response response = await dioClient!.post(
        verifyPath,
        data: params,
      );

      AuthApiLog.response(
        step: '2-VERIFY OTP & SIGN IN',
        statusCode: response.statusCode ?? 0,
        body: response.data?.toString() ?? '',
      );

      return ApiResponse.withSuccess(response);
    } catch (e) {
      AuthApiLog.error(step: '2-VERIFY OTP & SIGN IN', error: e);
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> updateToken() async {
    try {
      String? deviceToken = await _getDeviceToken();
      FirebaseMessaging.instance.subscribeToTopic(AppConstants.topic);
      Response response = await dioClient!.post(
        AppConstants.tokenUri,
        data: {"_method": "put", "cm_firebase_token": deviceToken},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<String?> _getDeviceToken() async {
    String? deviceToken;
    if (Platform.isIOS) {
      deviceToken = await FirebaseMessaging.instance.getAPNSToken();
    } else {
      deviceToken = await FirebaseMessaging.instance.getToken();
    }

    if (deviceToken != null) {
      if (kDebugMode) {
        print('--------Device Token---------- $deviceToken');
      }
    }
    return deviceToken;
  }

  // for  user token
  Future<void> saveUserToken(String token) async {
    dioClient!.updateHeader(token, null);

    try {
      await sharedPreferences!.setString(AppConstants.token, token);
    } catch (e) {
      rethrow;
    }
  }

  // for  user token
  Future<void> saveIndex(String token) async {
    try {
      await sharedPreferences!.setString(AppConstants.AddessIndex, token);
    } catch (e) {
      rethrow;
    }
  }

  // for  user Id
  Future<void> saveUserId(String id) async {
    try {
      await sharedPreferences!.setString(AppConstants.userId, id);
    } catch (e) {
      rethrow;
    }
  }

  String getUserToken() {
    return sharedPreferences!.getString(AppConstants.token) ?? "";
  }

  //auth token
  // for  user token
  Future<void> saveAuthToken(String token) async {
    await saveUserToken(token);
  }

  String getAuthToken() {
    return sharedPreferences!.getString(AppConstants.token) ?? "";
  }

  String getUserId() {
    return sharedPreferences!.getString(AppConstants.userId) ?? "";
  }

  String getSaveIndex() {
    return sharedPreferences!.getString(AppConstants.AddessIndex) ?? "";
  }

  bool isLoggedIn() {
    return sharedPreferences!.containsKey(AppConstants.token);
  }

  Future<bool> clearSharedData() async {
    //sharedPreferences.remove(AppConstants.CART_LIST);
    await sharedPreferences!.remove(AppConstants.currency);
    await sharedPreferences!.remove(AppConstants.token);
    await sharedPreferences!.remove(AppConstants.user);
    await sharedPreferences!.remove(AppConstants.userId);
    await sharedPreferences!.remove(AppConstants.userPassword);
    await sharedPreferences!.remove(AppConstants.AddessIndex);
    FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.topic);
    return true;
  }

  // for verify Email
  Future<ApiResponse> checkEmail(String email, String temporaryToken) async {
    try {
      Response response = await dioClient!.post(AppConstants.checkEmailUri,
          data: {"email": email, "temporary_token": temporaryToken});
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> resendEmailOtp(
      String email, String temporaryToken) async {
    try {
      Response response = await dioClient!.post(AppConstants.resendEmailOtpUri,
          data: {"email": email, "temporary_token": temporaryToken});
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> verifyEmail(
      String email, String token, String tempToken) async {
    try {
      Response response = await dioClient!.post(AppConstants.verifyEmailUri,
          data: {"email": email, "token": token, 'temporary_token': tempToken});
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  /// POST check-phone — JSON { phone, purpose: login|register }
  Future<ApiResponse> sendPhoneOtp(String phone, String purpose) async {
    final params = {
      'phone': phone.trim(),
      'purpose': purpose,
    };
    final url = '${AppConstants.baseUrl}${AppConstants.checkPhoneUri}';
    AuthApiLog.request(
      step: '1-SEND OTP (check-phone)',
      method: 'POST',
      url: url,
      params: params,
    );
    try {
      final response = await dioClient!.post(
        AppConstants.checkPhoneUri,
        data: params,
      );
      AuthApiLog.response(
        step: '1-SEND OTP',
        statusCode: response.statusCode ?? 0,
        body: response.data?.toString() ?? '',
        extractedOtp: response.data is Map
            ? '${(response.data as Map)['otp'] ?? ''}'
            : null,
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      AuthApiLog.error(step: '1-SEND OTP', error: e);
      final msg = AuthApiMessage.fromError(e);
      return ApiResponse.withError(
        msg != 'Something went wrong' ? msg : ApiErrorHandler.getMessage(e),
      );
    }
  }

  Future<ApiResponse> checkPhone(String phone, String temporaryToken) async {
    return sendPhoneOtp(phone, 'register');
  }

  /// Resend OTP — same check-phone API as initial send.
  Future<ApiResponse> resendPhoneOtp(String phone, String purpose) async {
    return sendPhoneOtp(phone, purpose);
  }

  /// POST verify-phone — JSON { phone, otp, device_token }
  Future<ApiResponse> verifyPhoneOtp(
    String phone,
    String otp, {
    String? deviceToken,
    String? purpose,
  }) async {
    final params = <String, dynamic>{
      'phone': phone.trim(),
      'otp': otp.trim(),
      'device_token': deviceToken ?? '',
    };
    if (purpose != null && purpose.trim().isNotEmpty) {
      params['purpose'] = purpose.trim();
    }
    final url = '${AppConstants.baseUrl}${AppConstants.verifyPhoneUri}';
    AuthApiLog.request(
      step: '2-VERIFY OTP (verify-phone)',
      method: 'POST',
      url: url,
      params: params,
    );
    try {
      final response = await dioClient!.post(
        AppConstants.verifyPhoneUri,
        data: params,
      );
      AuthApiLog.response(
        step: '2-VERIFY OTP',
        statusCode: response.statusCode ?? 0,
        body: response.data?.toString() ?? '',
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      AuthApiLog.error(step: '2-VERIFY OTP', error: e);
      final msg = AuthApiMessage.fromError(e);
      return ApiResponse.withError(
        msg != 'Something went wrong' ? msg : ApiErrorHandler.getMessage(e),
      );
    }
  }

  Future<ApiResponse> verifyPhone(
      String phone, String token, String otp) async {
    return verifyPhoneOtp(phone, otp);
  }

  Future<ApiResponse> verifyOtp(String identity, String otp) async {
    try {
      Response response = await dioClient!.post(AppConstants.verifyOtpUri,
          data: {"identity": identity.trim(), "otp": otp});
      return ApiResponse.withSuccess(response);
    } catch (e) {
      final msg = AuthApiMessage.fromError(e);
      return ApiResponse.withError(
        msg != 'Something went wrong' ? msg : ApiErrorHandler.getMessage(e),
      );
    }
  }

  Future<ApiResponse> resetPassword(String identity, String otp,
      String password, String confirmPassword) async {
    try {
      Response response =
          await dioClient!.post(AppConstants.resetPasswordUri, data: {
        "_method": "put",
        "identity": identity.trim(),
        "otp": otp,
        "password": password,
        "confirm_password": confirmPassword
      });
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  // Remember email/phone only — never persist passwords in SharedPreferences.
  Future<void> saveUserEmailAndPassword(String email, String password) async {
    try {
      await sharedPreferences!.remove(AppConstants.userPassword);
      await sharedPreferences!.setString(AppConstants.userEmail, email);
    } catch (e) {
      rethrow;
    }
  }

  String getUserEmail() {
    return sharedPreferences!.getString(AppConstants.userEmail) ?? "";
  }

  String getUserPassword() {
    // Legacy plaintext passwords are cleared and never returned.
    sharedPreferences!.remove(AppConstants.userPassword);
    return "";
  }

  Future<bool> clearUserEmailAndPassword() async {
    await sharedPreferences!.remove(AppConstants.userPassword);
    return await sharedPreferences!.remove(AppConstants.userEmail);
  }

  Future<ApiResponse> forgetPassword(String identity) async {
    final trimmedIdentity = identity.trim();
    final params = <String, dynamic>{'identity': trimmedIdentity};
    final url = '${AppConstants.baseUrl}${AppConstants.forgetPasswordUri}';

    AuthApiLog.request(
      step: 'FORGOT PASSWORD',
      method: 'POST',
      url: url,
      params: params,
    );

    try {
      final response = await dioClient!.post(
        AppConstants.forgetPasswordUri,
        data: params,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      AuthApiLog.response(
        step: 'FORGOT PASSWORD',
        statusCode: response.statusCode ?? 0,
        body: response.data?.toString() ?? '',
      );

      return ApiResponse.withSuccess(response);
    } catch (e) {
      AuthApiLog.error(step: 'FORGOT PASSWORD', error: e);
      final msg = AuthApiMessage.fromError(e);
      return ApiResponse.withError(
        msg != 'Something went wrong' ? msg : ApiErrorHandler.getMessage(e),
      );
    }
  }
}
