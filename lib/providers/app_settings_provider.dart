import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:my_first_app/api/openrouter_client.dart';
import 'package:my_first_app/models/provider_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider extends ChangeNotifier {
  AIProviderType _provider = AIProviderType.openRouter;
  String _openRouterKey = '';
  String _vseGptKey = '';
  String _model = 'openrouter/auto';
  double _priceUsdPer1K = 0.50;
  double _priceRubPer1K = 20.0;
  int _maxTokens = 512;
  double _temperature = 0.7;

  // Модели (динамически подгружаемые)
  final List<String> _fetchedModels = <String>[];
  bool _loadingModels = false;
  String? _modelsError;

  AIProviderType get provider => _provider;
  String get openRouterKey => _openRouterKey;
  String get vseGptKey => _vseGptKey;
  String get model => _model;
  double get priceUsdPer1K => _priceUsdPer1K;
  double get priceRubPer1K => _priceRubPer1K;
  int get maxTokens => _maxTokens;
  double get temperature => _temperature;
  List<String> get availableModels =>
      _provider == AIProviderType.openRouter ? _openRouterModels : _vseGptModels;
  List<String> get models => _fetchedModels.isNotEmpty ? _fetchedModels : availableModels;
  bool get isLoadingModels => _loadingModels;
  String? get modelsError => _modelsError;

  String get currentBaseUrl => switch (_provider) {
        AIProviderType.openRouter => 'https://openrouter.ai/api/v1',
        AIProviderType.vseGPT => 'https://api.vsetgpt.ru/v1',
      };

  String get currentProviderTitle => _provider.title;

  String get currentApiKey => switch (_provider) {
        AIProviderType.openRouter => _openRouterKey,
        AIProviderType.vseGPT => _vseGptKey,
      };

  static const List<String> _openRouterModels = <String>[
    'openrouter/auto',
    'openai/gpt-4o-mini',
    'openai/gpt-4o',
    'anthropic/claude-3.5-sonnet',
    'anthropic/claude-3.5-haiku',
    'google/gemini-1.5-pro',
    'google/gemini-1.5-flash',
    'mistralai/mixtral-8x7b-instruct',
  ];

  static const List<String> _vseGptModels = <String>[
    'yandexgpt/latest',
    'gigachat/latest',
    'sber/ru-gpt',
  ];

  Future<void> refreshModels() async {
    if (currentApiKey.isEmpty) {
      _fetchedModels.clear();
      _modelsError = 'Укажите API ключ';
      notifyListeners();
      return;
    }
    _loadingModels = true;
    _modelsError = null;
    notifyListeners();
    try {
      final client = OpenRouterClient(baseUrl: currentBaseUrl, apiKey: currentApiKey);
      final list = await client.listModels();
      _fetchedModels
        ..clear()
        ..addAll(list);
    } catch (e) {
      _fetchedModels.clear();
      _modelsError = e.toString();
    } finally {
      _loadingModels = false;
      notifyListeners();
    }
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final envKey = dotenv.env['OPENROUTER_API_KEY'];

    _provider = AIProviderType.values[prefs.getInt('provider') ?? _provider.index];
    _openRouterKey = prefs.getString('openrouter_key') ?? envKey ?? _openRouterKey;
    _vseGptKey = prefs.getString('vsegpt_key') ?? _vseGptKey;
    _model = prefs.getString('model') ?? _model;
    _priceUsdPer1K = prefs.getDouble('price_usd_per_1k') ?? _priceUsdPer1K;
    _priceRubPer1K = prefs.getDouble('price_rub_per_1k') ?? _priceRubPer1K;
    _maxTokens = prefs.getInt('max_tokens') ?? _maxTokens;
    _temperature = prefs.getDouble('temperature') ?? _temperature;
    notifyListeners();
    // Подгрузим модели при старте
    await refreshModels();
  }

  Future<void> setProviderType(AIProviderType type) async {
    _provider = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('provider', _provider.index);
    notifyListeners();
    await refreshModels();
  }

  Future<void> setOpenRouterKey(String key) async {
    _openRouterKey = key.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('openrouter_key', _openRouterKey);
    notifyListeners();
    if (_provider == AIProviderType.openRouter) {
      await refreshModels();
    }
  }

  Future<void> setVseGptKey(String key) async {
    _vseGptKey = key.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('vsegpt_key', _vseGptKey);
    notifyListeners();
    if (_provider == AIProviderType.vseGPT) {
      await refreshModels();
    }
  }

  Future<void> setModel(String value) async {
    _model = value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('model', _model);
    notifyListeners();
  }

  Future<void> setPriceUsdPer1K(double value) async {
    _priceUsdPer1K = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('price_usd_per_1k', _priceUsdPer1K);
    notifyListeners();
  }

  Future<void> setPriceRubPer1K(double value) async {
    _priceRubPer1K = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('price_rub_per_1k', _priceRubPer1K);
    notifyListeners();
  }

  Future<void> setMaxTokens(int value) async {
    _maxTokens = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('max_tokens', _maxTokens);
    notifyListeners();
  }

  Future<void> setTemperature(double value) async {
    _temperature = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('temperature', _temperature);
    notifyListeners();
  }
}


