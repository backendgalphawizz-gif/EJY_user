import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/top_seller_model.dart';
import 'package:flutter_sixvalley_ecommerce/provider/top_seller_provider.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/home_screens.dart';
import 'package:provider/provider.dart';

class ServiceLocationHelper {
  static String clean(String? value) {
    if (value == null) return '';
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return '';
    return trimmed;
  }

  static String formatFromSeller(Seller? seller) {
    if (seller == null) return '';
    final address = clean(seller.address);
    if (address.isNotEmpty) return address;
    return _joinParts([seller.city, seller.state, seller.zipcode]);
  }

  static String fromTopSeller(TopSellerModel shop) {
    final address = clean(shop.address);
    if (address.isNotEmpty) return address;
    return '';
  }

  static String resolveFromTopSellers(
    List<TopSellerModel> topSellers,
    int? sellerId,
  ) {
    if (sellerId == null) return '';
    for (final shop in topSellers) {
      if (shop.sellerId == sellerId) {
        final text = fromTopSeller(shop);
        if (text.isNotEmpty) return text;
        break;
      }
    }
    return '';
  }

  static int? sellerIdFor(ServiceData service) {
    return service.seller?.id ?? service.userId;
  }

  /// Same address text used on service detail.
  static String resolve(BuildContext context, ServiceData service) {
    final fromSeller = formatFromSeller(service.seller);
    if (fromSeller.isNotEmpty) return fromSeller;

    final sellerId = sellerIdFor(service);
    if (sellerId == null) return '';

    final topSellers =
        Provider.of<TopSellerProvider>(context, listen: false).topSellerList;
    return resolveFromTopSellers(topSellers, sellerId);
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
  }

  static double? vendorLat(ServiceData service) {
    return _toDouble(service.seller?.lat) ?? _toDouble(service.latitude);
  }

  static double? vendorLng(ServiceData service) {
    return _toDouble(service.seller?.long) ?? _toDouble(service.longitude);
  }

  /// Distance in km from selected home location to vendor lat/long.
  static double? distanceKm(ServiceData service) {
    if (service.distance != null && service.distance! >= 0) {
      return service.distance;
    }
    final userLat = _toDouble(lat);
    final userLng = _toDouble(long);
    final vLat = vendorLat(service);
    final vLng = vendorLng(service);
    if (userLat == null ||
        userLng == null ||
        vLat == null ||
        vLng == null) {
      return null;
    }
    return _haversineKm(userLat, userLng, vLat, vLng);
  }

  static String formatKm(double? km) {
    if (km == null) return '';
    if (km < 1) {
      final meters = (km * 1000).round();
      return '$meters m';
    }
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.round()} km';
  }

  /// List-card line: same detail address + nearby km when available.
  static String listLabel(BuildContext context, ServiceData service) {
    final address = resolve(context, service);
    final kmText = formatKm(distanceKm(service));
    if (kmText.isNotEmpty && address.isNotEmpty) {
      return '$kmText · $address';
    }
    if (kmText.isNotEmpty) return kmText;
    return address;
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRadians(double degree) => degree * math.pi / 180.0;

  static String _joinParts(List<Object?> parts) {
    final seen = <String>{};
    final out = <String>[];
    for (final part in parts) {
      final text = clean(part?.toString());
      if (text.isEmpty || seen.contains(text)) continue;
      seen.add(text);
      out.add(text);
    }
    return out.join(', ');
  }
}
