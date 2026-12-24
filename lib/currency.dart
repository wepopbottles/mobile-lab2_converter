enum Currency { usd, eur, rub, gbp, cny, jpy, kzt, byn, tryCurrency }

extension CurrencyCode on Currency {
  String get code => this == Currency.tryCurrency ? 'TRY' : name.toUpperCase();
}
