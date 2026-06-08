import 'dart:io';
import 'dart:developer';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_config.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  final String baseUrl;
  final LoggingInterceptor loggingInterceptor;
  final SharedPreferences sharedPreferences;

  Dio? dio;
  String? token;
  String? countryCode;

  DioClient(
    this.baseUrl,
    Dio? dioC, {
    required this.loggingInterceptor,
    required this.sharedPreferences,
  }) {
    token = ApiConfig.getAuthToken(sharedPreferences);
    countryCode = sharedPreferences.getString(AppConstants.countryCode) ??
        AppConstants.languages[0].countryCode;
    dio = dioC ?? Dio();
    dio
      ?..options.baseUrl = baseUrl
      ..options.connectTimeout = const Duration(milliseconds: 30000)
      ..options.receiveTimeout = const Duration(milliseconds: 30000)
      ..httpClientAdapter
      ..options.headers = _buildHeaders(token, countryCode!);
    dio!.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final isPublicAuthRequest = options.path.contains('/auth/forgot-password') ||
            options.path.contains('/auth/login') ||
            options.path.contains('/auth/register');
        if (isPublicAuthRequest) {
          options.headers.remove('Authorization');
        } else {
          final freshToken = ApiConfig.getAuthToken(sharedPreferences);
          if (freshToken.isNotEmpty) {
            token = freshToken;
            options.headers['Authorization'] = 'Bearer $freshToken';
          } else {
            options.headers.remove('Authorization');
          }
        }
        handler.next(options);
      },
    ));
    dio!.interceptors.add(loggingInterceptor);
  }

  Map<String, String> _buildHeaders(String? authToken, String country) {
    final lang =
        country == 'US' ? 'en' : country.toLowerCase();
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.langKey: lang,
    };
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    return headers;
  }

  void updateHeader(String? newToken, String? newCountryCode) {
    final resolvedToken = newToken ?? ApiConfig.getAuthToken(sharedPreferences);
    final resolvedCountry = newCountryCode ?? countryCode ?? 'US';
    token = resolvedToken.isNotEmpty ? resolvedToken : null;
    countryCode = resolvedCountry;
    dio!.options.headers =
        _buildHeaders(token, countryCode!);
    if (kDebugMode && token != null && token!.isNotEmpty) {
      debugPrint('Authorization Bearer (saved)');
    }
  }

  Future<Response> get(
    String uri, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var response = await dio!.get(
        uri,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      print("object options queryParameters ${uri}");
      print("object options queryParameters ${token}");

      print("object   $options");
      print("object   $cancelToken");
      print("object   $queryParameters");
      return response;
    } on SocketException catch (e) {
      throw SocketException(e.toString());
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      print("data $data");
      var response = await dio!.post(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      print("ResponseBidy ${response.data}");
      return response;
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var response = await dio!.put(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      var response = await dio!.delete(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }
}
