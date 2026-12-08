import 'package:flutter/material.dart';

/// Brand palette: deep ink, warm ivory, champagne gold.
class Pal {
  static const gold = Color(0xFFD4AF37);
  static const goldDeep = Color(0xFFB8922B);
  static const champagne = Color(0xFFF3E2A9);
  static const income = Color(0xFF58D6A1);
  static const expense = Color(0xFFEF6F7B);
  static const warn = Color(0xFFE9A23B);

  static const goldGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [champagne, gold, goldDeep],
  );
  static const goldGradDeep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC9A227), Color(0xFF8F6B10)],
  );

  /// Curated, cohesive swatches for accounts, categories and goals.
  static const swatches = <int>[
    0xFFD4AF37,
    0xFF5BC0BE,
    0xFFE07A5F,
    0xFF81B29A,
    0xFF9B8AE0,
    0xFFF2CC8F,
    0xFF6C9BD2,
    0xFFD98BB0,
    0xFFB5C99A,
    0xFFE9A23B,
    0xFF7FB7BE,
    0xFFC08497,
  ];
}

@immutable
class Tokens extends ThemeExtension<Tokens> {
  const Tokens({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.line,
    required this.text,
    required this.muted,
    required this.gold,
    required this.onGold,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color line;
  final Color text;
  final Color muted;
  final Color gold;
  final Color onGold;

  @override
  Tokens copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? line,
    Color? text,
    Color? muted,
    Color? gold,
    Color? onGold,
  }) =>
      Tokens(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        surface2: surface2 ?? this.surface2,
        line: line ?? this.line,
        text: text ?? this.text,
        muted: muted ?? this.muted,
        gold: gold ?? this.gold,
        onGold: onGold ?? this.onGold,
      );

  @override
  Tokens lerp(ThemeExtension<Tokens>? other, double t) {
    if (other is! Tokens) return this;
    return Tokens(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
    );
  }

  static const dark = Tokens(
    bg: Color(0xFF0A0A0E),
    surface: Color(0xFF121218),
    surface2: Color(0xFF1B1B24),
    line: Color(0xFF272731),
    text: Color(0xFFF3EFE6),
    muted: Color(0xFF8E8A80),
    gold: Color(0xFFD4AF37),
    onGold: Color(0xFF1A1405),
  );

  static const light = Tokens(
    bg: Color(0xFFF7F3EA),
    surface: Color(0xFFFFFDF8),
    surface2: Color(0xFFF0EADB),
    line: Color(0xFFE4DCC7),
    text: Color(0xFF1B1A17),
    muted: Color(0xFF7C766A),
    gold: Color(0xFFA9811F),
    onGold: Color(0xFF1A1405),
  );
}

extension TokensX on BuildContext {
  Tokens get t => Theme.of(this).extension<Tokens>()!;
}

class AppText {
  /// Classic serif used for headings and every big number.
  static TextStyle display(double size,
          {Color? color, FontWeight w = FontWeight.w600}) =>
      TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontSize: size,
        fontWeight: w,
        color: color,
        height: 1.1,
        letterSpacing: -0.4,
      );
}

class AppTheme {
  static ThemeData dark() => _build(Brightness.dark, Tokens.dark);
  static ThemeData light() => _build(Brightness.light, Tokens.light);

  static ThemeData _build(Brightness b, Tokens t) {
    final scheme = ColorScheme(
      brightness: b,
      primary: t.gold,
      onPrimary: t.onGold,
      secondary: t.gold,
      onSecondary: t.onGold,
      error: Pal.expense,
      onError: Colors.white,
      surface: t.surface,
      onSurface: t.text,
      surfaceContainerLow: t.surface,
      surfaceContainer: t.surface,
      surfaceContainerHigh: t.surface2,
      surfaceContainerHighest: t.surface2,
      outline: t.line,
    );
    final base = ThemeData(brightness: b, useMaterial3: true);
    final text = base.textTheme
        .apply(fontFamily: 'Inter', bodyColor: t.text, displayColor: t.text);

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: t.bg,
      textTheme: text,
      extensions: [t],
      splashFactory: InkSparkle.splashFactory,
      dividerColor: t.line,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface2,
        hintStyle: TextStyle(color: t.muted),
        labelStyle: TextStyle(color: t.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: border(Colors.transparent),
        enabledBorder: border(Colors.transparent),
        focusedBorder: border(t.gold, 1.4),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: t.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: t.surface2,
        contentTextStyle: TextStyle(color: t.text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? t.onGold : t.muted),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? t.gold : t.surface2),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
