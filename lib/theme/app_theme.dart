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

/// The colour themes Aurum ships. Each has a dark and a light variant.
enum AppPalette { gold, sapphire, emerald, amoled }

extension AppPaletteX on AppPalette {
  String get label => switch (this) {
        AppPalette.gold => 'Aurum Gold',
        AppPalette.sapphire => 'Midnight Sapphire',
        AppPalette.emerald => 'Emerald Noir',
        AppPalette.amoled => 'AMOLED Violet',
      };

  Tokens tokens(bool dark) => switch (this) {
        AppPalette.gold => dark ? Tokens.goldDark : Tokens.goldLight,
        AppPalette.sapphire =>
          dark ? Tokens.sapphireDark : Tokens.sapphireLight,
        AppPalette.emerald => dark ? Tokens.emeraldDark : Tokens.emeraldLight,
        AppPalette.amoled => dark ? Tokens.amoledDark : Tokens.amoledLight,
      };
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
    required this.gold2,
    required this.gold3,
    required this.onGold,
    required this.heroA,
    required this.heroB,
    required this.heroC,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color line;
  final Color text;
  final Color muted;

  /// Main accent (named "gold" for history; it changes with the theme).
  final Color gold;

  /// Light highlight of the accent, and its deep shade.
  final Color gold2;
  final Color gold3;
  final Color onGold;

  /// Three stops of the balance-card gradient.
  final Color heroA;
  final Color heroB;
  final Color heroC;

  LinearGradient get grad => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gold2, gold, gold3],
      );

  LinearGradient get gradDeep => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gold, gold3],
      );

  @override
  Tokens copyWith({Color? bg, Color? surface, Color? surface2, Color? line}) =>
      Tokens(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        surface2: surface2 ?? this.surface2,
        line: line ?? this.line,
        text: text,
        muted: muted,
        gold: gold,
        gold2: gold2,
        gold3: gold3,
        onGold: onGold,
        heroA: heroA,
        heroB: heroB,
        heroC: heroC,
      );

  @override
  Tokens lerp(ThemeExtension<Tokens>? other, double t) {
    if (other is! Tokens) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Tokens(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surface2: l(surface2, other.surface2),
      line: l(line, other.line),
      text: l(text, other.text),
      muted: l(muted, other.muted),
      gold: l(gold, other.gold),
      gold2: l(gold2, other.gold2),
      gold3: l(gold3, other.gold3),
      onGold: l(onGold, other.onGold),
      heroA: l(heroA, other.heroA),
      heroB: l(heroB, other.heroB),
      heroC: l(heroC, other.heroC),
    );
  }

  // Aurum Gold: ink and champagne.
  static const goldDark = Tokens(
    bg: Color(0xFF0A0A0E),
    surface: Color(0xFF121218),
    surface2: Color(0xFF1B1B24),
    line: Color(0xFF272731),
    text: Color(0xFFF3EFE6),
    muted: Color(0xFF8E8A80),
    gold: Color(0xFFD4AF37),
    gold2: Color(0xFFF3E2A9),
    gold3: Color(0xFFB8922B),
    onGold: Color(0xFF1A1405),
    heroA: Color(0xFF24200F),
    heroB: Color(0xFF15151B),
    heroC: Color(0xFF0E0E13),
  );
  static const goldLight = Tokens(
    bg: Color(0xFFF7F3EA),
    surface: Color(0xFFFFFDF8),
    surface2: Color(0xFFF0EADB),
    line: Color(0xFFE4DCC7),
    text: Color(0xFF1B1A17),
    muted: Color(0xFF7C766A),
    gold: Color(0xFFA9811F),
    gold2: Color(0xFFC9A227),
    gold3: Color(0xFF8F6B10),
    onGold: Color(0xFFFFFFFF),
    heroA: Color(0xFF24200F),
    heroB: Color(0xFF15151B),
    heroC: Color(0xFF0E0E13),
  );

  // Midnight Sapphire: deep navy with ice-blue light.
  static const sapphireDark = Tokens(
    bg: Color(0xFF060B16),
    surface: Color(0xFF0D1424),
    surface2: Color(0xFF151E33),
    line: Color(0xFF1F2A44),
    text: Color(0xFFEAF0FF),
    muted: Color(0xFF8793B0),
    gold: Color(0xFF6FA8FF),
    gold2: Color(0xFFBFD9FF),
    gold3: Color(0xFF3F73D6),
    onGold: Color(0xFF051028),
    heroA: Color(0xFF12254A),
    heroB: Color(0xFF0B1326),
    heroC: Color(0xFF070C18),
  );
  static const sapphireLight = Tokens(
    bg: Color(0xFFF3F6FC),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFE8EEF9),
    line: Color(0xFFD5DEEF),
    text: Color(0xFF101828),
    muted: Color(0xFF667391),
    gold: Color(0xFF2F62C9),
    gold2: Color(0xFF5B8CE6),
    gold3: Color(0xFF1F47A0),
    onGold: Color(0xFFFFFFFF),
    heroA: Color(0xFF12254A),
    heroB: Color(0xFF0B1326),
    heroC: Color(0xFF070C18),
  );

  // Emerald Noir: forest black with warm brass.
  static const emeraldDark = Tokens(
    bg: Color(0xFF060E0B),
    surface: Color(0xFF0D1814),
    surface2: Color(0xFF14241E),
    line: Color(0xFF1E3329),
    text: Color(0xFFE8F4EE),
    muted: Color(0xFF7E9A8D),
    gold: Color(0xFFD9B95B),
    gold2: Color(0xFFF1E0A6),
    gold3: Color(0xFFB08E32),
    onGold: Color(0xFF1A1505),
    heroA: Color(0xFF14301F),
    heroB: Color(0xFF0D1A14),
    heroC: Color(0xFF08110D),
  );
  static const emeraldLight = Tokens(
    bg: Color(0xFFF2F7F4),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFE4EFE9),
    line: Color(0xFFCFE0D6),
    text: Color(0xFF10201A),
    muted: Color(0xFF60786C),
    gold: Color(0xFF8A6D1A),
    gold2: Color(0xFFB08E32),
    gold3: Color(0xFF6B5210),
    onGold: Color(0xFFFFFFFF),
    heroA: Color(0xFF14301F),
    heroB: Color(0xFF0D1A14),
    heroC: Color(0xFF08110D),
  );

  // AMOLED Violet: true black that saves battery on OLED screens.
  static const amoledDark = Tokens(
    bg: Color(0xFF000000),
    surface: Color(0xFF0B0B0D),
    surface2: Color(0xFF151518),
    line: Color(0xFF232328),
    text: Color(0xFFF5F5F7),
    muted: Color(0xFF8A8A92),
    gold: Color(0xFFB69CFF),
    gold2: Color(0xFFDCCBFF),
    gold3: Color(0xFF7B5BE0),
    onGold: Color(0xFF12082B),
    heroA: Color(0xFF1B1235),
    heroB: Color(0xFF0C0C10),
    heroC: Color(0xFF000000),
  );
  static const amoledLight = Tokens(
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFF6F5FA),
    surface2: Color(0xFFECEAF4),
    line: Color(0xFFDDDAEA),
    text: Color(0xFF121116),
    muted: Color(0xFF6E6B7C),
    gold: Color(0xFF6C4BD6),
    gold2: Color(0xFF9A82F0),
    gold3: Color(0xFF4B2FAE),
    onGold: Color(0xFFFFFFFF),
    heroA: Color(0xFF1B1235),
    heroB: Color(0xFF0C0C10),
    heroC: Color(0xFF000000),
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
  static ThemeData dark(AppPalette p) =>
      _build(Brightness.dark, p.tokens(true));
  static ThemeData light(AppPalette p) =>
      _build(Brightness.light, p.tokens(false));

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
