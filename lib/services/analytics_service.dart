import 'package:my_first_app/models/usage_record.dart';
import 'package:my_first_app/services/storage_service.dart';

class AnalyticsService {
  AnalyticsService({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;
  final List<UsageRecord> _records = <UsageRecord>[];

  List<UsageRecord> get records => List.unmodifiable(_records);

  Future<void> load() async {
    final list = await _storage.readList();
    _records
      ..clear()
      ..addAll(list.map(UsageRecord.fromJson));
  }

  Future<void> addRecord(UsageRecord record) async {
    _records.add(record);
    await _storage.writeList(_records.map((e) => e.toJson()).toList());
  }

  Map<String, TokenStats> aggregateByModel() {
    final Map<String, List<UsageRecord>> grouped = <String, List<UsageRecord>>{};
    for (final r in _records) {
      (grouped[r.model] ??= <UsageRecord>[]).add(r);
    }
    return grouped.map((model, recs) {
      final int prompt = recs.fold<int>(0, (a, b) => a + b.promptTokens);
      final int completion = recs.fold<int>(0, (a, b) => a + b.completionTokens);
      final double costUsd = recs.where((e) => e.currency == 'USD').fold(0.0, (a, b) => a + b.cost);
      final double costRub = recs.where((e) => e.currency == 'RUB').fold(0.0, (a, b) => a + b.cost);
      return MapEntry(model, TokenStats(promptTokens: prompt, completionTokens: completion, costUsd: costUsd, costRub: costRub));
    });
  }

  Map<String, double> dailyExpenses({required String currency}) {
    final Map<String, double> out = <String, double>{};
    for (final r in _records.where((e) => e.currency == currency)) {
      out.update(r.dayKey, (v) => v + r.cost, ifAbsent: () => r.cost);
    }
    out.removeWhere((_, v) => v == 0);
    return out;
  }
}

class TokenStats {
  TokenStats({required this.promptTokens, required this.completionTokens, required this.costUsd, required this.costRub});

  final int promptTokens;
  final int completionTokens;
  final double costUsd;
  final double costRub;

  int get totalTokens => promptTokens + completionTokens;
}


