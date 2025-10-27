class CurrencyExchange {
  final String branchName;
  final String currencyCode;
  final String currencyName;
  final String currencyActualName;
  final double buyingRate;
  final double sellingRate;
  final String effectiveDateTime;

  CurrencyExchange({
    required this.branchName,
    required this.currencyCode,
    required this.currencyName,
    required this.currencyActualName,
    required this.buyingRate,
    required this.sellingRate,
    required this.effectiveDateTime,
  });

  factory CurrencyExchange.fromJson(Map<String, dynamic> json) {
    return CurrencyExchange(
      branchName: json['branch_name'],
      currencyCode: json['currency_code'],
      currencyName: json['currency_name'],
      currencyActualName: json['currency_actual_name'],
      buyingRate: json['buying_rate'].toDouble(),
      sellingRate: json['selling_rate'].toDouble(),
      effectiveDateTime: json['effective_date_and_time'],
    );
  }
}
