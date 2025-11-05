import 'package:flutter/foundation.dart';
import 'package:my_first_app/models/usage_record.dart';
import 'package:my_first_app/services/analytics_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _service = AnalyticsService();
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<UsageRecord> get records => _service.records;

  Future<void> load() async {
    await _service.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> add(UsageRecord record) async {
    await _service.addRecord(record);
    notifyListeners();
  }

  Map<String, TokenStats> byModel() => _service.aggregateByModel();

  Map<String, double> expensesByDay({required String currency}) => _service.dailyExpenses(currency: currency);
}


