import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'conversion_result.dart';
import 'currency.dart';
import 'currency_repository.dart';

class ConverterState extends ChangeNotifier {
  final repository = CurrencyRepository();

  final currencies = Currency.values;

  final Set<Currency> _favorites = {};

  Set<Currency> get favorites => UnmodifiableSetView(_favorites);

  void toggleFavorite(Currency currency) {
    if (!_favorites.remove(currency)) {
      _favorites.add(currency);
    }

    notifyListeners();
  }

  bool isFavorite(Currency currency) {
    return _favorites.contains(currency);
  }

  Currency _from = Currency.eur;
  Currency _to = Currency.rub;

  Currency get from => _from;
  Currency get to => _to;

  bool isLoading = false;
  String? errorMessage;

  ConversionResult? result;
  final List<ConversionResult> _history = [];

  List<ConversionResult> get history => UnmodifiableListView(_history);

  void setFrom(Currency value) {
    _from = value;
    notifyListeners();
  }

  void setTo(Currency value) {
    _to = value;
    notifyListeners();
  }

  void swap() {
    final temp = _from;
    _from = _to;
    _to = temp;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  Future<void> convert(String text) async {
    errorMessage = null;
    result = null;

    final amount = text.trim().replaceAll(',', '.');
    final value = double.tryParse(amount);
    if (amount.isEmpty) {
      errorMessage = 'Введите сумму';
    } else if (value == null || !value.isFinite) {
      errorMessage = 'Сумма должна быть числом';
    } else if (value < 0) {
      errorMessage = 'Сумма не может быть отрицательной';
    }

    if (value == null || errorMessage != null) {
      notifyListeners();
      return;
    }

    final fromCurrency = from;
    final toCurrency = to;
    isLoading = true;
    notifyListeners();
    try {
      final data = await repository.getRates(fromCurrency.code);
      final rate = data.rates[toCurrency.code];

      if (rate == null) {
        throw Exception('Нет курса для валюты ${toCurrency.code}');
      }

      final conversion = ConversionResult(
        from: fromCurrency,
        to: toCurrency,
        amount: value,
        rate: rate,
        convertedAmount: value * rate,
        updated: data.updated,
      );
      result = conversion;

      _history.insert(0, conversion);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    isLoading = false;
    notifyListeners();
  }
}
