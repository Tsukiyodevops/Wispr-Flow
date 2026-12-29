import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';

/// Names and terms the recogniser should lean towards.
class WordsScreen extends StatefulWidget {
  const WordsScreen(this.device, {super.key});

  final Device device;

  @override
  State<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends State<WordsScreen> {
  static const _max = 64;
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add(List<String> words) {
    final w = _text.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (w.isEmpty || words.length >= _max) return;
    if (!words.contains(w)) widget.device.set('words', [w, ...words]);
    _text.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Your words')),
      body: ListenableBuilder(
        listenable: widget.device,
        builder: (context, _) {
          final words = widget.device.prefs!.words;
          return ListView(
            padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 32 + MediaQuery.paddingOf(context).bottom),
            children: [
              Text(
                'Add names and unusual words, spelled the way you want them. Keyless will recognise them more often. Up to $_max.',
                style: t.bodyLarge!.copyWith(color: c.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _text,
                focusNode: _focus,
                maxLength: 40,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _add(words),
                decoration: InputDecoration(
                  hintText: 'A name or a word',
                  counterText: '',
                  suffixIcon: IconButton(tooltip: 'Add', icon: const Icon(Icons.add_rounded), onPressed: () => _add(words)),
                ),
              ),
              const SizedBox(height: 16),
              if (words.isNotEmpty)
                Panel(
                  children: [
                    for (final w in words)
                      ListTile(
                        contentPadding: const EdgeInsets.only(left: 16, right: 4),
                        title: Text(w, style: t.bodyLarge),
                        trailing: IconButton(
                          tooltip: 'Remove $w',
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => widget.device.set('words', [...words]..remove(w)),
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
