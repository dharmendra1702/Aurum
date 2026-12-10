import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'add_transaction_sheet.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'more_screen.dart';
import 'transactions_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  void _go(int i) {
    if (i == index) return;
    HapticFeedback.selectionClick();
    setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pages = <Widget>[
      HomeScreen(onSeeAll: () => _go(1)),
      const TransactionsScreen(),
      const InsightsScreen(),
      const MoreScreen(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: t.surface,
        systemNavigationBarIconBrightness:
            dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        extendBody: true,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                      begin: const Offset(0, 0.02), end: Offset.zero)
                  .animate(anim),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(index), child: pages[index]),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: PressScale(
          onTap: () {
            HapticFeedback.lightImpact();
            showAddTransaction(context);
          },
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: context.t.grad,
              boxShadow: [
                BoxShadow(
                  color: context.t.gold.withValues(alpha: 0.38),
                  blurRadius: 26,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded,
                color: Color(0xFF1A1405), size: 34),
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(
                begin: 1,
                end: 1.04,
                duration: 2200.ms,
                curve: Curves.easeInOut),
        bottomNavigationBar: BottomAppBar(
          color: t.surface,
          surfaceTintColor: Colors.transparent,
          shape: const CircularNotchedRectangle(),
          notchMargin: 9,
          height: 70,
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              _NavItem(Icons.grid_view_rounded, 'Home', index == 0, () => _go(0)),
              _NavItem(Icons.receipt_long_rounded, 'Activity', index == 1,
                  () => _go(1)),
              const SizedBox(width: 64),
              _NavItem(Icons.donut_large_rounded, 'Insights', index == 2,
                  () => _go(2)),
              _NavItem(Icons.menu_rounded, 'More', index == 3, () => _go(3)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.icon, this.label, this.selected, this.onTap);
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    context.select<AppState, String>((s) => s.language); // relabel on change
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1,
              duration: const Duration(milliseconds: 220),
              child: Icon(icon, size: 24, color: selected ? t.gold : t.muted),
            ),
            const SizedBox(height: 3),
            Text(tr(label),
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? t.gold : t.muted)),
          ],
        ),
      ),
    );
  }
}
