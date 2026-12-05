import 'package:material_ui/material_ui.dart';

import 'coupon_api.dart';
import 'money.dart';

class CartItem {
  const CartItem(this.name, this.price);
  final String name;
  final num price;
}

const demoCart = [
  CartItem('Espresso machine', 1249.00),
  CartItem('Milk frother', 89.50),
];

/// The checkout and coupon flow rebuilt as native Flutter widgets.
class NativeCheckoutScreen extends StatefulWidget {
  const NativeCheckoutScreen({super.key, required this.api, this.items = demoCart});

  final CouponApi api;
  final List<CartItem> items;

  @override
  State<NativeCheckoutScreen> createState() => _NativeCheckoutScreenState();
}

enum _MsgKind { none, error, success }

class _NativeCheckoutScreenState extends State<NativeCheckoutScreen> {
  final _code = TextEditingController();
  num _discount = 0;
  bool _busy = false;
  String _message = '';
  _MsgKind _kind = _MsgKind.none;

  num get _subtotal => widget.items.fold<num>(0, (sum, i) => sum + i.price);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _say(String message, _MsgKind kind) => setState(() {
        _message = message;
        _kind = kind;
      });

  Future<void> _apply() async {
    if (_busy) return; // ignore double taps while a request is in flight
    final code = _code.text.trim();
    if (code.isEmpty) return _say('Enter a coupon code.', _MsgKind.error);

    setState(() => _busy = true);
    try {
      final coupon = await widget.api.validate(code);
      if (!mounted) return;
      if (coupon == null) return _say('Coupon not found', _MsgKind.error);
      setState(() => _discount = coupon.discountFor(_subtotal));
      _say('Coupon applied: you save ${formatMoney(_discount)}.', _MsgKind.success);
    } on CouponApiException {
      if (mounted) {
        _say("Couldn't check the coupon. Check your connection and try again.",
            _MsgKind.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _row(String label, String value, {Key? key, bool bold = false}) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, key: key, style: style)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final item in widget.items) _row(item.name, formatMoney(item.price)),
        _row('Subtotal', formatMoney(_subtotal), key: const Key('subtotal')),
        _row('Discount', _discount == 0 ? '–' : '-${formatMoney(_discount)}',
            key: const Key('discount')),
        const Divider(),
        _row('Total', formatMoney(_subtotal - _discount),
            key: const Key('total'), bold: true),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('coupon-code'),
                controller: _code,
                decoration: const InputDecoration(
                    labelText: 'Coupon code', border: OutlineInputBorder()),
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _apply(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const Key('apply-coupon'),
              onPressed: _busy ? null : _apply,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Apply coupon'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            _message,
            key: const Key('coupon-msg'),
            style: TextStyle(
              color: switch (_kind) {
                _MsgKind.error => colors.error,
                _MsgKind.success => Colors.green.shade700,
                _MsgKind.none => null,
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.tonal(onPressed: () {}, child: const Text('Pay now')),
      ],
    );
  }
}
