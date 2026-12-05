import 'dart:convert';

import 'package:http/http.dart' as http;

class Coupon {
  const Coupon({required this.type, required this.value});

  /// 'percent' or 'fixed'
  final String type;
  final num value;

  num discountFor(num subtotal) =>
      type == 'percent' ? subtotal * value / 100 : value;
}

class CouponApiException implements Exception {
  CouponApiException(this.message);
  final String message;
  @override
  String toString() => 'CouponApiException: $message';
}

abstract class CouponApi {
  /// Returns the coupon, or null if the code doesn't exist.
  /// Throws [CouponApiException] if the server can't be reached or errors.
  Future<Coupon?> validate(String code);
}

/// Talks to the same endpoint the web checkout uses: POST /api/coupons/validate.
class HttpCouponApi implements CouponApi {
  HttpCouponApi(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  @override
  Future<Coupon?> validate(String code) async {
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$baseUrl/api/coupons/validate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'code': code}),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw CouponApiException('Network error: $e');
    }
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      throw CouponApiException('Unexpected status ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final coupon = data['coupon'] as Map<String, dynamic>;
    return Coupon(type: coupon['type'] as String, value: coupon['value'] as num);
  }
}
