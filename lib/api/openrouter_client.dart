import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:my_first_app/models/message.dart';

class ChatCompletionResult {
  ChatCompletionResult({
    required this.model,
    required this.reply,
    required this.promptTokens,
    required this.completionTokens,
  });

  final String model;
  final String reply;
  final int promptTokens;
  final int completionTokens;
}

class OpenRouterClient {
  OpenRouterClient({required String baseUrl, required String apiKey})
      : _baseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl,
        _apiKey = apiKey;

  final String _baseUrl;
  final String _apiKey;

  Future<ChatCompletionResult> sendChat({
    required String model,
    required List<ChatMessage> messages,
    int? maxTokens,
    double? temperature,
  }) async {
    final uri = Uri.parse('$_baseUrl/chat/completions');
    final body = <String, dynamic>{
      'model': model,
      'messages': messages.map((m) => m.toJson()).toList(),
      if (maxTokens != null) 'max_tokens': maxTokens,
      if (temperature != null) 'temperature': temperature,
    };

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };

    final resp = await http
        .post(uri, headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 60));
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('API error: ${resp.statusCode} ${resp.body}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>?;
    final message = (choices != null && choices.isNotEmpty)
        ? (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>?
        : null;
    final content = message?['content'] as String? ?? '';
    final usage = data['usage'] as Map<String, dynamic>?;
    final promptTokens = (usage?['prompt_tokens'] as num?)?.toInt() ?? 0;
    final completionTokens = (usage?['completion_tokens'] as num?)?.toInt() ?? 0;
    final usedModel = (data['model'] as String?) ?? model;

    return ChatCompletionResult(
      model: usedModel,
      reply: content,
      promptTokens: promptTokens,
      completionTokens: completionTokens,
    );
  }

  Future<List<String>> listModels() async {
    final uri = Uri.parse('$_baseUrl/models');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };
    final resp = await http.get(uri, headers: headers);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Models error: ${resp.statusCode} ${resp.body}');
    }
    final data = jsonDecode(resp.body);
    final List<String> out = <String>[];
    if (data is Map<String, dynamic>) {
      final list = data['data'];
      if (list is List) {
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final String? id = (item['id'] ?? item['name'] ?? item['model']) as String?;
            if (id != null && id.trim().isNotEmpty) out.add(id.trim());
          } else if (item is String) {
            out.add(item);
          }
        }
      }
    }
    out.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return out.toSet().toList();
  }
}


