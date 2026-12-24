class CurrencyRate {
  final Map<String, double> rates;
  final DateTime updated;

  CurrencyRate({required this.rates, required this.updated});
  factory CurrencyRate.fromJson(Map<String, dynamic> json) {
    final Map<String, double> rates = {};

    json['rates'].forEach((code, value) {
      rates[code] = value.toDouble();
    });

    final seconds = json['time_last_update_unix'];

    return CurrencyRate(
      rates: rates,
      updated: DateTime.fromMillisecondsSinceEpoch(seconds * 1000),
    );
  }
}
