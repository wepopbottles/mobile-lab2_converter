import 'currency.dart';

String formatAmount(double amount) => amount.toStringAsFixed(2);

class ConversionResult {
  const ConversionResult({
    required this.from,
    required this.to,
    required this.amount,
    required this.rate,
    required this.convertedAmount,
    required this.updated,
  });

  final Currency from;
  final Currency to;
  final double amount;
  final double rate;
  final double convertedAmount;
  final DateTime updated;
  String format() =>
      '${formatAmount(amount)} ${from.code} → '
      '${formatAmount(convertedAmount)} ${to.code}';
}
