import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'state/controller.dart';
import 'theme/theme.dart';
import 'theme/tokens.dart';
import 'ui/auth/login.dart';
import 'ui/shell.dart';

class GreenChatApp extends ConsumerWidget {
  const GreenChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);

    final Widget home;
    if (!app.isAuthInitialized) {
      home = const _BootScreen();
    } else if (!app.isAuthenticated) {
      home = const LoginScreen();
    } else {
      home = const ChatShell();
    }

    return MaterialApp(
      title: 'Green Chat',
      debugShowCheckedModeBanner: false,
      theme: GreenChatTheme.light(),
      darkTheme: GreenChatTheme.dark(),
      themeMode: app.themeMode,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
      home: home,
    );
  }
}

class _BootScreen extends StatelessWidget {
  const _BootScreen();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.colors.bg,
      body: Center(
        child: SizedBox(
          width: 44,
          height: 44,
          child: CircularProgressIndicator(color: t.colors.accent),
        ),
      ),
    );
  }
}

