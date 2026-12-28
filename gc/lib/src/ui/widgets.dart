import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/tokens.dart';

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.label,
    required this.seed,
    required this.size,
    this.text,
  });

  final String label;
  final AvatarSeed seed;
  final double size;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bg = switch (seed) {
      AvatarSeed.gradient => t.colors.sky,
      AvatarSeed.emerald => t.colors.accent,
      AvatarSeed.sky => t.colors.sky,
      AvatarSeed.blue => const Color(0xFF3B82F6),
      AvatarSeed.slate => t.colors.card,
    };

    final display = text ?? label.characters.take(1).toString();
    final scale = display.characters.length > 1 ? 0.26 : 0.33;
    final fontSize = (size * scale).floorToDouble().clamp(12, 99).toDouble();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        boxShadow: t.shadow.sm(Colors.black),
      ),
      alignment: Alignment.center,
      child: Text(
        display,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
        ),
      ),
    );
  }
}

class IconSquareButton extends StatelessWidget {
  const IconSquareButton({
    super.key,
    required this.icon,
    required this.color,
    this.onPressed,
    this.size = 34,
    this.iconSize = 18,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        splashColor: t.colors.cardAlt,
        highlightColor: t.colors.cardAlt,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Icon(icon, size: iconSize, color: color),
          ),
        ),
      ),
    );
  }
}
