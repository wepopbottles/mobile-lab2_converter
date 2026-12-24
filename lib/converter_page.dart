import 'package:flutter/material.dart';

import 'conversion_result.dart';
import 'currency.dart';
import 'converter_state.dart';

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final amountController = TextEditingController();
  final state = ConverterState();

  @override
  void dispose() {
    amountController.dispose();
    state.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    final d = date.toLocal();
    final minutes = d.minute.toString().padLeft(2, '0');
    return '${d.day}.${d.month}.${d.year} ${d.hour}:$minutes';
  }

  Widget buildDropdown(Currency value, ValueChanged<Currency> onChanged) {
    return DropdownButton<Currency>(
      value: value,
      isExpanded: true,
      items: state.currencies.map((code) {
        return DropdownMenuItem(
          value: code,
          child: Row(
            children: [
              Text(code.code),
              const Spacer(),
              IconButton(
                icon: Icon(
                  state.isFavorite(code) ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
                onPressed: () {
                  state.toggleFavorite(code);
                },
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
    );
  }

  Widget buildResultCard(ConversionResult result) {
    final from = result.from.code;
    final to = result.to.code;
    final rate = result.rate.toStringAsFixed(4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${formatAmount(result.amount)} $from = ${formatAmount(result.convertedAmount)} $to',
        ),
        Text('Курс: 1 $from = $rate $to'),
        Text('Обновлено: ${formatDate(result.updated)}'),
      ],
    );
  }

  Widget buildFavorites() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Избранные валюты',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: state.favorites.map((currency) {
            return ActionChip(
              avatar: const Icon(Icons.star, color: Colors.amber),
              label: Text(currency.code),
              onPressed: () {
                state.setFrom(currency);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер валют'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ListenableBuilder(
            listenable: state,
            builder: (context, child) {
              final result = state.result;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.favorites.isNotEmpty) ...[
                    buildFavorites(),
                    const SizedBox(height: 20),
                  ],
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Сумма',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: buildDropdown(state.from, state.setFrom)),
                      IconButton(
                        icon: const Icon(Icons.swap_horiz),
                        onPressed: () {
                          state.swap();
                          if (state.result != null) {
                            state.convert(amountController.text);
                          }
                        },
                      ),
                      Expanded(child: buildDropdown(state.to, state.setTo)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: state.isLoading
                        ? null
                        : () => state.convert(amountController.text),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Конвертировать'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (state.isLoading)
                    const Center(child: CircularProgressIndicator()),

                  if (state.errorMessage != null)
                    Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),

                  if (result != null) buildResultCard(result),
                  if (state.history.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('История', style: TextStyle(fontSize: 18)),
                        TextButton(
                          onPressed: state.clearHistory,
                          child: const Text('Очистить'),
                        ),
                      ],
                    ),
                    for (final item in state.history) Text(item.format()),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
