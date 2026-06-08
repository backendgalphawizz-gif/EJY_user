import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_review_body.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/response_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/repository/service_review_repo.dart';

class ServiceReviewProvider extends ChangeNotifier {
  final ServiceReviewRepo? serviceReviewRepo;
  ServiceReviewProvider({required this.serviceReviewRepo});

  List<Review>? _reviews;
  double _averageRating = 0;
  int _totalReviews = 0;
  bool _isLoading = false;
  bool _isSubmitting = false;
  int _rating = 0;
  String? _errorText;

  List<Review>? get reviews => _reviews;
  double get averageRating => _averageRating;
  int get totalReviews => _totalReviews;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  int get rating => _rating;
  String? get errorText => _errorText;

  void setRating(int rate) {
    _rating = rate;
    notifyListeners();
  }

  void setErrorText(String? error) {
    _errorText = error;
    notifyListeners();
  }

  void clearForm() {
    _rating = 0;
    _errorText = null;
    notifyListeners();
  }

  Future<void> loadServiceReviews(String serviceId) async {
    _isLoading = true;
    notifyListeners();

    final reviewResponse =
        await serviceReviewRepo!.getReviews(serviceId, limit: 10, offset: 1);
    if (reviewResponse.response != null &&
        reviewResponse.response!.statusCode == 200) {
      _reviews = _parseReviews(reviewResponse.response!.data);
      _totalReviews = _parseTotalCount(reviewResponse.response!.data);
    } else {
      _reviews = [];
    }

    final ratingResponse = await serviceReviewRepo!.getRating(serviceId);
    if (ratingResponse.response != null &&
        ratingResponse.response!.statusCode == 200) {
      _averageRating = _parseAverageRating(ratingResponse.response!.data);
      final ratingTotal = _parseTotalCount(ratingResponse.response!.data);
      if (ratingTotal > _totalReviews) _totalReviews = ratingTotal;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<ResponseModel> submitReview(
    ServiceReviewBody body,
    List<File> files,
  ) async {
    _isSubmitting = true;
    notifyListeners();

    ResponseModel responseModel;
    try {
      final response = await serviceReviewRepo!.submitReview(body, files);
      if (response.statusCode == 200 || response.statusCode == 201) {
      _rating = 0;
      _errorText = null;
        responseModel =
            ResponseModel('Review submitted successfully', true);
        await loadServiceReviews(body.serviceId);
      } else {
        if (kDebugMode) {
          print('${response.statusCode} ${response.reasonPhrase}');
        }
        responseModel = ResponseModel(
          '${response.statusCode} ${response.reasonPhrase}',
          false,
        );
      }
    } catch (e) {
      responseModel = ResponseModel(
        e.toString().contains('Login required')
            ? 'Please login to submit a review'
            : e.toString(),
        false,
      );
    }

    _isSubmitting = false;
    notifyListeners();
    return responseModel;
  }

  List<Review> _parseReviews(dynamic data) {
    final list = _extractList(data);
    return list
        .whereType<Map>()
        .map((e) => Review.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<dynamic> _extractList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data;
    if (data is Map) {
      for (final key in [
        'reviews',
        'review_list',
        'data',
        'items',
      ]) {
        final value = data[key];
        if (value is List) return value;
        if (value is Map) {
          final nested = _extractList(value);
          if (nested.isNotEmpty) return nested;
        }
      }
    }
    return [];
  }

  double _parseAverageRating(dynamic data) {
    if (data == null) return 0;
    if (data is Map) {
      for (final key in [
        'average_rating',
        'average',
        'rating_average',
      ]) {
        final value = data[key];
        if (value != null) {
          return double.tryParse(value.toString()) ?? 0;
        }
      }
      final rating = data['rating'];
      if (rating is List && rating.isNotEmpty) {
        final first = rating.first;
        if (first is Map && first['average'] != null) {
          return double.tryParse(first['average'].toString()) ?? 0;
        }
      }
      if (rating is Map && rating['average'] != null) {
        return double.tryParse(rating['average'].toString()) ?? 0;
      }
    }
    return 0;
  }

  int _parseTotalCount(dynamic data) {
    if (data == null) return 0;
    if (data is Map) {
      for (final key in [
        'total_review',
        'total_reviews',
        'reviews_count',
        'total',
        'count',
      ]) {
        final value = data[key];
        if (value != null) {
          return int.tryParse(value.toString()) ?? 0;
        }
      }
      final reviews = _extractList(data);
      if (reviews.isNotEmpty) return reviews.length;
    }
    if (data is List) return data.length;
    return 0;
  }
}
