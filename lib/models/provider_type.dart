enum AIProviderType {
  openRouter,
  vseGPT,
}

extension AIProviderTypeX on AIProviderType {
  String get title => switch (this) {
        AIProviderType.openRouter => 'OpenRouter',
        AIProviderType.vseGPT => 'VseGPT',
      };
}


