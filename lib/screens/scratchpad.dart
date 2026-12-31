import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';

/// Quick voice notes (Scratchpad) matching Wispr Flow's Scratchpad & Note Editor screens.
class ScratchpadTab extends StatelessWidget {
  const ScratchpadTab(this.device, {super.key});

  final Device device;

  void _openNote(BuildContext context, [ScratchNote? note]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => _NoteEditorScreen(device, note: note)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final notes = device.prefs!.notes;
    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 80),
          child: GlassSurface(
            borderRadius: 24,
            blur: 20,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.note_add_outlined, size: 46, color: c.onSurfaceVariant),
                  const SizedBox(height: 14),
                  Text(
                    'Capture quick thoughts\nwith your voice',
                    textAlign: TextAlign.center,
                    style: t.titleMedium,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF282730), foregroundColor: Colors.white),
                    onPressed: () => _openNote(context),
                    child: const Text('Create a note'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(gutter, 12, gutter, 110),
          children: [
            Text('Your notes (${notes.length})', style: t.titleMedium!.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: 12),
            Panel(
              children: [
                for (final n in notes)
                  ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                    title: Text(n.title, style: t.titleMedium),
                    subtitle: Text(
                      n.text.isEmpty ? 'Empty note' : n.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall!.copyWith(color: c.onSurfaceVariant),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _openNote(context, n),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          right: gutter,
          bottom: 92,
          child: FloatingActionButton(
            backgroundColor: const Color(0xFF6642A8),
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            onPressed: () => _openNote(context),
            child: const Icon(Icons.add_rounded, size: 28),
          ),
        ),
      ],
    );
  }
}

class _NoteEditorScreen extends StatefulWidget {
  const _NoteEditorScreen(this.device, {this.note});

  final Device device;
  final ScratchNote? note;

  @override
  State<_NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<_NoteEditorScreen> {
  late final int _id;
  late final TextEditingController _title;
  late final TextEditingController _body;
  bool _recording = false;
  String _live = '';
  StreamSubscription<Map<String, Object?>>? _sub;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    _id = widget.note?.id ?? now.millisecondsSinceEpoch;
    _title = TextEditingController(text: widget.note?.title ?? '${months[now.month - 1]} ${now.day}');
    _body = TextEditingController(text: widget.note?.text ?? '');
    _sub = widget.device.meetingEvents.listen((e) {
      if (!mounted) return;
      if (e['what'] == 'meetingPreview') {
        setState(() => _live = (e['value'] as String?) ?? '');
      } else if (e['what'] == 'meetingSegment') {
        final m = e['value'] as Map<Object?, Object?>?;
        final text = (m?['text'] as String?) ?? '';
        if (text.isNotEmpty) {
          final sep = _body.text.isEmpty || _body.text.endsWith('\n') ? '' : ' ';
          setState(() {
            _body.text = '${_body.text}$sep$text';
            _live = '';
          });
          _save();
        }
      } else if (e['what'] == 'meetingStopped') {
        setState(() => _recording = false);
      }
    });
  }

  Future<void> _save() async {
    final list = List.of(widget.device.prefs!.notes);
    final updated = ScratchNote(
      id: _id,
      title: _title.text.trim().isEmpty ? 'Untitled' : _title.text.trim(),
      text: _body.text,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    final idx = list.indexWhere((n) => n.id == _id);
    if (idx >= 0) {
      list[idx] = updated;
    } else {
      list.insert(0, updated);
    }
    await widget.device.set('notes', [for (final n in list) n.toMap()]);
  }

  Future<void> _toggleMic() async {
    if (_recording) {
      await widget.device.stopMeeting();
      setState(() => _recording = false);
    } else {
      if (!widget.device.status.microphone) {
        await widget.device.askMicrophone();
        if (!widget.device.status.microphone) return;
      }
      final ok = await widget.device.startMeeting();
      if (mounted) setState(() => _recording = ok);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    if (_recording) widget.device.stopMeeting();
    _save();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _title,
                textAlign: TextAlign.center,
                style: t.titleMedium,
                decoration: const InputDecoration(border: InputBorder.none, filled: false, contentPadding: EdgeInsets.zero),
              ),
            ),
            Icon(Icons.edit_outlined, size: 16, color: c.onSurfaceVariant),
          ],
        ),
        actions: [
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final list = List.of(widget.device.prefs!.notes)..removeWhere((n) => n.id == _id);
                await widget.device.set('notes', [for (final n in list) n.toMap()]);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _recording ? const Color(0xFFD94A38) : const Color(0xFF6642A8),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: _toggleMic,
        child: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded, size: 28),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 12, gutter, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_live.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_live, style: t.bodyMedium!.copyWith(color: const Color(0xFF6642A8))),
              ),
            Expanded(
              child: TextField(
                controller: _body,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Tap on mic to start taking note with Wispr',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
