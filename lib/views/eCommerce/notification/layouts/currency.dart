import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ready_ecommerce/models/eCommerce/currency/currency_model.dart';
import 'package:ready_ecommerce/services/eCommerce/currency/currency.dart';
import 'package:ready_ecommerce/utils/global_function.dart';

class CurrencyState {
  final String currency;
  final double exchangeRate;

  CurrencyState({required this.currency, required this.exchangeRate});
}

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

final currencyProvider = StateNotifierProvider<CurrencyNotifier, CurrencyState>(
  (ref) => CurrencyNotifier(),
);

// Currency Exchange Screen
class CurrencyExchangeScreen extends ConsumerStatefulWidget {
  const CurrencyExchangeScreen({super.key});

  @override
  ConsumerState<CurrencyExchangeScreen> createState() =>
      _CurrencyExchangeScreenState();
}

class _CurrencyExchangeScreenState
    extends ConsumerState<CurrencyExchangeScreen> {
  late Future<List<CurrencyExchange>> _exchangeRates;
  final TextEditingController _searchController = TextEditingController();
  List<CurrencyExchange> _filteredExchangeRates = [];
  List<CurrencyExchange> _allExchangeRates = [];

  @override
  void initState() {
    super.initState();
    _exchangeRates = ForexService().fetchExchangeRates(context);
    _searchController.addListener(_filterList);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterList);
    _searchController.dispose();
    super.dispose();
  }

  void _filterList() {
    setState(() {
      if (_searchController.text.isEmpty) {
        _filteredExchangeRates = _allExchangeRates;
      } else {
        _filteredExchangeRates = _allExchangeRates
            .where((rate) =>
                rate.currencyName
                    .toLowerCase()
                    .contains(_searchController.text.toLowerCase()) ||
                rate.currencyActualName
                    .toLowerCase()
                    .contains(_searchController.text.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedCurrency = ref.watch(currencyProvider);
    final currencyNotifier = ref.read(currencyProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Exchange Rates'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Currency',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<CurrencyExchange>>(
        future: _exchangeRates,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No data available'));
          } else {
            List<CurrencyExchange> exchangeRates = snapshot.data!;

            exchangeRates = _filterAndKeepHighestRateUSD(exchangeRates);

            if (!exchangeRates.any((rate) => rate.currencyCode == 'TZS')) {
              exchangeRates.add(CurrencyExchange(
                branchName: "",
                currencyCode: "TZS",
                currencyName: "TZS",
                currencyActualName: "Tanzanian Shilling",
                buyingRate: 1,
                sellingRate: 1,
                effectiveDateTime: "",
              ));
            }

            exchangeRates.sort((a, b) {
              if (a.currencyCode == "TZS") return -1;
              if (b.currencyCode == "TZS") return 1;

              if (a.currencyCode == "USD" && a.sellingRate > b.sellingRate) return -1;
              if (b.currencyCode == "USD" && b.sellingRate > a.sellingRate) return 1;

              return a.currencyName.compareTo(b.currencyName);
            });

            _allExchangeRates = exchangeRates;
            _filteredExchangeRates = exchangeRates;

            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _filteredExchangeRates.length,
              itemBuilder: (context, index) {
                final rate = _filteredExchangeRates[index];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Text(
                        getCurrencyFlag(rate.currencyCode),
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(rate.currencyName),
                        Text(
                          GlobalFunction.price(
                            currency: selectedCurrency.currency,
                            position: 'prefix',
                            price: rate.sellingRate.toString(),
                          ),
                        ),
                      ],
                    ),
                    trailing: Radio<String>(
                      value: rate.currencyName,
                      groupValue: selectedCurrency.currency,
                      onChanged: (value) {
                        if (value != null) {
                          currencyNotifier.setCurrency(value, rate.sellingRate);
                        }
                      },
                    ),
                    onTap: () => currencyNotifier.setCurrency(
                        rate.currencyName, rate.sellingRate),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  List<CurrencyExchange> _filterAndKeepHighestRateUSD(List<CurrencyExchange> rates) {
    final usdRates = rates.where((rate) => rate.currencyCode == "USD").toList();
    if (usdRates.isNotEmpty) {
      final highestUsd = usdRates.reduce((a, b) => a.sellingRate > b.sellingRate ? a : b);
     
      rates = rates.where((rate) => rate.currencyCode != "USD").toList();
      rates.add(highestUsd);
    }
    return rates;
  }

 String getCurrencyFlag(String currencyCode) {
    const currencyFlags = {
      "USD": "🇺🇸", // United States Dollar
      "EUR": "🇪🇺", // Euro
      "GBP": "🇬🇧", // British Pound
      "TZS": "🇹🇿", // Tanzanian Shilling
      "KES": "🇰🇪", // Kenyan Shilling
      "UGX": "🇺🇬", // Ugandan Shilling
      "RWF": "🇷🇼", // Rwandan Franc
      "ZMW": "🇿🇲", // Zambian Kwacha
      "BWP": "🇧🇼", // Botswana Pula
      "NAD": "🇳🇦", // Namibian Dollar
      "ZAR": "🇿🇦", // South African Rand
      "GHS": "🇬🇭", // Ghanaian Cedi
      "NGN": "🇳🇬", // Nigerian Naira
      "EGP": "🇪🇬", // Egyptian Pound
      "DZD": "🇩🇿", // Algerian Dinar
      "MAD": "🇲🇦", // Moroccan Dirham
      "INR": "🇮🇳", // Indian Rupee
      "PKR": "🇵🇰", // Pakistani Rupee
      "BDT": "🇧🇩", // Bangladeshi Taka
      "CNY": "🇨🇳", // Chinese Yuan
      "JPY": "🇯🇵", // Japanese Yen
      "KRW": "🇰🇷", // South Korean Won
      "THB": "🇹🇭", // Thai Baht
      "SGD": "🇸🇬", // Singapore Dollar
      "MYR": "🇲🇾", // Malaysian Ringgit
      "IDR": "🇮🇩", // Indonesian Rupiah
      "VND": "🇻🇳", // Vietnamese Dong
      "AUD": "🇦🇺", // Australian Dollar
      "NZD": "🇳🇿", // New Zealand Dollar
      "CAD": "🇨🇦", // Canadian Dollar
      "CHF": "🇨🇭", // Swiss Franc
      "SEK": "🇸🇪", // Swedish Krona
      "NOK": "🇳🇴", // Norwegian Krone
      "DKK": "🇩🇰", // Danish Krone
      "BRL": "🇧🇷", // Brazilian Real
      "MXN": "🇲🇽", // Mexican Peso
      "ARS": "🇦🇷", // Argentine Peso
      "CLP": "🇨🇱", // Chilean Peso
      "COP": "🇨🇴", // Colombian Peso
      "PEN": "🇵🇪", // Peruvian Sol
      "VEF": "🇻🇪", // Venezuelan Bolívar
      "TRY": "🇹🇷", // Turkish Lira
      "UAH": "🇺🇦", // Ukrainian Hryvnia
      "RUB": "🇷🇺", // Russian Ruble
      "SAR": "🇸🇦", // Saudi Riyal
      "AED": "🇦🇪", // UAE Dirham
      "QAR": "🇶🇦", // Qatari Riyal
      "KWD": "🇰🇼", // Kuwaiti Dinar
      "BHD": "🇧🇭", // Bahraini Dinar
      "OMR": "🇴🇲", // Omani Rial
      "LKR": "🇱🇰", // Sri Lankan Rupee
      "NPR": "🇳🇵", // Nepalese Rupee
      "HKD": "🇭🇰", // Hong Kong Dollar
      "TWD": "🇹🇼", // Taiwan Dollar
      "PHP": "🇵🇭", // Philippine Peso
    };

    return currencyFlags[currencyCode.toUpperCase()] ?? "🏳"; 
  }

}
