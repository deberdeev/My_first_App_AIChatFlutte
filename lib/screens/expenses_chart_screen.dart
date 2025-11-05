import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_first_app/providers/analytics_provider.dart';
import 'package:provider/provider.dart';

class ExpensesChartScreen extends StatefulWidget {
  const ExpensesChartScreen({super.key});

  @override
  State<ExpensesChartScreen> createState() => _ExpensesChartScreenState();
}

class _ExpensesChartScreenState extends State<ExpensesChartScreen> {
  String currency = 'USD';

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsProvider>(
      builder: (context, a, _) {
        final map = a.expensesByDay(currency: currency);
        final days = map.keys.toList()..sort();
        final values = days.map((d) => map[d] ?? 0.0).toList();
        final maxY = values.fold<double>(0.0, (m, v) => v > m ? v : m);
        final f = NumberFormat.currency(symbol: currency == 'USD' ? '\$' : '₽');

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text('Валюта:'),
                  const SizedBox(width: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'USD', label: Text('USD')),
                      ButtonSegment(value: 'RUB', label: Text('RUB')),
                    ],
                    selected: {currency},
                    onSelectionChanged: (sel) => setState(() => currency = sel.first),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: days.isEmpty
                    ? const Center(child: Text('Нет данных для отображения'))
                    : BarChart(
                        BarChartData(
                          maxY: (maxY * 1.2).clamp(1.0, double.infinity),
                          gridData: FlGridData(show: true),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 56,
                                getTitlesWidget: (value, meta) => Text(f.format(value)),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final i = value.toInt();
                                  if (i < 0 || i >= days.length) return const SizedBox.shrink();
                                  final d = days[i];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(DateFormat('MM-dd').format(DateTime.parse(d))),
                                  );
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          barGroups: [
                            for (int i = 0; i < days.length; i++)
                              BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: values[i],
                                    color: Theme.of(context).colorScheme.primary,
                                    width: 14,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}


