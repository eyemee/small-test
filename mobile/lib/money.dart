import 'package:intl/intl.dart';

final _usd = NumberFormat.currency(locale: 'en_US', symbol: r'$');

/// 1249.5 -> "$1,249.50" (same output as the web checkout's formatMoney).
String formatMoney(num amount) => _usd.format(amount);
