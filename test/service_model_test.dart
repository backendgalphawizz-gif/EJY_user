import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = {
    'id': 9,
    'unit_price': 999.5,
    'discount': 0.5,
    'tax': '18',
    'shipping_cost': 1.25,
    'seller': {'id': 1, 'wallet': 10.5, 'earning_wallet': 4.25, 'wallet_maintain': 1.5},
  };

  test('a service with decimal amounts is read without losing paise', () {
    final service = ServiceData.fromJson(json);
    expect(service.unitPrice, 999.5);
    expect(service.discount, 0.5);
    expect(service.seller!.wallet, 10.5);
  });

  test('booking history keeps decimal service prices', () {
    final booking = ServiceHistoryData.fromJson(
        {'id': 1, 'paid_amount': 999.5, 'service': json, 'seller': json['seller']});
    expect(booking.service!.unitPrice, 999.5);
  });
}
