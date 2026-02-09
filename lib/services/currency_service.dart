import 'package:flutter/foundation.dart';

class CurrencyService {
  static final Map<String, double> _exchangeRates = {
    'USD': 1.0,
    'EUR': 0.92,
    'GBP': 0.79,
    'JPY': 149.50,
    'CNY': 7.24,
    'INR': 83.12,
    'AUD': 1.53,
    'CAD': 1.36,
    'CHF': 0.88,
    'SGD': 1.34,
    'HKD': 7.83,
    'NZD': 1.64,
    'SEK': 10.36,
    'KRW': 1329.50,
    'NOK': 10.58,
    'MXN': 17.08,
    'BRL': 4.97,
    'ZAR': 18.65,
    'THB': 35.82,
    'MYR': 4.72,
  };

  static List<String> get supportedCurrencies =>
      _exchangeRates.keys.toList()..sort();

  static double convert({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) {
    if (fromCurrency == toCurrency) return amount;

    final fromRate = _exchangeRates[fromCurrency];
    final toRate = _exchangeRates[toCurrency];

    if (fromRate == null || toRate == null) {
      debugPrint('Currency not supported: $fromCurrency or $toCurrency');
      return amount;
    }

    final amountInUSD = amount / fromRate;
    final convertedAmount = amountInUSD * toRate;

    return convertedAmount;
  }

  static double getExchangeRate({
    required String fromCurrency,
    required String toCurrency,
  }) {
    if (fromCurrency == toCurrency) return 1.0;

    final fromRate = _exchangeRates[fromCurrency];
    final toRate = _exchangeRates[toCurrency];

    if (fromRate == null || toRate == null) {
      return 1.0;
    }

    return toRate / fromRate;
  }

  static String formatCurrency(double amount, String currency) {
    final symbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'JPY': '¥',
      'CNY': '¥',
      'INR': '₹',
      'AUD': 'A\$',
      'CAD': 'C\$',
      'CHF': 'CHF',
      'SGD': 'S\$',
      'HKD': 'HK\$',
      'NZD': 'NZ\$',
      'SEK': 'kr',
      'KRW': '₩',
      'NOK': 'kr',
      'MXN': '\$',
      'BRL': 'R\$',
      'ZAR': 'R',
      'THB': '฿',
      'MYR': 'RM',
    };

    final symbol = symbols[currency] ?? currency;
    return '$symbol${amount.toStringAsFixed(2)}';
  }
}
