import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_first_app/providers/analytics_provider.dart';
import 'package:provider/provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsProvider>(
      builder: (context, a, _) {
        final stats = a.byModel();
        final fInt = NumberFormat.decimalPattern();
        final fUsd = NumberFormat.currency(symbol: '\$', decimalDigits: 6);
        final fRub = NumberFormat.currency(locale: 'ru_RU', symbol: '₽');

        if (stats.isEmpty) {
          return const Center(child: Text('Пока нет данных. Отправьте первое сообщение.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, i) {
            final model = stats.keys.elementAt(i);
            final s = stats[model]!;
            return ListTile(
              title: Text(model),
              subtitle: Text('prompt: ${fInt.format(s.promptTokens)}  •  completion: ${fInt.format(s.completionTokens)}  •  total: ${fInt.format(s.totalTokens)}'),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('USD: ${fUsd.format(s.costUsd)}', style: Theme.of(context).textTheme.labelLarge),
                  Text('RUB: ${fRub.format(s.costRub)}', style: Theme.of(context).textTheme.labelLarge),
                ],
              ),
            );
          },
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemCount: stats.length,
        );
      },
    );
  }
}


