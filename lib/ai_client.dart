import 'dart:convert';
import 'dart:io';

import 'device.dart';

class AiProviderInfo {
  const AiProviderInfo({
    required this.id,
    required this.name,
    required this.defaultModel,
    required this.baseUrl,
    required this.hint,
  });

  final String id, name, defaultModel, baseUrl, hint;
}

const aiProviders = <AiProviderInfo>[
  AiProviderInfo(
    id: 'offline',
    name: 'On-Device (Offline)',
    defaultModel: 'built-in',
    baseUrl: '',
    hint: 'Private, works without internet or API key',
  ),
  AiProviderInfo(
    id: 'gemini',
    name: 'Google Gemini',
    defaultModel: 'gemini-2.5-flash',
    baseUrl: 'https://generativelanguage.googleapis.com',
    hint: 'AIza...',
  ),
  AiProviderInfo(
    id: 'openai',
    name: 'ChatGPT (OpenAI)',
    defaultModel: 'gpt-4o-mini',
    baseUrl: 'https://api.openai.com/v1',
    hint: 'sk-...',
  ),
  AiProviderInfo(
    id: 'claude',
    name: 'Claude (Anthropic)',
    defaultModel: 'claude-3-5-haiku-latest',
    baseUrl: 'https://api.anthropic.com/v1',
    hint: 'sk-ant-...',
  ),
  AiProviderInfo(
    id: 'groq',
    name: 'Groq',
    defaultModel: 'llama-3.3-70b-versatile',
    baseUrl: 'https://api.groq.com/openai/v1',
    hint: 'gsk_...',
  ),
  AiProviderInfo(
    id: 'openrouter',
    name: 'OpenRouter',
    defaultModel: 'openai/gpt-4o-mini',
    baseUrl: 'https://openrouter.ai/api/v1',
    hint: 'sk-or-...',
  ),
  AiProviderInfo(
    id: 'mistral',
    name: 'Mistral AI',
    defaultModel: 'mistral-small-latest',
    baseUrl: 'https://api.mistral.ai/v1',
    hint: 'API key',
  ),
  AiProviderInfo(
    id: 'custom',
    name: 'Custom (OpenAI-compatible)',
    defaultModel: 'gpt-4o-mini',
    baseUrl: 'https://api.deepseek.com/v1',
    hint: 'Bearer token / API key',
  ),
];

AiProviderInfo aiProviderById(String id) =>
    aiProviders.firstWhere((p) => p.id == id, orElse: () => aiProviders.first);

/// Zero-dependency HTTP client supporting Gemini, Claude, ChatGPT/OpenAI, Groq, OpenRouter, Mistral, and Custom endpoints.
class AiClient {
  static bool isConfigured(Prefs? p) =>
      p != null && p.aiProvider != 'offline' && p.aiApiKey.trim().isNotEmpty;

  static Future<String> ask(Prefs p, {required String system, required String prompt}) async {
    final info = aiProviderById(p.aiProvider);
    final key = p.aiApiKey.trim();
    if (info.id == 'offline' || key.isEmpty) {
      throw StateError('No cloud AI provider configured.');
    }
    final model = p.aiModel.trim().isEmpty ? info.defaultModel : p.aiModel.trim();
    final base = (p.aiBaseUrl.trim().isEmpty ? info.baseUrl : p.aiBaseUrl.trim()).replaceAll(RegExp(r'/+$'), '');

    if (info.id == 'gemini') {
      return _callGemini(base: base, model: model, key: key, system: system, prompt: prompt);
    }
    if (info.id == 'claude') {
      return _callClaude(base: base, model: model, key: key, system: system, prompt: prompt);
    }
    return _callOpenAiCompatible(base: base, model: model, key: key, system: system, prompt: prompt);
  }

  static Future<String> _callGemini({
    required String base,
    required String model,
    required String key,
    required String system,
    required String prompt,
  }) async {
    final url = Uri.parse('$base/v1beta/models/$model:generateContent?key=${Uri.encodeQueryComponent(key)}');
    final json = await _postJson(url, headers: {}, body: {
      'systemInstruction': {
        'parts': [{'text': system}],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [{'text': prompt}],
        },
      ],
    });
    final candidates = json['candidates'] as List?;
    final parts = (candidates?.firstOrNull as Map?)?['content']?['parts'] as List?;
    final text = (parts?.firstOrNull as Map?)?['text'] as String?;
    if (text == null || text.isEmpty) throw StateError('Empty Gemini response');
    return text.trim();
  }

  static Future<String> _callClaude({
    required String base,
    required String model,
    required String key,
    required String system,
    required String prompt,
  }) async {
    final url = Uri.parse('$base/messages');
    final json = await _postJson(
      url,
      headers: {
        'x-api-key': key,
        'anthropic-version': '2023-06-01',
      },
      body: {
        'model': model,
        'max_tokens': 1024,
        'system': system,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
      },
    );
    final content = json['content'] as List?;
    final text = (content?.firstOrNull as Map?)?['text'] as String?;
    if (text == null || text.isEmpty) throw StateError('Empty Claude response');
    return text.trim();
  }

  static Future<String> _callOpenAiCompatible({
    required String base,
    required String model,
    required String key,
    required String system,
    required String prompt,
  }) async {
    final url = Uri.parse('$base/chat/completions');
    final json = await _postJson(
      url,
      headers: {'Authorization': 'Bearer $key'},
      body: {
        'model': model,
        'messages': [
          {'role': 'system', 'content': system},
          {'role': 'user', 'content': prompt},
        ],
      },
    );
    final choices = json['choices'] as List?;
    final text = (choices?.firstOrNull as Map?)?['message']?['content'] as String?;
    if (text == null || text.isEmpty) throw StateError('Empty AI response');
    return text.trim();
  }

  static Future<Map<String, dynamic>> _postJson(
    Uri url, {
    required Map<String, String> headers,
    required Map<String, Object?> body,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.postUrl(url);
      req.headers.contentType = ContentType.json;
      headers.forEach(req.headers.set);
      req.write(jsonEncode(body));
      final resp = await req.close().timeout(const Duration(seconds: 30));
      final raw = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        final msg = (decoded['error'] is Map ? decoded['error']['message'] : decoded['error'])?.toString() ?? 'HTTP ${resp.statusCode}';
        throw StateError(msg);
      }
      return decoded;
    } finally {
      client.close(force: true);
    }
  }
}
