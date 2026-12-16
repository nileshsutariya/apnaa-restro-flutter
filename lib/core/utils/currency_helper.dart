import 'package:intl/intl.dart';

class CurrencyHelper {
  CurrencyHelper._();

  static const Map<String, String> _symbols = {
    'AED': 'د.إ',
    'AUD': '\$',
    'BDT': '৳',
    'BHD': '.د.ب',
    'BRL': 'R\$',
    'CAD': '\$',
    'CHF': 'Fr.',
    'CNY': '¥',
    'EUR': '€',
    'GBP': '£',
    'HKD': 'HK\$',
    'IDR': 'Rp',
    'ILS': '₪',
    'INR': '₹',
    'JPY': '¥',
    'KES': 'KSh',
    'KRW': '₩',
    'KWD': 'KWD',
    'LKR': 'Rs',
    'MXN': '\$',
    'MYR': 'RM',
    'NGN': '₦',
    'NOK': 'kr',
    'NPR': 'NRs',
    'NZD': 'NZ\$',
    'OMR': 'OMR',
    'PHP': '₱',
    'PKR': 'Rs.',
    'PLN': 'zł',
    'QAR': 'QR',
    'RUB': 'R',
    'SAR': 'SR',
    'SEK': 'kr',
    'SGD': 'S\$',
    'THB': '฿',
    'TRY': '₺',
    'USD': '\$',
    'VND': '₫',
    'ZAR': 'R',
  };

  static String symbolFor(String? currencyCode) {
    if (currencyCode == null || currencyCode.isEmpty) return '₹';
    return _symbols[currencyCode.toUpperCase()] ?? currencyCode;
  }

  static String format(num? amount, {String? currencyCode, String? symbol, int decimals = 2}) {
    final val = (amount ?? 0).toDouble();
    final sym = symbol ?? symbolFor(currencyCode);
    final formatter = NumberFormat.currency(
      symbol: sym,
      decimalDigits: decimals,
    );
    return formatter.format(val);
  }
}
