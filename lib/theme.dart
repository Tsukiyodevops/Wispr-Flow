import 'dart:ui';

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

/// Soft ambient gradient behind frosted glass surfaces.
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF101116), Color(0xFF1B1629), Color(0xFF111A1E), Color(0xFF121318)]
              : const [Color(0xFFF6F3FA), Color(0xFFEDE7F8), Color(0xFFEBF5F0), Color(0xFFFAF7EE)],
        ),
      ),
      child: child,
    );
  }
}

/// Frosted glass container with backdrop blur and luminous border.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.blur = 18,
    this.tint,
    this.borderColor,
  });

  final Widget child;
  final double borderRadius;
  final double blur;
  final Color? tint;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill = tint ?? (dark ? const Color(0xFF1E2029).withValues(alpha: 0.62) : Colors.white.withValues(alpha: 0.68));
    final border = borderColor ?? (dark ? Colors.white.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.85));
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.28 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: border, width: 1.1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A group of rows on one frosted glass card.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: 20,
      blur: 18,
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
