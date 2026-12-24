import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart'
    as history;
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart'
    as service;
import 'package:flutter_sixvalley_ecommerce/data/model/response/top_seller_model.dart';
import 'package:flutter_sixvalley_ecommerce/provider/seller_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/top_seller_provider.dart';
import 'package:provider/provider.dart';

class ResolvedSellerInfo {
  final String name;
  final String phone;
  final String email;
  final String address;
  final String? image;

  const ResolvedSellerInfo({
    this.name = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.image,
  });

  ResolvedSellerInfo merge(ResolvedSellerInfo other) {
    return ResolvedSellerInfo(
      name: _pick(name, other.name),
      phone: _pick(phone, other.phone),
      email: _pick(email, other.email),
      address: _pick(address, other.address),
      image: image?.isNotEmpty == true ? image : other.image,
    );
  }

  String display(String? value, {String fallback = '—'}) {
    final text = SellerDetailsHelper.clean(value);
    return text ?? fallback;
  }

  static String _pick(String current, String incoming) {
    if (SellerDetailsHelper.clean(current) != null) return current;
    return incoming;
  }
}

class SellerDetailsHelper {
  static String? clean(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }

  static String formatName({
    String? fName,
    String? lName,
    String? holderName,
    String? shopName,
  }) {
    final first = clean(fName);
    final last = clean(lName);
    final full = [first, last].whereType<String>().join(' ').trim();
    if (full.isNotEmpty) return full;
    final holder = clean(holderName);
    if (holder != null) return holder;
    final shop = clean(shopName);
    if (shop != null) return shop;
    return 'Seller';
  }

  static String formatAddress({
    String? address,
    String? city,
    String? state,
    String? zipcode,
  }) {
    final addr = clean(address);
    if (addr != null) return addr;
    final parts = <String>[];
    for (final part in [city, state, zipcode]) {
      final text = clean(part);
      if (text != null && !parts.contains(text)) parts.add(text);
    }
    return parts.join(', ');
  }

  static ResolvedSellerInfo fromHistorySeller(history.Seller? seller) {
    if (seller == null) return const ResolvedSellerInfo();
    return ResolvedSellerInfo(
      name: formatName(
        fName: seller.fName,
        lName: seller.lName,
        holderName: seller.holderName?.toString(),
      ),
      phone: clean(seller.phone) ?? '',
      email: clean(seller.email) ?? '',
      address: formatAddress(
        address: seller.address?.toString(),
        city: seller.city,
        state: seller.state,
        zipcode: seller.zipcode,
      ),
      image: clean(seller.image),
    );
  }

  static ResolvedSellerInfo fromServiceSeller(service.Seller? seller) {
    if (seller == null) return const ResolvedSellerInfo();
    return ResolvedSellerInfo(
      name: formatName(fName: seller.fName, lName: seller.lName),
      phone: clean(seller.phone) ?? '',
      email: clean(seller.email) ?? '',
      address: formatAddress(
        address: seller.address,
        city: seller.city,
        state: seller.state,
        zipcode: seller.zipcode,
      ),
      image: clean(seller.image),
    );
  }

  static ResolvedSellerInfo fromTopSeller(TopSellerModel shop) {
    return ResolvedSellerInfo(
      name: formatName(shopName: shop.name),
      phone: clean(shop.contact) ?? '',
      email: '',
      address: clean(shop.address) ?? '',
      image: clean(shop.image),
    );
  }

  static ResolvedSellerInfo fromSellerApi(dynamic sellerModel) {
    final seller = sellerModel?.seller;
    final shop = seller?.shop;
    return ResolvedSellerInfo(
      name: formatName(
        fName: seller?.fName,
        lName: seller?.lName,
        shopName: shop?.name,
      ),
      phone: clean(seller?.phone) ?? clean(shop?.contact) ?? '',
      email: '',
      address: clean(shop?.address) ?? '',
      image: clean(seller?.image) ?? clean(shop?.image),
    );
  }

  static ResolvedSellerInfo resolveFromTopSellers(
    List<TopSellerModel> topSellers,
    int? sellerId,
    ResolvedSellerInfo seed,
  ) {
    if (sellerId == null) return seed;
    for (final shop in topSellers) {
      if (shop.sellerId == sellerId) {
        return seed.merge(fromTopSeller(shop));
      }
    }
    return seed;
  }

  static Future<ResolvedSellerInfo> resolve(
    BuildContext context, {
    int? sellerId,
    ResolvedSellerInfo? seed,
    bool force = false,
  }) async {
    var info = seed ?? const ResolvedSellerInfo();
    if (sellerId == null) return info;

    info = resolveFromTopSellers(
      Provider.of<TopSellerProvider>(context, listen: false).topSellerList,
      sellerId,
      info,
    );

    final needsApi = clean(info.phone) == null ||
        clean(info.address) == null ||
        info.name == 'Seller';
    if (!needsApi && !force) return info;

    await Provider.of<SellerProvider>(context, listen: false)
        .initSeller(sellerId.toString(), context);
    if (!context.mounted) return info;

    final sellerModel =
        Provider.of<SellerProvider>(context, listen: false).sellerModel;
    return info.merge(fromSellerApi(sellerModel));
  }
}
