import 'dart:convert';

import 'package:checkout_app/coupon_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('posts the code and parses a valid coupon', () async {
    late http.Request sent;
    final api = HttpCouponApi('http://server', client: MockClient((req) async {
      sent = req;
      return http.Response(
          jsonEncode({'ok': true, 'coupon': {'type': 'percent', 'value': 10}}), 200);
    }));
    final coupon = await api.validate('SAVE10');
    expect(sent.method, 'POST');
    expect(sent.url.toString(), 'http://server/api/coupons/validate');
    expect(jsonDecode(sent.body), {'code': 'SAVE10'});
    expect(coupon!.type, 'percent');
    expect(coupon.discountFor(1338.5), closeTo(133.85, 1e-9));
  });

  test('404 means unknown coupon', () async {
    final api = HttpCouponApi('http://server',
        client: MockClient((_) async => http.Response('{"ok":false}', 404)));
    expect(await api.validate('NOPE'), isNull);
  });

  test('server errors and network failures throw', () async {
    final err = HttpCouponApi('http://server',
        client: MockClient((_) async => http.Response('boom', 500)));
    expect(err.validate('X'), throwsA(isA<CouponApiException>()));
    final down = HttpCouponApi('http://server',
        client: MockClient((_) async => throw http.ClientException('refused')));
    expect(down.validate('X'), throwsA(isA<CouponApiException>()));
  });
}
