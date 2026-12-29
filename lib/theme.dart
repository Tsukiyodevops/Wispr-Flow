import 'package:material_ui/material_ui.dart';

const accent = Color(0xFFFF6B4A);

/// Room around the content of every screen.
const gutter = 20.0;

ThemeData keylessTheme(Brightness b) {
  final light = b == Brightness.light;
  final ink = light ? const Color(0xFF17181C) : const Color(0xFFF2F1EE);
  final ground = light ? const Color(0xFFF6F5F2) : const Color(0xFF111215);
  final card = light ? Colors.white : const Color(0xFF1C1D22);
  final quiet = light ? const Color(0xFF65666D) : const Color(0xFF9FA0A8);
  final line = light ? const Color(0xFFE4E2DD) : const Color(0xFF2C2D33);
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: b).copyWith(
    primary: ink,
    onPrimary: ground,
    secondary: light ? const Color(0xFFC63F20) : accent,
    onSecondary: light ? Colors.white : const Color(0xFF17181C),
    surface: ground,
    onSurface: ink,
    onSurfaceVariant: quiet,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: card,
    surfaceContainerHighest: line,
    outline: quiet,
    outlineVariant: line,
    surfaceTint: Colors.transparent,
  );
  final t = ThemeData(colorScheme: scheme, fontFamily: 'InstrumentSans', scaffoldBackgroundColor: ground);
  TextStyle w(TextStyle? s, double weight, {double? size, double? height, double? spacing}) =>
      s!.copyWith(fontVariations: [FontVariation('wght', weight)], fontSize: size, height: height, letterSpacing: spacing ?? 0);
  final text = t.textTheme;
  return t.copyWith(
    textTheme: text.copyWith(
      displaySmall: w(text.displaySmall, 600, size: 34, height: 1.12, spacing: -.8),
      headlineSmall: w(text.headlineSmall, 600, size: 24, height: 1.2, spacing: -.4),
      titleMedium: w(text.titleMedium, 600, size: 16, height: 1.3),
      titleSmall: w(text.titleSmall, 600, size: 14, height: 1.3),
      bodyLarge: w(text.bodyLarge, 400, size: 16, height: 1.45),
      bodyMedium: w(text.bodyMedium, 400, size: 14.5, height: 1.45),
      bodySmall: w(text.bodySmall, 400, size: 13, height: 1.4),
      labelLarge: w(text.labelLarge, 600, size: 15),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: ground,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: w(text.titleLarge, 600, size: 20, spacing: -.2).copyWith(color: ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      hintStyle: TextStyle(color: quiet),
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: ink, width: 1.5)),
    ),
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ink : line),
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ground : quiet),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// A group of rows on one card.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in children.indexed) ...[if (i > 0) const Divider(indent: 16, endIndent: 16), w],
        ],
      ),
    );
  }
}

/// The small title over a [Panel].
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 28, 0, 10),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
        ),
        ?trailing,
      ],
    ),
  );
}
