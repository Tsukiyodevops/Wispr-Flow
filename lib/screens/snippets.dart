import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';

/// Voice shortcuts: say a short trigger phrase, insert the full expansion.
class SnippetsTab extends StatelessWidget {
  const SnippetsTab(this.device, {super.key});

  final Device device;

  void _openAdd(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AddSnippetSheet(device),
    );
  }

  Future<void> _remove(int index) async {
    final list = List.of(device.prefs!.snippets)..removeAt(index);
    await device.set('snippets', [for (final s in list) s.toMap()]);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final snippets = device.prefs!.snippets;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(gutter, 12, gutter, 110),
          children: [
            Text('Your snippets (${snippets.length})', style: t.titleMedium!.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: 12),
            if (snippets.isEmpty)
              Panel(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('No snippets yet', style: t.titleMedium),
                        const SizedBox(height: 6),
                        Text(
                          'Create voice shortcuts like "my email address" or "meeting link" to insert full text automatically.',
                          style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              Panel(
                children: [
                  for (final (i, s) in snippets.indexed)
                    ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      title: Text('${s.trigger} → ${s.expansion}', style: t.bodyLarge),
                      trailing: IconButton(
                        tooltip: 'Remove snippet',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => _remove(i),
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

class _AddSnippetSheet extends StatefulWidget {
  const _AddSnippetSheet(this.device);
  final Device device;

  @override
  State<_AddSnippetSheet> createState() => _AddSnippetSheetState();
}

class _AddSnippetSheetState extends State<_AddSnippetSheet> {
  final _trigger = TextEditingController();
  final _expansion = TextEditingController();

  @override
  void dispose() {
    _trigger.dispose();
    _expansion.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final trig = _trigger.text.trim();
    final exp = _expansion.text.trim();
    if (trig.isEmpty || exp.isEmpty) return;
    final list = [...widget.device.prefs!.snippets, Snippet(trigger: trig, expansion: exp)];
    await widget.device.set('snippets', [for (final s in list) s.toMap()]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              const Spacer(),
              Text('Add snippet', style: t.titleMedium),
              const Spacer(),
              TextButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
          const SizedBox(height: 12),
          Text('Snippet', style: t.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _trigger,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Enter snippet text...'),
          ),
          const SizedBox(height: 14),
          Text('Expansion', style: t.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _expansion,
            minLines: 4,
            maxLines: 6,
            decoration: const InputDecoration(hintText: 'Text to insert when you speak the snippet...'),
          ),
        ],
      ),
    );
  }
}
