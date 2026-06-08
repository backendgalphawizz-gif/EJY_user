import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/error_response.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';

class ApiErrorHandler {
  static String? _extractResponseMessage(dynamic data) {
    if (data == null) return null;
    if (data is String) {
      final text = data.trim();
      return text.isEmpty ? null : text;
    }
    if (data is Map) {
      final message = data['message']?.toString() ?? data['error']?.toString();
      if (message != null && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  static dynamic getMessage(error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        // if (error is DioError) {
        //   switch (error.type) {
        //     case DioErrorType.cancel:
        //       errorDescription = "Request to API server was cancelled";
        //       break;
        //     case DioErrorType.connectTimeout:
        //       errorDescription = "Connection timeout with API server";
        //       break;
        //     case DioErrorType.other:
        //       errorDescription =
        //       "Connection to API server failed due to internet connection";
        //       break;
        //     case DioErrorType.receiveTimeout:
        //       errorDescription =
        //       "Receive timeout in connection with API server";
        //       break;
        //     case DioErrorType.response:
        //       switch (error.response!.statusCode) {
        //         case 403:
        //           print('<==Here is error body==${error.response!.data.toString()}===>');
        //           errorDescription = error.response!.data['message'];
        //           errorDescription = error.response!.data['errors'][0]['message'];
        //           ErrorResponse errorResponse = ErrorResponse.fromJson(error.response!.data);
        //           errorDescription = errorResponse.errors![0].message;
        //           showCustomSnackBar(errorDescription, Get.context!);
        //           break;
        //         case 404:
        //         case 500:
        //         case 503:
        //           errorDescription = error.response!.statusMessage;
        //           break;
        //         default:
        //           ErrorResponse errorResponse =
        //           ErrorResponse.fromJson(error.response!.data);
        //           if (errorResponse.errors != null &&
        //               errorResponse.errors!.isNotEmpty) {
        //             errorDescription = errorResponse;
        //           } else {
        //             errorDescription =
        //             "Failed to load data - status code: ${error.response!.statusCode}";
        //           }
        //       }
        //       break;
        //     case DioErrorType.sendTimeout:
        //       errorDescription = "Send timeout with server";
        //       break;
        //   }
        // }
        if (error is DioException) {
          switch (error.type) {
            case DioExceptionType.cancel:
              errorDescription = "Request to API server was cancelled";
              break;
            case DioExceptionType.connectionTimeout:
              errorDescription = "Connection timeout with API server";
              break;
            case DioExceptionType.unknown:
              errorDescription =
              "Connection to API server failed due to internet connection";
              break;
            case DioExceptionType.receiveTimeout:
              errorDescription =
              "Receive timeout in connection with API server";
              break;
            case DioExceptionType.badResponse:
              final statusCode = error.response?.statusCode;
              final bodyMessage =
                  _extractResponseMessage(error.response?.data);
              if (bodyMessage != null && bodyMessage.isNotEmpty) {
                errorDescription = bodyMessage;
                break;
              }
              switch (statusCode) {
                case 404:
                case 500:
                case 503:
                  errorDescription = error.response?.statusMessage ?? 'Server error';
                  break;
                case 429:
                  errorDescription =
                      'Too many requests. Please wait and try again.';
                  break;
                default:
                  final data = error.response?.data;
                  if (data is Map) {
                    try {
                      final errorResponse = ErrorResponse.fromJson(
                        Map<String, dynamic>.from(data),
                      );
                      if (errorResponse.errors != null &&
                          errorResponse.errors!.isNotEmpty) {
                        errorDescription = errorResponse;
                      } else {
                        errorDescription =
                            'Failed to load data - status code: $statusCode';
                      }
                    } catch (_) {
                      errorDescription =
                          'Failed to load data - status code: $statusCode';
                    }
                  } else {
                    errorDescription =
                        'Failed to load data - status code: $statusCode';
                  }
              }
              break;
            case DioExceptionType.sendTimeout:
              errorDescription = "Send timeout with server";
              break;
            case DioExceptionType.badCertificate:
              errorDescription = "bad certificate";
              break;
            case DioExceptionType.connectionError:
              errorDescription = "connection error";
              break;
          }
        }


        else {
          errorDescription = "Unexpected error occured";
        }
      } on FormatException catch (e) {
        errorDescription = e.toString();
      }
    } else {
      errorDescription = "is not a subtype of exception";
    }
    return errorDescription;
  }
}
