import 'package:flutter/foundation.dart';
import 'package:my_first_app/api/openrouter_client.dart';
import 'package:my_first_app/models/message.dart';
import 'package:my_first_app/models/provider_type.dart';
import 'package:my_first_app/models/usage_record.dart';
import 'package:my_first_app/providers/analytics_provider.dart';
import 'package:my_first_app/providers/app_settings_provider.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = <ChatMessage>[];
  bool _isSending = false;

  AppSettingsProvider? _settings;
  AnalyticsProvider? _analytics;

  void bind(AppSettingsProvider settings, AnalyticsProvider analytics) {
    _settings = settings;
    _analytics = analytics;
  }

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;

  void clear() {
    _messages.clear();
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final settings = _settings;
    final analytics = _analytics;
    if (settings == null || analytics == null) return;
    if (settings.currentApiKey.isEmpty) {
      throw Exception('API ключ не задан. Укажите его в настройках.');
    }

    _messages.add(ChatMessage(role: 'user', content: text));
    _isSending = true;
    notifyListeners();

    try {
      final client = OpenRouterClient(
        baseUrl: settings.currentBaseUrl,
        apiKey: settings.currentApiKey,
      );
      final result = await client.sendChat(
        model: settings.model,
        messages: _messages,
        maxTokens: settings.maxTokens,
        temperature: settings.temperature,
      );

      final reply = ChatMessage(role: 'assistant', content: result.reply);
      _messages.add(reply);

      final totalTokens = result.promptTokens + result.completionTokens;
      final isOpenRouter = settings.provider == AIProviderType.openRouter;
      final currency = isOpenRouter ? 'USD' : 'RUB';
      final pricePer1K = isOpenRouter ? settings.priceUsdPer1K : settings.priceRubPer1K;
      final cost = (totalTokens / 1000.0) * pricePer1K;

      await analytics.add(
        UsageRecord(
          timestamp: DateTime.now(),
          provider: settings.currentProviderTitle,
          model: result.model,
          promptTokens: result.promptTokens,
          completionTokens: result.completionTokens,
          currency: currency,
          cost: cost,
        ),
      );
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}


