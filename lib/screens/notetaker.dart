import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../ai_client.dart';
import '../device.dart';
import '../theme.dart';
import 'ai_settings.dart';

/// Multi-person AI Notetaker: live transcription, speaker labeling & correction,
/// automatic summary, action items, Ask AI Q&A, and searchable meeting history.
class NotetakerScreen extends StatefulWidget {
  const NotetakerScreen(this.device, {super.key});

  final Device device;

  @override
  State<NotetakerScreen> createState() => _NotetakerScreenState();
}

class _NotetakerScreenState extends State<NotetakerScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (!widget.device.status.microphone) {
      await widget.device.askMicrophone();
      if (!widget.device.status.microphone) return;
    }
    if (!mounted) return;
    final saved = await Navigator.push<Meeting>(
      context,
      MaterialPageRoute<Meeting>(builder: (_) => _LiveMeetingScreen(widget.device)),
    );
    if (saved != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => MeetingDetailScreen(widget.device, meeting: saved)),
      );
    }
  }

  Future<void> _addSampleMeeting() async {
    final segments = [
      MeetingSegment(speaker: 'Murli', text: "Let's discuss the new application.", timestampSec: 0, isSelf: true),
      MeetingSegment(speaker: 'Rahul', text: 'We should use React and TypeScript.', timestampSec: 6),
      MeetingSegment(speaker: 'Aman', text: "I'll handle the backend.", timestampSec: 12),
      MeetingSegment(speaker: 'Priya', text: "I'll work on the UI design.", timestampSec: 18),
    ];
    final m = Meeting(
      id: DateTime.now().millisecondsSinceEpoch,
      title: 'New Application Kickoff',
      durationSec: 24,
      speakers: ['Murli', 'Rahul', 'Aman', 'Priya'],
      segments: segments,
      summary: _MeetingAnalyzer.summarize(segments),
      actionItems: _MeetingAnalyzer.extractActions(segments),
    );
    await widget.device.saveMeeting(m);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => MeetingDetailScreen(widget.device, meeting: m)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Notetaker'),
        actions: [
          TextButton.icon(
            onPressed: _addSampleMeeting,
            icon: const Icon(Icons.play_lesson_outlined, size: 18),
            label: const Text('Sample'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startRecording,
        icon: const Icon(Icons.mic_rounded),
        label: const Text('New meeting'),
      ),
      body: ListenableBuilder(
        listenable: widget.device,
        builder: (context, _) {
          final q = _query.trim().toLowerCase();
          final all = widget.device.meetings;
          final filtered = q.isEmpty
              ? all
              : all.where((m) {
                  if (m.title.toLowerCase().contains(q)) return true;
                  if (m.speakers.any((s) => s.toLowerCase().contains(q))) return true;
                  return m.segments.any((s) => s.text.toLowerCase().contains(q));
                }).toList();

          return ListView(
            padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 96 + MediaQuery.paddingOf(context).bottom),
            children: [
              TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search meetings, speakers, or transcripts',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.outlineVariant),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.groups_rounded, size: 20, color: c.onSurfaceVariant),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Multi-speaker notes run on this phone. Tap speaker chips during recording to label turns, or tap any name afterward to correct it.',
                        style: t.bodySmall!.copyWith(color: c.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
              const Heading('Meeting history'),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  child: Text(
                    all.isEmpty
                        ? 'No meetings yet. Tap "New meeting" to record, or "Sample" to try a 4-person meeting.'
                        : 'No meetings match "$_query".',
                    style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                  ),
                )
              else
                Panel(
                  children: [
                    for (final m in filtered)
                      ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                        title: Text(m.title, style: t.titleMedium),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${m.speakers.join(', ')} • ${m.segments.length} turns • ${_fmtDuration(m.durationSec)}',
                            style: t.bodySmall!.copyWith(color: c.onSurfaceVariant),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(builder: (_) => MeetingDetailScreen(widget.device, meeting: m)),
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

// ---- Live Multi-Speaker Recording Screen ----

class _LiveMeetingScreen extends StatefulWidget {
  const _LiveMeetingScreen(this.device);

  final Device device;

  @override
  State<_LiveMeetingScreen> createState() => _LiveMeetingScreenState();
}

class _LiveMeetingScreenState extends State<_LiveMeetingScreen> {
  final _title = TextEditingController(text: 'Team Meeting');
  final List<String> _speakers = ['You', 'Rahul', 'Aman', 'Priya'];
  String _activeSpeaker = 'You';
  final List<MeetingSegment> _segments = [];
  String _preview = '';
  double _level = 0;
  int _elapsedSec = 0;
  bool _recording = false;

  StreamSubscription<Map<String, Object?>>? _sub;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sub = widget.device.meetingEvents.listen((e) {
      if (!mounted) return;
      switch (e['what']) {
        case 'meetingPreview':
          setState(() => _preview = (e['value'] as String?) ?? '');
        case 'meetingLevel':
          setState(() => _level = (e['value'] as num?)?.toDouble() ?? 0);
        case 'meetingSegment':
          final m = e['value'] as Map<Object?, Object?>?;
          if (m != null) {
            final text = (m['text'] as String?) ?? '';
            final ts = (m['timestampSec'] as num?)?.toInt() ?? _elapsedSec;
            if (text.isNotEmpty) {
              setState(() {
                _segments.add(MeetingSegment(
                  speaker: _activeSpeaker,
                  text: text,
                  timestampSec: ts,
                  isSelf: _activeSpeaker == _speakers.first,
                ));
              });
            }
          }
        case 'meetingStopped':
          setState(() => _recording = false);
      }
    });
    _begin();
  }

  Future<void> _begin() async {
    final ok = await widget.device.startMeeting();
    if (!mounted) return;
    setState(() => _recording = ok);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_recording && mounted) setState(() => _elapsedSec++);
    });
  }

  Future<void> _switchSpeaker(String name) async {
    if (name == _activeSpeaker) return;
    if (_preview.trim().isNotEmpty) {
      await widget.device.flushMeetingSegment();
    }
    if (mounted) setState(() => _activeSpeaker = name);
  }

  Future<void> _addSpeaker() async {
    final ctrl = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add speaker'),
        content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'Name (e.g. Sarah)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (added != null && added.isNotEmpty && !_speakers.contains(added)) {
      setState(() {
        _speakers.add(added);
      });
      await _switchSpeaker(added);
    }
  }

  Future<void> _finish() async {
    _timer?.cancel();
    await widget.device.stopMeeting();
    // Wait briefly for any final segment flush.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final title = _title.text.trim().isEmpty ? 'Team Meeting' : _title.text.trim();
    final m = Meeting(
      id: DateTime.now().millisecondsSinceEpoch,
      title: title,
      durationSec: _elapsedSec,
      speakers: List.of(_speakers),
      segments: List.of(_segments),
      summary: _MeetingAnalyzer.summarize(_segments),
      actionItems: _MeetingAnalyzer.extractActions(_segments),
    );
    await widget.device.saveMeeting(m);
    if (mounted) Navigator.pop(context, m);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    if (_recording) widget.device.stopMeeting();
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_fmtDuration(_elapsedSec)),
        actions: [
          FilledButton(onPressed: _finish, child: const Text('Finish')),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 8),
            child: TextField(
              controller: _title,
              decoration: const InputDecoration(hintText: 'Meeting title'),
            ),
          ),
          // Active speaker selector
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: gutter),
              children: [
                for (final s in _speakers)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: _activeSpeaker == s,
                      onSelected: (_) => _switchSpeaker(s),
                    ),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Speaker'),
                  onPressed: _addSpeaker,
                ),
              ],
            ),
          ),
          // Live audio level bar
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: _level.clamp(0.0, 1.0), minHeight: 4),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(gutter, 12, gutter, 24),
              children: [
                if (_segments.isEmpty && _preview.isEmpty)
                  Text(
                    'Listening… Tap a speaker chip above whenever someone else starts talking.',
                    style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                  ),
                for (final seg in _segments) _SegmentCard(segment: seg),
                if (_preview.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$_activeSpeaker (live)', style: t.titleSmall!.copyWith(color: c.secondary)),
                        const SizedBox(height: 4),
                        Text(_preview, style: t.bodyMedium),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Meeting Detail View (Transcript + Summary & Action Items + Ask AI) ----

class MeetingDetailScreen extends StatefulWidget {
  const MeetingDetailScreen(this.device, {super.key, required this.meeting});

  final Device device;
  final Meeting meeting;

  @override
  State<MeetingDetailScreen> createState() => _MeetingDetailScreenState();
}

class _MeetingDetailScreenState extends State<MeetingDetailScreen> {
  late Meeting _meeting;
  final _askCtrl = TextEditingController();
  final List<(String q, String a)> _qa = [];
  bool _asking = false;
  bool _summarizing = false;

  @override
  void initState() {
    super.initState();
    _meeting = widget.meeting;
  }

  @override
  void dispose() {
    _askCtrl.dispose();
    super.dispose();
  }

  Future<void> _persist(Meeting updated) async {
    setState(() => _meeting = updated);
    await widget.device.saveMeeting(updated);
  }

  Future<void> _correctSpeaker(int index) async {
    final seg = _meeting.segments[index];
    final ctrl = TextEditingController(text: seg.speaker);
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Correct speaker', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _meeting.speakers)
                    ChoiceChip(
                      label: Text(s),
                      selected: s == seg.speaker,
                      onSelected: (_) => Navigator.pop(ctx, s),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Or type a new name'))),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Apply')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null || chosen.isEmpty) return;
    final speakers = _meeting.speakers.contains(chosen) ? _meeting.speakers : [..._meeting.speakers, chosen];
    final segs = List.of(_meeting.segments);
    segs[index] = seg.copyWith(speaker: chosen, isSelf: chosen == speakers.first);
    await _persist(Meeting(
      id: _meeting.id,
      title: _meeting.title,
      durationSec: _meeting.durationSec,
      speakers: speakers,
      segments: segs,
      summary: _MeetingAnalyzer.summarize(segs),
      actionItems: _MeetingAnalyzer.extractActions(segs),
    ));
  }

  Future<void> _toggleAction(int idx) async {
    final items = List.of(_meeting.actionItems);
    items[idx] = items[idx].copyWith(done: !items[idx].done);
    await _persist(Meeting(
      id: _meeting.id,
      title: _meeting.title,
      durationSec: _meeting.durationSec,
      speakers: _meeting.speakers,
      segments: _meeting.segments,
      summary: _meeting.summary,
      actionItems: items,
    ));
  }

  Future<void> _ask() async {
    final q = _askCtrl.text.trim();
    if (q.isEmpty || _asking) return;
    _askCtrl.clear();
    final p = widget.device.prefs;
    if (AiClient.isConfigured(p)) {
      setState(() => _asking = true);
      try {
        final transcript = _meeting.segments.map((s) => '${s.speaker}: ${s.text}').join('\n');
        final ans = await AiClient.ask(
          p!,
          system: 'Answer questions concisely based only on this meeting transcript.',
          prompt: 'Meeting: ${_meeting.title}\n\nTranscript:\n$transcript\n\nQuestion: $q',
        );
        if (mounted) setState(() => _qa.add((q, ans)));
        return;
      } catch (e) {
        if (mounted) {
          final fallback = _MeetingAnalyzer.answer(_meeting, q);
          setState(() => _qa.add((q, '$fallback\n\n(API fallback: $e)')));
        }
        return;
      } finally {
        if (mounted) setState(() => _asking = false);
      }
    }
    final answer = _MeetingAnalyzer.answer(_meeting, q);
    setState(() => _qa.add((q, answer)));
  }

  Future<void> _enhanceSummaryWithAi() async {
    final p = widget.device.prefs;
    if (!AiClient.isConfigured(p) || _summarizing) return;
    setState(() => _summarizing = true);
    try {
      final transcript = _meeting.segments.map((s) => '${s.speaker}: ${s.text}').join('\n');
      final res = await AiClient.ask(
        p!,
        system: 'Summarize this meeting in 3-5 bullet points with key decisions and next steps.',
        prompt: 'Meeting: ${_meeting.title}\n\n$transcript',
      );
      await _persist(Meeting(
        id: _meeting.id,
        title: _meeting.title,
        durationSec: _meeting.durationSec,
        speakers: _meeting.speakers,
        segments: _meeting.segments,
        summary: res,
        actionItems: _meeting.actionItems,
      ));
    } finally {
      if (mounted) setState(() => _summarizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_meeting.title),
          actions: [
            IconButton(
              tooltip: 'Delete meeting',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                await widget.device.deleteMeeting(_meeting.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Transcript'),
              Tab(text: 'Summary'),
              Tab(text: 'Ask AI'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Transcript with speaker correction
            ListView(
              padding: const EdgeInsets.fromLTRB(gutter, 14, gutter, 32),
              children: [
                Text(
                  'Tap any speaker name to correct it.',
                  style: t.bodySmall!.copyWith(color: c.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                if (_meeting.segments.isEmpty)
                  Text('No speech recorded in this meeting.', style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant)),
                for (final (i, seg) in _meeting.segments.indexed)
                  _SegmentCard(segment: seg, onTapSpeaker: () => _correctSpeaker(i)),
              ],
            ),
            // Tab 2: Automatic summary + Action items
            ListView(
              padding: const EdgeInsets.fromLTRB(gutter, 14, gutter, 32),
              children: [
                Heading(
                  'Summary',
                  trailing: AiClient.isConfigured(widget.device.prefs)
                      ? TextButton(
                          onPressed: _summarizing ? null : _enhanceSummaryWithAi,
                          child: Text(_summarizing ? 'Summarizing…' : 'AI Summarize'),
                        )
                      : TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => AiSettingsScreen(widget.device))),
                          child: const Text('Add AI Key'),
                        ),
                ),
                Panel(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _meeting.summary.isEmpty ? 'No summary available.' : _meeting.summary,
                        style: t.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const Heading('Action items'),
                if (_meeting.actionItems.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text('No action items detected.', style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant)),
                  )
                else
                  Panel(
                    children: [
                      for (final (i, item) in _meeting.actionItems.indexed)
                        CheckboxListTile(
                          value: item.done,
                          onChanged: (_) => _toggleAction(i),
                          title: Text(
                            item.text,
                            style: t.bodyMedium!.copyWith(
                              decoration: item.done ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: item.owner.isEmpty ? null : Text(item.owner, style: t.bodySmall),
                        ),
                    ],
                  ),
              ],
            ),
            // Tab 3: Ask AI about the meeting
            Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(gutter, 14, gutter, 16),
                    children: [
                      if (_qa.isEmpty)
                        Text(
                          'Ask anything about this meeting, e.g. "Who is handling the backend?" or "What are the action items?"',
                          style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                        ),
                      for (final (q, a) in _qa) ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8, left: 40),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(14)),
                            child: Text(q, style: t.bodyMedium!.copyWith(color: c.onPrimary)),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14, right: 28),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: c.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: c.outlineVariant),
                            ),
                            child: Text(a, style: t.bodyMedium),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(gutter, 6, gutter, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _askCtrl,
                            onSubmitted: (_) => _ask(),
                            decoration: const InputDecoration(hintText: 'Ask about this meeting…'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(onPressed: _asking ? null : _ask, child: Text(_asking ? '…' : 'Ask')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({required this.segment, this.onTapSpeaker});

  final MeetingSegment segment;
  final VoidCallback? onTapSpeaker;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.only(
        bottom: 10,
        left: segment.isSelf ? 24 : 0,
        right: segment.isSelf ? 0 : 24,
      ),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: segment.isSelf ? c.surfaceContainerHigh : c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: segment.isSelf ? c.outline : c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onTapSpeaker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: segment.isSelf ? c.primary : c.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    segment.speaker,
                    style: t.titleSmall!.copyWith(
                      fontSize: 12,
                      color: segment.isSelf ? c.onPrimary : c.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(_fmtDuration(segment.timestampSec), style: t.bodySmall!.copyWith(color: c.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 6),
          Text(segment.text, style: t.bodyMedium),
        ],
      ),
    );
  }
}

// ---- On-device Summary, Action Item Extraction, and Q&A ----

class _MeetingAnalyzer {
  static final _actionHints = RegExp(
    r"\b(i'll|i will|we should|we need to|let's|handle|work on|todo|action|follow up|send|build|create)\b",
    caseSensitive: false,
  );

  static String summarize(List<MeetingSegment> segments) {
    if (segments.isEmpty) return '';
    final speakers = [for (final s in segments) s.speaker].toSet().toList();
    final lines = <String>[
      'Participants: ${speakers.join(', ')} (${segments.length} turns).',
      for (final s in segments.take(5)) '• ${s.speaker}: ${s.text}',
    ];
    return lines.join('\n');
  }

  static List<ActionItem> extractActions(List<MeetingSegment> segments) {
    final out = <ActionItem>[];
    for (final s in segments) {
      if (_actionHints.hasMatch(s.text)) {
        out.add(ActionItem(text: s.text, owner: s.speaker));
      }
    }
    return out;
  }

  static String answer(Meeting meeting, String question) {
    final q = question.toLowerCase();
    if (q.contains('action') || q.contains('task') || q.contains('todo')) {
      if (meeting.actionItems.isEmpty) return 'No action items were detected in this meeting.';
      return meeting.actionItems.map((a) => '• ${a.owner}: ${a.text}').join('\n');
    }
    if (q.contains('summary') || q.contains('summarize')) {
      return meeting.summary.isEmpty ? 'No summary available yet.' : meeting.summary;
    }
    final words = q.split(RegExp(r'\W+')).where((w) => w.length > 2).toSet();
    final scored = <(int score, MeetingSegment seg)>[];
    for (final s in meeting.segments) {
      final hay = '${s.speaker} ${s.text}'.toLowerCase();
      final score = words.where((w) => hay.contains(w)).length;
      if (score > 0) scored.add((score, s));
    }
    scored.sort((a, b) => b.$1.compareTo(a.$1));
    if (scored.isEmpty) {
      return 'I could not find a direct match in the transcript. Try asking about a speaker name or topic.';
    }
    return scored.take(3).map((e) => '${e.$2.speaker}: "${e.$2.text}"').join('\n');
  }
}

String _fmtDuration(int seconds) {
  final m = (seconds ~/ 60).toString().padLeft(2, '0');
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
