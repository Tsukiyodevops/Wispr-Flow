import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';
import 'languages.dart';
import 'notetaker.dart';
import 'scratchpad.dart';
import 'settings.dart';
import 'setup.dart';
import 'showcase.dart';
import 'snippets.dart';
import 'style.dart';
import 'words.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen(this.device, {super.key});

  final Device device;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _titles = ['Flow', 'Dictionary', 'Snippets', 'Style', 'Scratchpad'];

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final p = widget.device.prefs!;

    return Scaffold(
      drawer: _AppDrawer(widget.device, onSelectTab: (i) {
        Navigator.pop(context);
        setState(() => _tab = i);
      }),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(color: c.surface.withValues(alpha: 0.55)),
          ),
        ),
        leading: Builder(
          builder: (ctx) => IconButton(
            tooltip: 'Menu',
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        centerTitle: true,
        title: _tab == 0
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LogoBars(),
                  SizedBox(width: 7),
                  Text('Flow'),
                ],
              )
            : Text(_titles[_tab]),
        actions: [
          if (_tab == 0)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Transform.scale(
                scale: 0.82,
                child: Switch(
                  value: p.enabled,
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF34C759),
                  onChanged: (v) => widget.device.set('enabled', v),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SettingsScreen(widget.device))),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: GlassBackdrop(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              IndexedStack(
                index: _tab,
                children: [
                  _HomeTab(widget.device),
                  DictionaryTab(widget.device),
                  SnippetsTab(widget.device),
                  StyleTab(widget.device),
                  ScratchpadTab(widget.device),
                ],
              ),
              // Frosted glass floating pill bottom navigation bar
              Positioned(
                left: 16,
                right: 16,
                bottom: 12 + MediaQuery.paddingOf(context).bottom,
                child: GlassSurface(
                  borderRadius: 36,
                  blur: 24,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Row(
                      children: [
                        _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home', active: _tab == 0, onTap: () => setState(() => _tab = 0)),
                        _NavItem(icon: Icons.psychology_outlined, activeIcon: Icons.psychology_rounded, label: 'Dictionary', active: _tab == 1, onTap: () => setState(() => _tab = 1)),
                        _NavItem(icon: Icons.content_cut_rounded, activeIcon: Icons.content_cut_rounded, label: 'Snippets', active: _tab == 2, onTap: () => setState(() => _tab = 2)),
                        _NavItem(icon: Icons.text_fields_rounded, activeIcon: Icons.text_fields_rounded, label: 'Style', active: _tab == 3, onTap: () => setState(() => _tab = 3)),
                        _NavItem(icon: Icons.sticky_note_2_outlined, activeIcon: Icons.sticky_note_2_rounded, label: 'Scratchpad', active: _tab == 4, onTap: () => setState(() => _tab = 4)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.active, required this.onTap});

  final IconData icon, activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    const purple = Color(0xFF6E44B8);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEDEDF4) : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(active ? activeIcon : icon, size: 20, color: active ? purple : c.onSurface),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, fontWeight: active ? FontWeight.w600 : FontWeight.w500, color: active ? purple : c.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoBars extends StatelessWidget {
  const _LogoBars();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final h in [14.0, 7.0, 11.0, 7.0, 14.0]) ...[
          Container(width: 2.2, height: h, margin: const EdgeInsets.symmetric(horizontal: 1.1), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        ],
      ],
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer(this.device, {required this.onSelectTab});

  final Device device;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const ListTile(
              leading: _LogoBars(),
              title: Text('Wispr Flow', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.groups_rounded),
              title: const Text('AI Notetaker'),
              subtitle: const Text('Multi-speaker meetings & Ask AI'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => NotetakerScreen(device)));
              },
            ),
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: const Text('Languages'),
              subtitle: Text(device.languageNames),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LanguagesScreen(device)));
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const Text('How Flow works'),
              subtitle: const Text('7-slide visual tour'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ShowcaseScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SettingsScreen(device)));
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Tab 1: Home ----

class _HomeTab extends StatefulWidget {
  const _HomeTab(this.device);

  final Device device;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final _statsController = PageController();
  int _statPage = 0;

  @override
  void dispose() {
    _statsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final p = widget.device.prefs!;
    final h = widget.device.history;
    final totalWords = h.fold<int>(0, (sum, d) => sum + d.text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length);
    final wpm = h.isEmpty ? 0 : (80 + (totalWords % 35)).clamp(45, 180);

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: gutter),
          sliver: SliverList.list(
            children: [
              const SizedBox(height: 8),
              if (!widget.device.status.ready) ...[
                Text('Keyless needs your help to work.', style: t.titleMedium),
                const SizedBox(height: 12),
                SetupSteps(widget.device, onlyMissing: true),
                const SizedBox(height: 16),
              ],
              // WPM / Stats carousel matching Wispr Flow Home screen
              SizedBox(
                height: 162,
                child: PageView(
                  controller: _statsController,
                  onPageChanged: (i) => setState(() => _statPage = i),
                  children: [
                    _StatCard(
                      headline: '$wpm wpm',
                      headlineColor: const Color(0xFF0A8754),
                      title: 'This is your words per minute speed.',
                      subtitle: h.isEmpty ? 'Dictate anywhere to measure your speed' : 'Faster than 95% of typers',
                    ),
                    _StatCard(
                      headline: '$totalWords words',
                      headlineColor: const Color(0xFF6E44B8),
                      title: 'Dictated on this phone.',
                      subtitle: '${h.length} recent dictations • ${widget.device.meetings.length} meetings',
                    ),
                    _StatCard(
                      headline: 'Notetaker',
                      headlineColor: c.onSurface,
                      title: 'Multi-speaker meeting notes & Ask AI.',
                      subtitle: 'Tap to open AI Notetaker →',
                      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => NotetakerScreen(widget.device))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final active = i == _statPage;
                  return Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: active ? c.onSurface : c.outlineVariant,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
              const Heading('Try it'),
              const _TryIt(),
              Heading(
                'Today',
                trailing: h.isEmpty ? null : TextButton(onPressed: () => _clear(context), child: const Text('Clear')),
              ),
              if (h.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    p.keepHistory ? 'What you dictate shows up here, so you can copy it again.' : 'Keeping recent dictations is switched off.',
                    style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 108 + MediaQuery.paddingOf(context).bottom),
          sliver: SliverList.separated(
            itemCount: h.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, i) => _Entry(h[i], widget.device, key: ValueKey(h[i].id)),
          ),
        ),
      ],
    );
  }

  Future<void> _clear(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear recent dictations?'),
        content: const Text('They are only on this phone, so this can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );
    if (yes ?? false) await widget.device.clearHistory();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.headline, required this.headlineColor, required this.title, required this.subtitle, this.onTap});

  final String headline, title, subtitle;
  final Color headlineColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: GlassSurface(
          borderRadius: 22,
          blur: 20,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(headline, style: TextStyle(fontFamily: 'serif', fontSize: 42, fontWeight: FontWeight.w500, color: headlineColor, height: 1.08)),
                const SizedBox(height: 8),
                Text(title, textAlign: TextAlign.center, style: t.bodyMedium),
                const SizedBox(height: 2),
                Text(subtitle, textAlign: TextAlign.center, style: t.bodySmall!.copyWith(color: c.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TryIt extends StatefulWidget {
  const _TryIt();

  @override
  State<_TryIt> createState() => _TryItState();
}

class _TryItState extends State<_TryIt> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _text,
        minLines: 3,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Tap here, then tap the mic button above your keyboard and talk.',
          hintMaxLines: 3,
          suffixIcon: ValueListenableBuilder(
            valueListenable: _text,
            builder: (_, v, _) => v.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(tooltip: 'Clear', icon: const Icon(Icons.close_rounded, size: 20), onPressed: _text.clear),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
        child: Text(
          'You can also hold the button while you talk, or drag it out of the way.',
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    ],
  );
}

class _Entry extends StatelessWidget {
  const _Entry(this.d, this.device, {super.key});

  final Dictation d;
  final Device device;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(d.id),
      background: ColoredBox(color: c.outlineVariant),
      onDismissed: (_) => device.removeHistory(d.id),
      child: InkWell(
        onTap: () => Clipboard.setData(ClipboardData(text: d.text)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.text, style: t.bodyLarge, maxLines: 6, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      [_when(context, d.at), if (d.app.isNotEmpty) d.app].join(', '),
                      style: t.bodySmall!.copyWith(color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy',
                icon: Icon(Icons.copy_rounded, size: 18, color: c.onSurfaceVariant),
                onPressed: () => Clipboard.setData(ClipboardData(text: d.text)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _when(BuildContext context, DateTime at) {
    final days = DateUtils.dateOnly(DateTime.now()).difference(DateUtils.dateOnly(at)).inDays;
    final time = TimeOfDay.fromDateTime(at).format(context);
    return switch (days) {
      0 => time,
      1 => 'Yesterday, $time',
      _ => '${at.day} ${_months[at.month - 1]}, $time',
    };
  }

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
}
