import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'tracking_screen.dart';

/// Three short steps on first launch.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  final _name = TextEditingController();
  int _i = 0;

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    _page.nextPage(
        duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  Future<void> _finish() async {
    final s = context.read<AppState>();
    if (_name.text.trim().isNotEmpty) await s.setName(_name.text);
    await s.setOnboarded();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = context.t;
    const currencies = ['₹', '\$', '€', '£', '¥', 'AED ', 'S\$', '฿'];

    Widget page(Widget child) => Padding(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 20),
          child: child,
        );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _page,
                onPageChanged: (v) => setState(() => _i = v),
                children: [
                  page(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GoldText('Aurum', style: AppText.display(54))
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.1),
                      const SizedBox(height: 10),
                      Text('Know where it goes.',
                          style: AppText.display(24, color: t.muted)),
                      const SizedBox(height: 34),
                      for (final e in const [
                        [Icons.lock_rounded, 'Private. Everything stays on your phone.'],
                        [Icons.insights_rounded, 'Clear insights, budgets and goals.'],
                        if (kSmsEnabled)
                          [Icons.sms_rounded, 'Optional SMS tracking, parsed on the device.'],
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(children: [
                            Icon(e[0] as IconData, color: t.gold),
                            const SizedBox(width: 14),
                            Expanded(child: Text(e[1] as String)),
                          ]),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms)
                            .slideX(begin: 0.05),
                    ],
                  )),
                  page(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Make it yours', style: AppText.display(34)),
                      const SizedBox(height: 22),
                      TextField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            const InputDecoration(hintText: 'Your name (optional)'),
                      ),
                      const SizedBox(height: 22),
                      Text('CURRENCY',
                          style: TextStyle(
                              color: t.muted,
                              fontSize: 11,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final c in currencies)
                          AuChip(
                              label: c.trim(),
                              selected: s.currency == c,
                              onTap: () => s.setCurrency(c)),
                      ]),
                      const SizedBox(height: 22),
                      Text('COLOUR THEME',
                          style: TextStyle(
                              color: t.muted,
                              fontSize: 11,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final p in AppPalette.values)
                          AuChip(
                              label: p.label,
                              color: p.tokens(true).gold,
                              selected: s.palette == p,
                              onTap: () => s.setPalette(p)),
                      ]),
                    ],
                  )),
                  page(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('How do you want to track?',
                          style: AppText.display(32)),
                      const SizedBox(height: 8),
                      Text('You can change this any time in Settings.',
                          style: TextStyle(color: t.muted)),
                      const SizedBox(height: 22),
                      AuCard(
                        onTap: () async {
                          await s.setTrackMode('manual');
                          await _finish();
                        },
                        child: const Row(children: [
                          Icon(Icons.edit_note_rounded, size: 30),
                          SizedBox(width: 14),
                          Expanded(
                              child: Text('Manual only\nYou add every entry yourself.',
                                  style: TextStyle(height: 1.4))),
                        ]),
                      ),
                      if (kSmsEnabled) const SizedBox(height: 12),
                      if (kSmsEnabled)
                      AuCard(
                        borderColor: t.gold.withValues(alpha: 0.5),
                        onTap: () async {
                          await _finish();
                          if (!context.mounted) return;
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => const TrackingScreen()));
                        },
                        child: Row(children: [
                          Icon(Icons.sms_rounded, size: 30, color: t.gold),
                          const SizedBox(width: 14),
                          const Expanded(
                              child: Text(
                                  'SMS + manual\nDetect bank and UPI messages, you review them.',
                                  style: TextStyle(height: 1.4))),
                        ]),
                      ),
                    ],
                  )),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
              child: Row(
                children: [
                  for (var k = 0; k < 3; k++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(right: 6),
                      width: _i == k ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _i == k ? t.gold : t.line,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  const Spacer(),
                  if (_i < 2)
                    SizedBox(
                      width: 150,
                      child: GoldButton(label: 'Next', onTap: _next),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
