import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: const AurumApp(),
    ),
  );
}

class AurumApp extends StatefulWidget {
  const AurumApp({super.key});

  @override
  State<AurumApp> createState() => _AurumAppState();
}

class _AurumAppState extends State<AurumApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Pick up new bank alerts every time the app comes back to the front.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final s = context.read<AppState>();
    if (s.ready) unawaited(s.scanSms());
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    final ready = context.select<AppState, bool>((s) => s.ready);
    return MaterialApp(
      title: 'Aurum',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        child: ready ? const Shell() : const _Splash(),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: t.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GoldText('A', style: AppText.display(96, w: FontWeight.w500))
                .animate()
                .fadeIn(duration: 700.ms)
                .scaleXY(begin: 0.85, curve: Curves.easeOutCubic),
            const SizedBox(height: 4),
            Text('AURUM',
                style: TextStyle(
                    color: t.muted, letterSpacing: 8, fontSize: 13))
                .animate()
                .fadeIn(delay: 300.ms, duration: 700.ms),
          ],
        ),
      ),
    );
  }
}
