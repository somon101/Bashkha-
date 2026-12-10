import 'package:material_ui/material_ui.dart';

/// Башха: светлый «магазинный» стиль с зелёным (решение владельца только для этого приложения).
/// Цвета берутся только отсюда через `context.pal`.
@immutable
class Pal extends ThemeExtension<Pal> {
  final Color bg, card, card2, ink, mut, line, accent, onAccent, accentDark, tint, sale, ok, bad, run, info, plan, off;
  const Pal({
    required this.bg,
    required this.card,
    required this.card2,
    required this.ink,
    required this.mut,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.accentDark,
    required this.tint,
    required this.sale,
    required this.ok,
    required this.bad,
    required this.run,
    required this.info,
    required this.plan,
    required this.off,
  });

  static const light = Pal(
    bg: Color(0xFFF5F7F4),
    card: Color(0xFFFFFFFF),
    card2: Color(0xFFF1F4F0),
    ink: Color(0xFF111814),
    mut: Color(0xFF6B756F),
    line: Color(0x14111814),
    accent: Color(0xFF1F9D55),
    onAccent: Color(0xFFFFFFFF),
    accentDark: Color(0xFF146C3A),
    tint: Color(0xFFE9F6EE),
    sale: Color(0xFFFFB020),
    ok: Color(0xFF1F9D55),
    bad: Color(0xFFE5484D),
    run: Color(0xFFB7791F),
    info: Color(0xFF2F6BFF),
    plan: Color(0xFF7C5CFF),
    off: Color(0xFFC9CFCA),
  );

  @override
  Pal copyWith() => this;
  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) => this;
}

extension PalContext on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>()!;
}

ThemeData themeFor(Pal p) => ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: p.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: p.accent).copyWith(
        surface: p.card,
        primary: p.accent,
        onPrimary: p.onAccent,
        error: p.bad,
        onSurface: p.ink,
        onSurfaceVariant: p.mut,
      ),
      extensions: [p],
      dividerColor: p.line,
      textSelectionTheme: TextSelectionThemeData(cursorColor: p.accent),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        hintStyle: TextStyle(color: p.mut),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: p.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: p.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: p.accent, width: 1.5)),
      ),
    );
