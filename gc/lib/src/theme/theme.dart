import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

class GreenChatTheme {
  static ThemeData dark() => _build(const GreenChatTokens(GreenChatColors.dark), Brightness.dark);
  static ThemeData light() => _build(const GreenChatTokens(GreenChatColors.light), Brightness.light);

  static ThemeData _build(GreenChatTokens t, Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
    );

    final baseTextTheme = GoogleFonts.vazirmatnTextTheme(base.textTheme);
    final textTheme = baseTextTheme.apply(
      bodyColor: t.colors.text,
      displayColor: t.colors.text,
    );

    return base.copyWith(
      scaffoldBackgroundColor: t.colors.bg,
      dialogBackgroundColor: t.colors.card,
      dividerColor: t.colors.border,
      colorScheme: base.colorScheme.copyWith(
        surface: t.colors.card,
        primary: t.colors.accent2,
        secondary: t.colors.accent,
        error: t.colors.danger,
      ),
      textTheme: textTheme,
      primaryTextTheme: GoogleFonts.vazirmatnTextTheme(base.primaryTextTheme).apply(
        bodyColor: t.colors.text,
        displayColor: t.colors.text,
      ),
    );
  }
}
