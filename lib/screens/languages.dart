import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';

/// Choosing languages. One that is not on the phone yet is downloaded, together with the others in its pack.
class LanguagesScreen extends StatefulWidget {
  const LanguagesScreen(this.device, {super.key});

  final Device device;

  @override
  State<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends State<LanguagesScreen> {
  String _find = '';

  Device get device => widget.device;

  void _toggle(Pack p, Language l, bool on) {
    final chosen = device.prefs!.languages;
    final next = on ? [...chosen, l.code] : ([...chosen]..remove(l.code));
    if (next.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Keep at least one language.')));
      return;
    }
    device.set('languages', next);
    if (on && !p.installed) device.download(p);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Languages')),
      body: ListenableBuilder(
        listenable: device,
        builder: (context, _) {
          final chosen = device.prefs!.languages;
          final rows = [
            for (final p in device.packs)
              for (final l in p.languages)
                if ('${l.name} ${l.native}'.toLowerCase().contains(_find.toLowerCase())) (p, l),
          ]..sort((a, b) => a.$2.name.compareTo(b.$2.name));
          final mine = [for (final r in rows) if (chosen.contains(r.$2.code)) r];
          final rest = [for (final r in rows) if (!chosen.contains(r.$2.code)) r];
          final spare = [for (final p in device.packs) if (p.installed && !p.bundled && !p.languages.any((l) => chosen.contains(l.code))) p];
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(gutter, 4, gutter, 0),
                sliver: SliverList.list(
                  children: [
                    Text(
                      chosen.length > 1
                          ? 'Keyless listens for a moment and works out which of these you are speaking. Fewer languages means fewer wrong guesses.'
                          : 'Choose what you speak. With more than one, Keyless works out which it hears.',
                      style: t.bodyLarge!.copyWith(color: c.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (v) => setState(() => _find = v),
                      autocorrect: false,
                      decoration: const InputDecoration(hintText: 'Find a language', prefixIcon: Icon(Icons.search_rounded)),
                    ),
                    if (mine.isNotEmpty) ...[
                      const Heading('Yours'),
                      Panel(children: [for (final (p, l) in mine) _row(p, l, true)]),
                    ],
                    if (rest.isNotEmpty) const Heading('All languages'),
                    if (rows.isEmpty) Padding(padding: const EdgeInsets.only(top: 24), child: Text('No language called "$_find".', style: t.bodyLarge)),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: gutter),
                sliver: SliverList.separated(
                  itemCount: rest.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) => _row(rest[i].$1, rest[i].$2, false),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 32 + MediaQuery.paddingOf(context).bottom),
                sliver: SliverList.list(
                  children: [
                    if (spare.isNotEmpty && _find.isEmpty) ...[
                      const Heading('Downloaded but not used'),
                      Panel(
                        children: [
                          for (final p in spare)
                            ListTile(
                              contentPadding: const EdgeInsets.only(left: 16, right: 4),
                              title: Text(p.languages.map((l) => l.name).join(', '), style: t.bodyLarge),
                              subtitle: Text(_size(p.bytes)),
                              trailing: IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => device.removePack(p),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(Pack p, Language l, bool on) {
    final t = Theme.of(context).textTheme;
    final got = p.got;
    final state = switch (p) {
      Pack(got: final g?) => 'Downloading, ${(100 * g / p.bytes).floor()}%',
      Pack(installed: true) => null,
      _ when on => 'Not on this phone yet',
      _ => _size(p.bytes),
    };
    final about = [if (l.native != l.name) l.native, ?state].join('  ·  ');
    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          CheckboxListTile(
            contentPadding: EdgeInsets.fromLTRB(on ? 16 : 4, 2, on ? 12 : 0, 2),
            title: Text(l.name, style: t.titleMedium),
            subtitle: about.isEmpty ? null : Text(about),
            value: on,
            onChanged: (v) => _toggle(p, l, v!),
          ),
          if (on && got != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(child: LinearProgressIndicator(value: got / p.bytes, borderRadius: BorderRadius.circular(4))),
                  TextButton(onPressed: () => device.stopDownload(p), child: const Text('Stop')),
                ],
              ),
            )
          else if (on && !p.installed)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: FilledButton(onPressed: () => device.download(p), child: Text('Download ${_size(p.bytes)}')),
              ),
            ),
        ],
      ),
    );
  }

  static String _size(int bytes) => '${(bytes / 1e6).round()} MB';
}
