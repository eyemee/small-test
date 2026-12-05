import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'coupon_api.dart';
import 'native_checkout.dart';
import 'web_checkout.dart';

void main() => runApp(const CheckoutApp());

class CheckoutApp extends StatelessWidget {
  const CheckoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Checkout',
      theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _baseUrl = checkoutBaseUrl();
  late final _api = HttpCouponApi(_baseUrl);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tab == 0 ? 'Web checkout' : 'Native checkout')),
      body: SafeArea(
        child: _tab == 0
            ? WebCheckoutScreen(baseUrl: _baseUrl)
            : NativeCheckoutScreen(api: _api),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.language), label: 'Web (WebView)'),
          NavigationDestination(icon: Icon(Icons.phone_iphone), label: 'Native'),
        ],
      ),
    );
  }
}
