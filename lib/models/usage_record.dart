import 'package:intl/intl.dart';

class UsageRecord {
  UsageRecord({
    required this.timestamp,
    required this.provider,
    required this.model,
    required this.promptTokens,
    required this.completionTokens,
    required this.currency,
    required this.cost,
  });

  final DateTime timestamp;
  final String provider;
  final String model;
  final int promptTokens;
  final int completionTokens;
  final String currency; // 'USD' | 'RUB'
  final double cost; // стоимость для записи

  int get totalTokens => promptTokens + completionTokens;
  String get dayKey => DateFormat('yyyy-MM-dd').format(timestamp);

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'provider': provider,
        'model': model,
        'promptTokens': promptTokens,
        'completionTokens': completionTokens,
        'currency': currency,
        'cost': cost,
      };

  factory UsageRecord.fromJson(Map<String, dynamic> json) => UsageRecord(
        timestamp: DateTime.parse(json['timestamp'] as String),
        provider: json['provider'] as String,
        model: json['model'] as String,
        promptTokens: (json['promptTokens'] as num).toInt(),
        completionTokens: (json['completionTokens'] as num).toInt(),
        currency: json['currency'] as String,
        cost: (json['cost'] as num).toDouble(),
      );
}


