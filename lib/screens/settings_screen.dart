import 'package:flutter/material.dart';
import 'package:my_first_app/models/provider_type.dart';
import 'package:my_first_app/providers/app_settings_provider.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettingsProvider>(
      builder: (context, s, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Провайдер', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                ChoiceChip(
                  label: const Text('OpenRouter'),
                  selected: s.provider == AIProviderType.openRouter,
                  onSelected: (_) => s.setProviderType(AIProviderType.openRouter),
                ),
                ChoiceChip(
                  label: const Text('VseGPT'),
                  selected: s.provider == AIProviderType.vseGPT,
                  onSelected: (_) => s.setProviderType(AIProviderType.vseGPT),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Базовый URL: ', style: Theme.of(context).textTheme.bodyMedium),
                Expanded(
                  child: Text(
                    s.currentBaseUrl,
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('API ключи', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'OpenRouter API Key',
                hintText: 'sk-or-v1-...'
              ),
              initialValue: s.openRouterKey,
              onChanged: s.setOpenRouterKey,
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'VseGPT API Key',
                hintText: 'sk-...'
              ),
              initialValue: s.vseGptKey,
              onChanged: s.setVseGptKey,
              obscureText: true,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Модель', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(width: 8),
                if (s.isLoadingModels)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  IconButton(
                    tooltip: 'Обновить список моделей',
                    icon: const Icon(Icons.refresh),
                    onPressed: s.isLoadingModels ? null : s.refreshModels,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (s.modelsError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(s.modelsError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            Autocomplete<String>(
              initialValue: TextEditingValue(text: s.model),
              optionsBuilder: (TextEditingValue tev) {
                final q = tev.text.trim().toLowerCase();
                final list = s.models;
                if (q.isEmpty) return list;
                return list.where((m) => m.toLowerCase().contains(q));
              },
              displayStringForOption: (opt) => opt,
              onSelected: (sel) => s.setModel(sel),
              fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    hintText: 'Введите часть названия или выберите из списка',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => s.setModel(textEditingController.text.trim()),
                );
              },
              optionsViewBuilder: (context, onSelected, options) {
                final opts = options.toList();
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280, minWidth: 300),
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: opts.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final opt = opts[index];
                          return ListTile(
                            title: Text(opt),
                            onTap: () => onSelected(opt),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Text('Параметры генерации', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('max_tokens: ${s.maxTokens}'),
                      Slider(
                        min: 16,
                        max: 4096,
                        divisions: 255,
                        value: s.maxTokens.toDouble(),
                        label: s.maxTokens.toString(),
                        onChanged: (v) => s.setMaxTokens(v.round()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('temperature: ${s.temperature.toStringAsFixed(2)}'),
                      Slider(
                        min: 0,
                        max: 2,
                        divisions: 200,
                        value: s.temperature,
                        onChanged: (v) => s.setTemperature(v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Цены за 1000 токенов', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(prefixText: '\$ ', labelText: 'USD (OpenRouter)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    initialValue: s.priceUsdPer1K.toString(),
                    onChanged: (v) {
                      final n = double.tryParse(v.replaceAll(',', '.'));
                      if (n != null) s.setPriceUsdPer1K(n);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(prefixText: '₽ ', labelText: 'RUB (VseGPT)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    initialValue: s.priceRubPer1K.toString(),
                    onChanged: (v) {
                      final n = double.tryParse(v.replaceAll(',', '.'));
                      if (n != null) s.setPriceRubPer1K(n);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Настройки сохранены')),
              ),
              icon: const Icon(Icons.save_outlined),
              label: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }
}


