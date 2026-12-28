import 'package:flutter/material.dart';

@immutable
class GreenChatColors {
  const GreenChatColors({
    required this.bg,
    required this.header,
    required this.sidebar,
    required this.card,
    required this.cardAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.accent,
    required this.accent2,
    required this.danger,
    required this.warning,
    required this.sky,
    required this.overlay,
  });

  final Color bg;
  final Color header;
  final Color sidebar;
  final Color card;
  final Color cardAlt;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textFaint;
  final Color accent;
  final Color accent2;
  final Color danger;
  final Color warning;
  final Color sky;
  final Color overlay;

  static const dark = GreenChatColors(
    bg: Color(0xFF020617),
    header: Color.fromRGBO(15, 23, 42, 0.9),
    sidebar: Color(0xFF0F172A),
    card: Color(0xFF1E293B),
    cardAlt: Color.fromRGBO(255, 255, 255, 0.06),
    border: Color(0xFF1F2937),
    text: Color(0xFFE2E8F0),
    textMuted: Color(0xFF94A3B8),
    textFaint: Color(0xFF64748B),
    accent: Color(0xFF10B981),
    accent2: Color(0xFF059669),
    danger: Color(0xFFEF4444),
    warning: Color(0xFFFBBF24),
    sky: Color(0xFF38BDF8),
    overlay: Color.fromRGBO(2, 6, 23, 0.6),
  );

  static const light = GreenChatColors(
    bg: Color(0xFFF8FAFC),
    header: Color.fromRGBO(255, 255, 255, 0.85),
    sidebar: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cardAlt: Color.fromRGBO(15, 23, 42, 0.04),
    border: Color(0xFFE2E8F0),
    text: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    textFaint: Color(0xFF94A3B8),
    accent: Color(0xFF10B981),
    accent2: Color(0xFF059669),
    danger: Color(0xFFEF4444),
    warning: Color(0xFFF59E0B),
    sky: Color(0xFF0284C7),
    overlay: Color.fromRGBO(15, 23, 42, 0.35),
  );
}

@immutable
class GreenChatRadius {
  const GreenChatRadius();
  final double sm = 10;
  final double md = 14;
  final double lg = 18;
  final double xl = 22;
  final double xxl = 28;
}

@immutable
class GreenChatSpacing {
  const GreenChatSpacing();
  final double xs = 6;
  final double sm = 10;
  final double md = 14;
  final double lg = 18;
  final double xl = 24;
}

@immutable
class GreenChatShadows {
  const GreenChatShadows();

  List<BoxShadow> sm(Color shadowColor) => [
        BoxShadow(
          color: shadowColor.withOpacity(0.18),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  List<BoxShadow> md(Color shadowColor) => [
        BoxShadow(
          color: shadowColor.withOpacity(0.22),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  List<BoxShadow> lg(Color shadowColor) => [
        BoxShadow(
          color: shadowColor.withOpacity(0.28),
          blurRadius: 18,
          offset: const Offset(0, 10),
        ),
      ];
}

@immutable
class GreenChatTokens {
  const GreenChatTokens(this.colors);

  final GreenChatColors colors;

  GreenChatRadius get radius => const GreenChatRadius();
  GreenChatSpacing get spacing => const GreenChatSpacing();
  GreenChatShadows get shadow => const GreenChatShadows();
}

extension GreenChatTokensX on BuildContext {
  GreenChatTokens get tokens {
    final brightness = Theme.of(this).brightness;
    return GreenChatTokens(
      brightness == Brightness.dark ? GreenChatColors.dark : GreenChatColors.light,
    );
  }
}

