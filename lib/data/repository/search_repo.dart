
import 'dart:convert';

import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  SearchRepo({required this.dioClient, required this.sharedPreferences});

  Future<ApiResponse> getSearchProductList(String query) async {
    try {
      final encoded = base64.encode(utf8.encode(query.trim()));
      final response = await dioClient!.get('${AppConstants.searchUri}$encoded');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  /// Search services across all service categories (EJY is service-first).
  Future<List<ServiceData>> searchServices(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    try {
      final catResponse =
          await dioClient!.get(AppConstants.serviceCategoriesUri);
      if (catResponse.statusCode != 200 || catResponse.data is! List) {
        return [];
      }

      final categories = catResponse.data as List;
      final results = <ServiceData>[];
      final seenIds = <int>{};

      for (final raw in categories) {
        if (raw is! Map) continue;
        final categoryId = raw['id'];
        final categoryName = (raw['name'] ?? '').toString().toLowerCase();
        if (categoryId == null) continue;

        final serviceResponse = await dioClient!.get(
          '${AppConstants.serviceUri}$categoryId?latitude=&longitude=&vendor_id=',
        );
        if (serviceResponse.statusCode != 200) continue;

        final body = serviceResponse.data;
        if (body is! Map || body['data'] is! List) continue;

        for (final item in body['data']) {
          if (item is! Map) continue;
          final service = ServiceData.fromJson(
            Map<String, dynamic>.from(item),
          );
          final name = (service.name ?? '').toLowerCase();
          final details = (service.details ?? '').toLowerCase();
          final matchesQuery = name.contains(q) ||
              details.contains(q) ||
              categoryName.contains(q);
          if (!matchesQuery) continue;

          final id = service.id;
          if (id != null && seenIds.add(id)) {
            results.add(service);
          }
        }
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  // for save home address
  Future<void> saveSearchAddress(String searchAddress) async {
    try {
      List<String> searchKeywordList = sharedPreferences!.getStringList(AppConstants.searchAddress)!;
      if (!searchKeywordList.contains(searchAddress)) {
        searchKeywordList.add(searchAddress);
      }
      await sharedPreferences!.setStringList(AppConstants.searchAddress, searchKeywordList);
    } catch (e) {
      rethrow;
    }
  }

  List<String> getSearchAddress() {
    return sharedPreferences!.getStringList(AppConstants.searchAddress) ?? [];
  }

  Future<bool> clearSearchAddress() async {
    return sharedPreferences!.setStringList(AppConstants.searchAddress, []);
  }
}
