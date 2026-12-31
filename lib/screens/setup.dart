import 'package:material_ui/material_ui.dart';

import '../device.dart';
import '../theme.dart';
import 'showcase.dart';

/// Simple, modern Glassmorphism onboarding & permission setup.
class SetupScreen extends StatelessWidget {
  const SetupScreen(this.device, {super.key});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final s = device.status;
    return Scaffold(
      body: GlassBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(gutter, 24, gutter, 16),
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: c.onSurface.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final h in [11.0, 5.5, 8.5, 5.5, 11.0])
                                Container(
                                  width: 2,
                                  height: h,
                                  margin: const EdgeInsets.symmetric(horizontal: 1),
                                  decoration: BoxDecoration(color: c.onSurface, borderRadius: BorderRadius.circular(2)),
                                ),
                              const SizedBox(width: 7),
                              Text('Wispr Flow', style: t.titleSmall),
                            ],
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ShowcaseScreen())),
                          icon: const Icon(Icons.auto_awesome_outlined, size: 17),
                          label: const Text('Tour'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Speak instead\nof typing.',
                      style: TextStyle(fontFamily: 'serif', fontSize: 36, height: 1.08, color: c.onSurface, letterSpacing: -0.6),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'A frosted mic button above your keyboard in every app. Speech stays private on your phone.',
                      style: t.bodyMedium!.copyWith(color: c.onSurfaceVariant),
                    ),
                    const SizedBox(height: 22),
                    SetupSteps(device),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
                    onPressed: s.microphone && s.accessibility ? () => device.set('setupDone', true) : null,
                    child: const Text('Start using Wispr Flow'),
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

/// Also shown on the home screen when something was switched off later.
class SetupSteps extends StatelessWidget {
  const SetupSteps(this.device, {super.key, this.onlyMissing = false});

  final Device device;
  final bool onlyMissing;

  @override
  Widget build(BuildContext context) {
    final s = device.status;
    final stuck = s.accessibility && !s.running;
    return Panel(
      children: [
        if (!onlyMissing || !s.microphone)
          _Step(
            icon: Icons.mic_none_rounded,
            title: 'Microphone',
            body: 'Only active while you are recording.',
            done: s.microphone,
            action: 'Allow',
            onTap: device.askMicrophone,
          ),
        if (!onlyMissing || !s.accessibility || stuck)
          _Step(
            icon: Icons.keyboard_alt_outlined,
            title: 'Accessibility',
            body: stuck
                ? 'It is switched on, but Android has stopped it. Switch Wispr Flow off and on again.'
                : 'Shows the mic button above your keyboard and types for you.',
            done: s.accessibility && !stuck,
            action: 'Enable',
            onTap: device.openAccessibility,
            extra: s.accessibility ? null : _Greyed(device),
          ),
        if (!onlyMissing)
          _Step(
            icon: Icons.battery_charging_full_rounded,
            title: 'Background access',
            body: 'Optional • Keeps Wispr Flow ready.',
            done: s.battery,
            action: 'Allow',
            onTap: device.askBattery,
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.body, required this.done, required this.action, required this.onTap, this.extra});

  final IconData icon;
  final String title, body, action;
  final bool done;
  final VoidCallback onTap;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: done ? const Color(0xFF34C759).withValues(alpha: 0.14) : c.onSurface.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 21, color: done ? const Color(0xFF34C759) : c.onSurface),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleMedium),
                    const SizedBox(height: 2),
                    Text(body, style: t.bodySmall!.copyWith(color: c.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (done)
                const Icon(Icons.check_circle_rounded, color: Color(0xFF34C759), size: 24, semanticLabel: 'Done')
              else
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(76, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: onTap,
                  child: Text(action),
                ),
            ],
          ),
          if (!done && extra != null) extra!,
        ],
      ),
    );
  }
}

/// Android 13 and later block accessibility for apps that did not come from a store.
class _Greyed extends StatelessWidget {
  const _Greyed(this.device);

  final Device device;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 52, top: 4),
    child: InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) {
          final t = Theme.of(context).textTheme;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('If Android says "Restricted setting"', style: t.headlineSmall),
                  const SizedBox(height: 12),
                  Text(
                    'Android does this to apps that were not installed from a store.\n\n'
                    '1. Try to switch Wispr Flow on once, so that Android shows its message.\n'
                    '2. Open Wispr Flow\'s app info with the button below.\n'
                    '3. Tap the three dots at the top right, then "Allow restricted settings".\n'
                    '4. Come back and switch Wispr Flow on.',
                    style: t.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      device.openAppInfo();
                    },
                    child: const Text('Open app info'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          "Can't switch it on? Allow restricted settings →",
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.secondary),
        ),
      ),
    ),
  );
}
