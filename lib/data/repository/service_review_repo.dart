import 'dart:io';

import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_review_body.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_config.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ServiceReviewRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  ServiceReviewRepo({
    required this.dioClient,
    required this.sharedPreferences,
  });

  Future<ApiResponse> getReviews(
    String serviceId, {
    int limit = 10,
    int offset = 1,
  }) async {
    try {
      final response = await dioClient!.get(
        '${AppConstants.serviceReviewsUri}$serviceId',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> getRating(String serviceId) async {
    try {
      final response = await dioClient!
          .get('${AppConstants.serviceRatingUri}$serviceId');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<http.StreamedResponse> submitReview(
    ServiceReviewBody body,
    List<File> files,
  ) async {
    final token = ApiConfig.getAuthToken(sharedPreferences!);
    if (token.isEmpty) {
      throw Exception('Login required');
    }
    final baseUrl = ApiConfig.getBaseUrl(sharedPreferences!);
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl${AppConstants.submitServiceReviewUri}'),
    );
    request.headers.addAll(<String, String>{
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });
    for (final file in files) {
      if (file.path.isNotEmpty) {
        request.files.add(http.MultipartFile(
          'fileUpload[]',
          file.readAsBytes().asStream(),
          file.lengthSync(),
          filename: file.path.split(Platform.pathSeparator).last,
        ));
      }
    }
    final fields = <String, String>{
      'service_id': body.serviceId,
      'rating': body.rating,
      'comment': body.comment,
    };
    if (body.bookingId != null && body.bookingId!.trim().isNotEmpty) {
      fields['booking_id'] = body.bookingId!.trim();
    }
    request.fields.addAll(fields);
    return request.send();
  }
}
