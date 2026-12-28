import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/controller.dart';
import 'drawer.dart';
import 'chat.dart';
import 'voice.dart';

class ChatShell extends ConsumerWidget {
  const ChatShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    return Scaffold(
      // In RTL, `drawer` opens from the right (start side).
      drawer: const GreenDrawer(),
      body: Builder(
        builder: (scaffoldContext) => Stack(
          children: [
            ChatScreen(
              onMenuPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
            ),
            if (app.isVoicePanelOpen) const VoicePanelOverlay(),
          ],
        ),
      ),
    );
  }
}
