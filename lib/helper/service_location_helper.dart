import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/top_seller_model.dart';
import 'package:flutter_sixvalley_ecommerce/provider/top_seller_provider.dart';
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

  static String resolve(BuildContext context, ServiceData service) {
    final fromSeller = formatFromSeller(service.seller);
    if (fromSeller.isNotEmpty) return fromSeller;

    final sellerId = sellerIdFor(service);
    if (sellerId == null) return '';

    final topSellers =
        Provider.of<TopSellerProvider>(context, listen: false).topSellerList;
    return resolveFromTopSellers(topSellers, sellerId);
  }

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
