import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/controller.dart';
import '../state/state.dart';
import '../theme/tokens.dart';
import 'widgets.dart';

class VoicePanelOverlay extends ConsumerWidget {
  const VoicePanelOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final app = ref.watch(appControllerProvider);
    final ctl = ref.read(appControllerProvider.notifier);

    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 180),
        builder: (context, v, child) => Opacity(opacity: v, child: child),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: ctl.closeVoicePanel,
          child: Container(
            color: t.colors.overlay,
            padding: EdgeInsets.all(t.spacing.lg),
            child: Center(
              child: GestureDetector(
                onTap: () {},
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Container(
                    padding: EdgeInsets.all(t.spacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color.fromRGBO(15, 23, 42, 0.92)
                          : const Color.fromRGBO(255, 255, 255, 0.92),
                      borderRadius: BorderRadius.circular(t.radius.xxl),
                      border: Border.all(
                        color: const Color.fromRGBO(148, 163, 184, 0.18),
                        width: 1,
                      ),
                      boxShadow: t.shadow.lg(Colors.black),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Header(),
                        const SizedBox(height: 12),
                        const _AudioRouteSelector(),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: app.voiceUsers.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final user = app.voiceUsers[index];
                              final isMe = user.userId == app.currentUser.id;
                                return Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                  color: const Color.fromRGBO(255, 255, 255, 0.06),
                                  borderRadius: BorderRadius.circular(t.radius.md),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Avatar(
                                          label: user.name,
                                          seed: user.avatarSeed,
                                          size: 34,
                                          text: isMe ? 'من' : null,
                                        ),
                                        const SizedBox(width: 10),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(maxWidth: 200),
                                          child: Text(
                                            user.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (isMe && app.isMuted)
                                      Icon(Icons.mic_off, size: 18, color: t.colors.danger),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Material(
                                color: const Color.fromRGBO(255, 255, 255, 0.10),
                                borderRadius: BorderRadius.circular(t.radius.xl),
                                child: InkWell(
                                  onTap: ctl.toggleMuted,
                                  borderRadius: BorderRadius.circular(t.radius.xl),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    child: Center(
                                    child: Text(
                                        app.isMuted ? 'با صدا' : 'بی صدا',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: app.isMuted ? t.colors.danger : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Material(
                                color: t.colors.danger,
                                borderRadius: BorderRadius.circular(t.radius.xl),
                                child: InkWell(
                                  onTap: ctl.leaveVoice,
                                  borderRadius: BorderRadius.circular(t.radius.xl),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.call_end, size: 18, color: Colors.white),
                                        SizedBox(width: 8),
                                        Text(
                                          'قطع',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color.fromRGBO(255, 255, 255, 0.08), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFF22C55E),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'متصل به صدا',
                style: TextStyle(
                  color: Color(0xFF4ADE80),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Transform.translate(
            offset: const Offset(0, -6),
            child: Text(
              "’'<_",
              style: TextStyle(
                color: t.colors.textMuted,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioRouteSelector extends ConsumerWidget {
  const _AudioRouteSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final app = ref.watch(appControllerProvider);
    final ctl = ref.read(appControllerProvider.notifier);

    final selectedId = app.selectedVoiceOutputDeviceId;
    final match = selectedId == null ? null : app.voiceOutputDevices.where((d) => d.id == selectedId).toList();
    final label = (match != null && match.isNotEmpty)
        ? match.first.label
        : (selectedId == 'earpiece'
            ? 'Phone'
            : (selectedId == 'bluetooth'
                ? 'Bluetooth'
                : 'Speaker'));

    return Material(
      color: const Color.fromRGBO(0, 0, 0, 0.2),
      borderRadius: BorderRadius.circular(t.radius.md),
      child: InkWell(
        onTap: () {
          ctl.refreshVoiceDevices();
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: const Color.fromRGBO(15, 23, 42, 0.98),
            builder: (_) => const _AudioDeviceSheet(),
          );
        },
        borderRadius: BorderRadius.circular(t.radius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Audio: $label',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: t.colors.textMuted, fontSize: 12),
                ),
              ),
              Icon(Icons.expand_more, size: 16, color: t.colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceSelector extends ConsumerWidget {
  const _DeviceSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final ctl = ref.read(appControllerProvider.notifier);
    return Material(
      color: const Color.fromRGBO(0, 0, 0, 0.2),
      borderRadius: BorderRadius.circular(t.radius.md),
      child: InkWell(
        onTap: () {
          ctl.refreshVoiceDevices();
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: const Color.fromRGBO(15, 23, 42, 0.98),
            builder: (_) => const _AudioDeviceSheet(),
          );
        },
        borderRadius: BorderRadius.circular(t.radius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'پیش‌فرض سیستم',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: t.colors.textMuted, fontSize: 12),
                ),
              ),
              Icon(Icons.expand_more, size: 16, color: t.colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _AudioDeviceSheet extends ConsumerWidget {
  const _AudioDeviceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final app = ref.watch(appControllerProvider);
    final ctl = ref.read(appControllerProvider.notifier);
    final height = MediaQuery.sizeOf(context).height * 0.75;

    return SafeArea(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.all(t.spacing.lg),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Voice audio',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                  IconButton(
                    onPressed: () => ctl.refreshVoiceDevices(),
                    icon: const Icon(Icons.refresh, color: Colors.white70, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: [
                    Text(
                      'Output (mic + speaker)',
                      style: TextStyle(color: t.colors.textMuted, fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    _DeviceRadioList(
                      devices: app.voiceOutputDevices,
                      selectedId: app.selectedVoiceOutputDeviceId,
                      defaultLabel: null,
                      onSelected: (id) async {
                        await ctl.setVoiceOutputDevice(id);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceRadioList extends StatelessWidget {
  const _DeviceRadioList({
    required this.devices,
    required this.selectedId,
    required this.defaultLabel,
    required this.onSelected,
  });

  final List<AudioDevice> devices;
  final String? selectedId;
  final String? defaultLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    Widget tile({required String title, required String? value}) {
      final selected = value == selectedId;
      return Material(
        color: const Color.fromRGBO(255, 255, 255, 0.06),
        borderRadius: BorderRadius.circular(t.radius.md),
        child: InkWell(
          onTap: () => onSelected(value),
          borderRadius: BorderRadius.circular(t.radius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(
                  selected ? Icons.radio_button_checked : Icons.radio_button_off,
                  size: 18,
                  color: selected ? const Color(0xFF60A5FA) : Colors.white38,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (defaultLabel != null) tile(title: defaultLabel!, value: null),
        for (final d in devices) ...[
          const SizedBox(height: 8),
          tile(title: d.label, value: d.id),
        ],
      ],
    );
  }
}
