import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';

class ServiceBookingPriceSummary {
  final double subTotal;
  final double discount;
  final double tax;
  final double coupon;
  final double totalPayable;
  final String taxModelLabel;

  const ServiceBookingPriceSummary({
    required this.subTotal,
    required this.discount,
    required this.tax,
    required this.coupon,
    required this.totalPayable,
    required this.taxModelLabel,
  });

  double get priceAfterDiscount => (subTotal - discount).clamp(0.0, double.infinity);

  static double _parseNum(dynamic value) =>
      double.tryParse(value?.toString() ?? '0') ?? 0;

  /// API may send 0/1 or exclude/include.
  static bool isTaxExcluded(dynamic taxModel) {
    final raw = (taxModel ?? 'exclude').toString().trim().toLowerCase();
    return raw != 'include' && raw != '1';
  }

  static String resolveTaxModelLabel(dynamic taxModel) {
    return isTaxExcluded(taxModel) ? 'exclude' : 'include';
  }

  /// e.g. "Tax (include):" or "Tax (exclude):"
  String taxLineTitle(BuildContext context) {
    final raw = (getTranslated('tax', context) ?? 'Tax').trim();
    final label = raw.replaceAll(RegExp(r'\s*:\s*$'), '');
    return '$label ($taxModelLabel):';
  }

  static bool isPercentTax(dynamic taxType) {
    final raw = (taxType ?? '').toString().trim().toLowerCase();
    return raw == 'percent' || raw == 'percentage';
  }

  /// Tax line amount shown in order summary.
  static double computeTaxAmount({
    required double basePrice,
    required dynamic tax,
    dynamic taxType,
    dynamic taxModel,
  }) {
    final taxValue = _parseNum(tax);
    if (taxValue <= 0) return 0;

    final excluded = isTaxExcluded(taxModel);
    final percent = isPercentTax(taxType);

    if (excluded) {
      if (percent) {
        return PriceConverter.calculation(
          basePrice,
          taxValue,
          'percent',
          1,
        );
      }
      return taxValue;
    }

    // Tax included in price — show extracted/flat tax for summary line.
    if (percent) {
      return basePrice * taxValue / (100 + taxValue);
    }
    return taxValue;
  }

  static ServiceBookingPriceSummary fromServiceData(
    BuildContext context,
    ServiceData? service, {
    double couponDiscount = 0,
  }) {
    return compute(
      context: context,
      unitPrice: service?.unitPrice,
      discount: service?.discount,
      discountType: service?.discountType,
      tax: service?.tax,
      taxType: service?.taxType,
      taxModel: service?.taxModel,
      couponAmount: couponDiscount.toString(),
    );
  }

  static ServiceBookingPriceSummary fromServiceHistory(
    BuildContext context,
    ServiceHistoryData data,
  ) {
    final service = data.service;
    return compute(
      context: context,
      unitPrice: service?.unitPrice,
      discount: service?.discount,
      discountType: service?.discountType,
      tax: service?.tax,
      taxType: service?.taxType,
      taxModel: service?.taxModel,
      couponAmount: data.couponAmount,
      paidAmount: data.paidAmount,
    );
  }

  static ServiceBookingPriceSummary compute({
    required BuildContext context,
    dynamic unitPrice,
    dynamic discount,
    dynamic discountType,
    dynamic tax,
    dynamic taxType,
    dynamic taxModel,
    String? couponAmount,
    dynamic paidAmount,
  }) {
    final subTotal = _parseNum(unitPrice);
    final productDiscountValue = _parseNum(discount);
    final discountTypeStr = discountType?.toString();

    double productDiscountAmount = 0;
    if (productDiscountValue > 0 && discountTypeStr != null) {
      final dType = discountTypeStr.trim().toLowerCase();
      if (dType == 'percent' || dType == 'percentage') {
        productDiscountAmount = PriceConverter.calculation(
          subTotal,
          productDiscountValue,
          discountTypeStr,
          1,
        );
      } else {
        productDiscountAmount = productDiscountValue;
      }
    }

    final servicePrice = PriceConverter.convertWithDiscount(
          context,
          subTotal,
          productDiscountValue,
          discountTypeStr,
        ) ??
        subTotal;

    final taxAmount = computeTaxAmount(
      basePrice: servicePrice,
      tax: tax,
      taxType: taxType,
      taxModel: taxModel,
    );

    final coupon = _parseNum(couponAmount);
    var displayTax = taxAmount;
    final taxToAdd = isTaxExcluded(taxModel) ? displayTax : 0;
    final calculatedTotal = (subTotal -
            productDiscountAmount +
            taxToAdd -
            coupon)
        .clamp(0.0, double.infinity)
        .toDouble();

    final paid = _parseNum(paidAmount);
    var totalPayable = paid > 0 ? paid : calculatedTotal;

    // Booking history may omit service tax fields — derive from paid amount.
    if (displayTax <= 0 && paid > 0) {
      final baseDue = subTotal - productDiscountAmount - coupon;
      if (paid > baseDue) {
        displayTax = paid - baseDue;
      }
    }

    return ServiceBookingPriceSummary(
      subTotal: subTotal,
      discount: productDiscountAmount,
      tax: displayTax,
      coupon: coupon,
      totalPayable: totalPayable,
      taxModelLabel: resolveTaxModelLabel(taxModel),
    );
  }
}
