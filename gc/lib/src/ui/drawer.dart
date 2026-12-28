import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/controller.dart';
import '../theme/tokens.dart';
import 'widgets.dart';

class GreenDrawer extends ConsumerWidget {
  const GreenDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final app = ref.watch(appControllerProvider);
    final ctl = ref.read(appControllerProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      width: 304,
      backgroundColor: t.colors.sidebar,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: t.colors.border, width: 1)),
        ),
        child: Column(
          children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
            decoration: BoxDecoration(
              color: app.isConnected
                  ? (isDark ? const Color(0xFF0B2A23) : const Color(0xFFECFDF5))
                  : (isDark ? const Color(0xFF2B0B0B) : const Color(0xFFFEF2F2)),
              border: Border(
                bottom: BorderSide(color: t.colors.border, width: 1),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(t.spacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'گرین‌چت',
                    style: TextStyle(
                      color: app.isConnected ? t.colors.accent2 : t.colors.danger,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      letterSpacing: 0.2,
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: app.isConnected ? t.colors.accent : t.colors.danger,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (app.isConnected ? t.colors.accent : t.colors.danger).withOpacity(0.65),
                          blurRadius: 14,
                          spreadRadius: 2,
                          offset: const Offset(0, 2),
                        ),
                        BoxShadow(
                          color: (app.isConnected ? t.colors.accent : t.colors.danger).withOpacity(0.35),
                          blurRadius: 26,
                          spreadRadius: 8,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                t.spacing.md,
                t.spacing.md,
                t.spacing.md,
                t.spacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionTitle('کانال‌های متنی'),
                  const SizedBox(height: 10),
                  for (final c in app.channels)
                    _ChannelRow(
                      channel: c,
                      selected: c == app.currentChannel,
                      onTap: () {
                        ctl.selectChannel(c);
                        Navigator.of(context).pop();
                      },
                    ),
                  SizedBox(height: t.spacing.lg),
                  _SectionTitle('کانال‌های صوتی'),
                  const SizedBox(height: 10),
                  _VoiceRow(
                    active: app.isInVoice,
                    enabled: app.isConnected,
                    onTap: () {
                      ctl.onVoiceRowPressed();
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: t.colors.bg,
              border: Border(top: BorderSide(color: t.colors.border, width: 1)),
            ),
            padding: EdgeInsets.fromLTRB(
              t.spacing.md,
              t.spacing.md,
              t.spacing.md,
              (MediaQuery.paddingOf(context).bottom).clamp(t.spacing.sm, 999).toDouble(),
            ),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: t.colors.card,
                border: Border.all(color: t.colors.border, width: 1),
                borderRadius: BorderRadius.circular(t.radius.xl),
                boxShadow: t.shadow.sm(Colors.black),
              ),
              child: Row(
                children: [
                  Avatar(label: app.currentUser.name, seed: app.currentUser.avatarSeed, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.currentUser.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: t.colors.text,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ID: ${app.currentUser.id.substring(0, 6)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: t.colors.textFaint, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Row(
                    children: [
                      IconSquareButton(
                        icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                        color: isDark ? t.colors.warning : t.colors.textMuted,
                        onPressed: ctl.toggleTheme,
                      ),
                      const SizedBox(width: 6),
                      IconSquareButton(
                        icon: app.isMuted ? Icons.mic_off : Icons.mic,
                        color: app.isMuted ? t.colors.danger : t.colors.textMuted,
                        onPressed: ctl.toggleMuted,
                      ),
                      const SizedBox(width: 6),
                      IconSquareButton(
                        icon: app.isDeafened ? Icons.volume_off : Icons.headset,
                        color: app.isDeafened ? t.colors.danger : t.colors.textMuted,
                        onPressed: ctl.toggleDeafened,
                      ),
                      const SizedBox(width: 6),
                      IconSquareButton(
                        icon: Icons.logout,
                        color: t.colors.danger,
                        onPressed: () {
                          Navigator.of(context).pop();
                          unawaited(ctl.logout());
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: t.spacing.xs),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: t.colors.textFaint,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({
    required this.channel,
    required this.selected,
    required this.onTap,
  });

  final String channel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? (isDark ? const Color.fromRGBO(12, 74, 110, 0.28) : const Color(0xFFE0F2FE))
        : Colors.transparent;
    final fg = selected ? t.colors.sky : t.colors.textMuted;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(t.radius.xl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(t.radius.xl),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.tag, size: 18, color: fg),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    channel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VoiceRow extends StatelessWidget {
  const _VoiceRow({required this.active, required this.enabled, required this.onTap});

  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final border = active ? const Color.fromRGBO(16, 185, 129, 0.35) : t.colors.border;
    final bg = active ? const Color.fromRGBO(16, 185, 129, 0.08) : Colors.transparent;
    final fg = !enabled ? t.colors.textFaint : (active ? t.colors.accent : t.colors.textMuted);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radius.xl),
        side: BorderSide(color: border, width: 1),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(t.radius.xl),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.volume_up, size: 18, color: fg),
                  const SizedBox(width: 10),
                  Text(
                    'لابی اصلی',
                    style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              if (active) const _VolumeBars(),
            ],
          ),
        ),
      ),
    );
  }
}

class _VolumeBars extends StatefulWidget {
  const _VolumeBars();

  @override
  State<_VolumeBars> createState() => _VolumeBarsState();
}

class _VolumeBarsState extends State<_VolumeBars> {
  static const _bars = 5;
  final _rng = Random();
  late List<double> _heights;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _heights = List<double>.filled(_bars, 5);
    _timer = Timer.periodic(const Duration(milliseconds: 220), (_) {
      setState(() {
        _heights = List<double>.generate(_bars, (_) => 2 + _rng.nextDouble() * 10);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox(
      height: 12,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final h in _heights)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 3,
                height: h,
                decoration: BoxDecoration(
                  color: t.colors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
