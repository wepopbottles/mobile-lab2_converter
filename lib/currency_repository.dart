import 'dart:convert';

import 'package:http/http.dart' as http;

import 'currency_rate.dart';

class CurrencyRepository {
  Future<CurrencyRate> getRates(String baseCurrency) async {
    final url = Uri.https('open.er-api.com', '/v6/latest/$baseCurrency');
    final http.Response response;
    try {
      response = await http.get(url).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw Exception('Нет подключения к интернету');
    }

    if (response.statusCode != 200) {
      throw Exception('Ошибка сервера: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json['result'] != 'success') {
      throw Exception('Сервер не смог вернуть курсы');
    }

    return CurrencyRate.fromJson(json);
  }
}
