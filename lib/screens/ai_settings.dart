import 'package:material_ui/material_ui.dart';

import '../ai_client.dart';
import '../device.dart';
import '../theme.dart';

/// Lets the user choose any AI provider (Claude, ChatGPT, Gemini, Groq, OpenRouter, Mistral, Custom)
/// and enter their own API key.
class AiSettingsScreen extends StatefulWidget {
  const AiSettingsScreen(this.device, {super.key});

  final Device device;

  @override
  State<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends State<AiSettingsScreen> {
  late String _provider;
  late final TextEditingController _key;
  late final TextEditingController _model;
  late final TextEditingController _baseUrl;
  bool _obscure = true;
  bool _testing = false;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    final p = widget.device.prefs!;
    _provider = p.aiProvider;
    final info = aiProviderById(_provider);
    _key = TextEditingController(text: p.aiApiKey);
    _model = TextEditingController(text: p.aiModel.isEmpty ? info.defaultModel : p.aiModel);
    _baseUrl = TextEditingController(text: p.aiBaseUrl.isEmpty ? info.baseUrl : p.aiBaseUrl);
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    _baseUrl.dispose();
    super.dispose();
  }

  void _selectProvider(String id) {
    final info = aiProviderById(id);
    setState(() {
      _provider = id;
      _model.text = info.defaultModel;
      _baseUrl.text = info.baseUrl;
      _statusMsg = null;
    });
  }

  Future<void> _save({bool test = false}) async {
    await widget.device.set('aiProvider', _provider);
    await widget.device.set('aiApiKey', _key.text.trim());
    await widget.device.set('aiModel', _model.text.trim());
    await widget.device.set('aiBaseUrl', _baseUrl.text.trim());
    if (!test || _provider == 'offline') {
      if (mounted) setState(() => _statusMsg = 'Saved.');
      return;
    }
    setState(() {
      _testing = true;
      _statusMsg = null;
    });
    try {
      final reply = await AiClient.ask(
        widget.device.prefs!,
        system: 'Reply in 3 words.',
        prompt: 'Say connection OK.',
      );
      if (mounted) setState(() => _statusMsg = 'Connected: $reply');
    } catch (e) {
      if (mounted) setState(() => _statusMsg = 'Error: $e');
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final info = aiProviderById(_provider);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Provider & API Key')),
      body: GlassBackdrop(
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 32 + MediaQuery.paddingOf(context).bottom),
          children: [
            Text(
              'Choose an AI provider and enter your own API key for Ask AI, summaries, and action items. Keys stay only on this phone.',
              style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
            ),
            const Heading('Provider'),
            Panel(
              children: [
                for (final p in aiProviders)
                  RadioListTile<String>(
                    value: p.id,
                    groupValue: _provider,
                    onChanged: (v) {
                      if (v != null) _selectProvider(v);
                    },
                    title: Text(p.name, style: t.titleMedium),
                    subtitle: Text(
                      p.id == 'offline' ? p.hint : 'Default model: ${p.defaultModel}',
                      style: t.bodySmall!.copyWith(color: c.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
            if (_provider != 'offline') ...[
              const Heading('API Credentials'),
              TextField(
                controller: _key,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: '${info.name} API Key',
                  hintText: info.hint,
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _model,
                decoration: const InputDecoration(
                  labelText: 'Model',
                  hintText: 'Model name',
                ),
              ),
              if (_provider == 'custom') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _baseUrl,
                  decoration: const InputDecoration(
                    labelText: 'Base URL (OpenAI-compatible)',
                    hintText: 'https://api.deepseek.com/v1',
                  ),
                ),
              ],
            ],
            const SizedBox(height: 18),
            if (_statusMsg != null) ...[
              Text(_statusMsg!, style: t.bodyMedium!.copyWith(color: _statusMsg!.startsWith('Error') ? c.error : c.secondary)),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _testing ? null : () => _save(test: false),
                    child: const Text('Save'),
                  ),
                ),
                if (_provider != 'offline') ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: _testing ? null : () => _save(test: true),
                      child: Text(_testing ? 'Testing…' : 'Test & Save'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
