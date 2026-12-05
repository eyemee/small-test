import 'dart:async';

import 'package:checkout_app/coupon_api.dart';
import 'package:checkout_app/native_checkout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCouponApi implements CouponApi {
  FakeCouponApi({this.fail = false, this.gate});
  final bool fail;
  final Completer<void>? gate;
  final calls = <String>[];
  static const coupons = {
    'SAVE10': Coupon(type: 'percent', value: 10),
    'WELCOME5': Coupon(type: 'fixed', value: 5),
  };

  @override
  Future<Coupon?> validate(String code) async {
    calls.add(code);
    if (gate != null) await gate!.future;
    if (fail) throw CouponApiException('offline');
    return coupons[code.toUpperCase()];
  }
}

String text(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!;

Future<void> pump(WidgetTester t, CouponApi api) => t.pumpWidget(
    MaterialApp(home: Scaffold(body: NativeCheckoutScreen(api: api))));

void main() {
  testWidgets('totals render with thousands separators', (t) async {
    await pump(t, FakeCouponApi());
    expect(text(t, 'subtotal'), r'$1,338.50');
    expect(text(t, 'total'), r'$1,338.50');
    expect(text(t, 'discount'), '–');
  });

  testWidgets('valid percent coupon applies discount on tap', (t) async {
    await pump(t, FakeCouponApi());
    await t.enterText(find.byKey(const Key('coupon-code')), ' save10 ');
    await t.tap(find.byKey(const Key('apply-coupon')));
    await t.pumpAndSettle();
    expect(text(t, 'discount'), r'-$133.85');
    expect(text(t, 'total'), r'$1,204.65');
    expect(text(t, 'coupon-msg'), r'Coupon applied: you save $133.85.');
  });

  testWidgets('fixed coupon applies via keyboard "Go"', (t) async {
    await pump(t, FakeCouponApi());
    await t.enterText(find.byKey(const Key('coupon-code')), 'WELCOME5');
    await t.testTextInput.receiveAction(TextInputAction.go);
    await t.pumpAndSettle();
    expect(text(t, 'total'), r'$1,333.50');
  });

  testWidgets('unknown coupon shows error, total unchanged', (t) async {
    await pump(t, FakeCouponApi());
    await t.enterText(find.byKey(const Key('coupon-code')), 'NOPE');
    await t.tap(find.byKey(const Key('apply-coupon')));
    await t.pumpAndSettle();
    expect(text(t, 'coupon-msg'), 'Coupon not found');
    expect(text(t, 'total'), r'$1,338.50');
  });

  testWidgets('empty code prompts without calling the API', (t) async {
    final api = FakeCouponApi();
    await pump(t, api);
    await t.tap(find.byKey(const Key('apply-coupon')));
    await t.pump();
    expect(text(t, 'coupon-msg'), 'Enter a coupon code.');
    expect(api.calls, isEmpty);
  });

  testWidgets('network failure shows a retry message', (t) async {
    await pump(t, FakeCouponApi(fail: true));
    await t.enterText(find.byKey(const Key('coupon-code')), 'SAVE10');
    await t.tap(find.byKey(const Key('apply-coupon')));
    await t.pumpAndSettle();
    expect(text(t, 'coupon-msg'), contains("Couldn't check the coupon"));
    expect(text(t, 'total'), r'$1,338.50');
  });

  testWidgets('button is disabled while checking; double tap sends one request',
      (t) async {
    final gate = Completer<void>();
    final api = FakeCouponApi(gate: gate);
    await pump(t, api);
    await t.enterText(find.byKey(const Key('coupon-code')), 'SAVE10');
    await t.tap(find.byKey(const Key('apply-coupon')));
    await t.pump();
    final button = t.widget<FilledButton>(find.byKey(const Key('apply-coupon')));
    expect(button.onPressed, isNull);
    await t.tap(find.byKey(const Key('apply-coupon')), warnIfMissed: false);
    await t.testTextInput.receiveAction(TextInputAction.go);
    gate.complete();
    await t.pumpAndSettle();
    expect(api.calls, ['SAVE10']);
    expect(text(t, 'total'), r'$1,204.65');
  });
}
