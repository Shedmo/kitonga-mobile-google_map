import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyNotifier extends StateNotifier<CurrencyState> {
  CurrencyNotifier() : super(CurrencyState(currency: '', exchangeRate: 1.0)) {
    _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    final currency = prefs.getString('selected_currency') ?? '';
    final exchangeRate = prefs.getDouble('selected_exchange_rate') ?? 1.0;
    state = CurrencyState(currency: currency, exchangeRate: exchangeRate);
  }

  Future<void> setCurrency(String currency, double exchangeRate) async {
    state = CurrencyState(currency: currency, exchangeRate: exchangeRate);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_currency', currency);
    await prefs.setDouble('selected_exchange_rate', exchangeRate);
  }
}

class CurrencyState {
  final String currency;
  final double exchangeRate;

  CurrencyState({required this.currency, required this.exchangeRate});
}

final currencyProvider = StateNotifierProvider<CurrencyNotifier, CurrencyState>(
  (ref) => CurrencyNotifier(),
);