import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';

/// Wispr Flow-style Dictionary tab matching the design library screen.
class DictionaryTab extends StatelessWidget {
  const DictionaryTab(this.device, {super.key});

  final Device device;

  void _openAdd(BuildContext context) {
    final ctrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add to dictionary', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              autofocus: true,
              maxLength: 40,
              decoration: const InputDecoration(hintText: 'Name, jargon, or phrase', counterText: ''),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final w = ctrl.text.trim().replaceAll(RegExp(r'\s+'), ' ');
                final words = device.prefs!.words;
                if (w.isNotEmpty && !words.contains(w) && words.length < 64) {
                  device.set('words', [w, ...words]);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Save word'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final words = device.prefs!.words;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(gutter, 10, gutter, 110),
          children: [
            GlassSurface(
              borderRadius: 22,
              blur: 20,
              tint: const Color(0xFFFAF9E6).withValues(alpha: 0.78),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                child: Column(
                  children: [
                    const Text(
                      'Flow speaks the way\nyou speak',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'serif', fontSize: 28, height: 1.12, color: Color(0xFF17181C)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Flow learns your unique words — personal terms, company jargon, industry lingo.',
                      textAlign: TextAlign.center,
                      style: t.bodyMedium!.copyWith(color: const Color(0xFF45464C)),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF282730), foregroundColor: Colors.white),
                        onPressed: () => _openAdd(context),
                        child: const Text('Add new word'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Your words (${words.length})', style: t.titleMedium!.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: 10),
            if (words.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text('No custom words yet.', style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant)),
              )
            else
              Panel(
                children: [
                  for (final w in words)
                    ListTile(
                      contentPadding: const EdgeInsets.only(left: 16, right: 6),
                      title: Text(w, style: t.bodyLarge),
                      trailing: IconButton(
                        tooltip: 'Remove $w',
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => device.set('words', [...words]..remove(w)),
                      ),
                    ),
                ],
              ),
          ],
        ),
        Positioned(
          right: gutter,
          bottom: 92,
          child: FloatingActionButton(
            backgroundColor: const Color(0xFF282730),
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            onPressed: () => _openAdd(context),
            child: const Icon(Icons.add_rounded, size: 28),
          ),
        ),
      ],
    );
  }
}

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
