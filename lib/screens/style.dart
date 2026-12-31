import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';

/// Tone / Style preferences matching Wispr Flow's Style screen.
class StyleTab extends StatelessWidget {
  const StyleTab(this.device, {super.key});

  final Device device;

  static const _styles = [
    (
      id: 'formal',
      name: 'Formal',
      desc: 'Caps + Full punctuation',
      sample: 'Hey, are you free for lunch tomorrow? Let’s do 12:00 if that works for you.',
    ),
    (
      id: 'casual',
      name: 'Casual',
      desc: 'Caps + Less punctuation',
      sample: 'Hey, are you free for lunch tomorrow? Let’s do 12 if that works for you',
    ),
    (
      id: 'very_casual',
      name: 'Very Casual',
      desc: 'Lowercase + Minimal punctuation',
      sample: 'hey, are you free for lunch tomorrow? let’s do 12 if that works for you',
    ),
    (
      id: 'excited',
      name: 'Excited',
      desc: 'Caps + Exclamation!',
      sample: 'Hey, are you free for lunch tomorrow? Let’s do 12 if that works for you!',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final current = device.prefs!.style;
    return ListView(
      padding: const EdgeInsets.fromLTRB(gutter, 18, gutter, 110),
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(fontFamily: 'serif', fontSize: 30, color: c.onSurface, height: 1.15),
            children: const [
              TextSpan(text: 'Your '),
              TextSpan(text: 'default sound', style: TextStyle(color: Color(0xFF9D82C9))),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Flow will use this sound for all your dictations. You can change it anytime.',
          textAlign: TextAlign.center,
          style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
        ),
        const SizedBox(height: 22),
        for (final s in _styles) ...[
          Material(
            color: c.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: current == s.id ? const Color(0xFF6E44B8) : c.outlineVariant,
                width: current == s.id ? 1.8 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => device.set('style', s.id),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(s.name, style: t.titleMedium),
                        const Spacer(),
                        if (current == s.id)
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF6E44B8), size: 20)
                        else
                          Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(s.desc, style: t.bodySmall!.copyWith(color: c.onSurfaceVariant)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: const Color(0xFFF3B7E8),
                            child: Text('J', style: t.titleSmall!.copyWith(color: Colors.white)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(s.sample, style: t.bodySmall)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
