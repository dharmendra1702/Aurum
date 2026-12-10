import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'accounts_screen.dart';
import 'budgets_screen.dart';
import 'categories_screen.dart';
import 'exchange_rates_screen.dart';
import 'loans_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'tracking_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = context.t;

    Widget item(IconData icon, String title, String sub, Widget page, int i) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AuCard(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => page)),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: t.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: t.gold),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(title),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 3),
                      Text(sub,
                          style: TextStyle(color: t.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: t.muted),
              ],
            ),
          ).animate().fadeIn(delay: (80 + i * 70).ms).slideY(begin: 0.06),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 22),
            child: Row(
              children: [
                GoldText('Aurum', style: AppText.display(34)),
                const Spacer(),
                Text(s.currency.trim(),
                    style: AppText.display(22, color: t.muted)),
              ],
            ),
          ),
          item(Icons.account_balance_wallet_rounded, 'Accounts',
              '${s.accounts.length} account${s.accounts.length == 1 ? '' : 's'}',
              const AccountsScreen(), 0),
          item(Icons.pie_chart_rounded, 'Budgets',
              'Monthly limits by category', const BudgetsScreen(), 1),
          item(Icons.flag_rounded, 'Goals', 'Save towards what matters',
              const BudgetsScreen(initialTab: 1), 2),
          item(Icons.event_repeat_rounded, 'Planned payments',
              'Bills and income, automatic or ask-first',
              const BudgetsScreen(initialTab: 2), 3),
          item(Icons.category_rounded, 'Categories',
              'Edit icons, colours and names', const CategoriesScreen(), 4),
          item(Icons.currency_exchange_rounded, 'Exchange rates',
              s.foreignCurrencies.isEmpty
                  ? 'For accounts in other currencies'
                  : '${s.foreignCurrencies.length} other currenc${s.foreignCurrencies.length == 1 ? 'y' : 'ies'}',
              const ExchangeRatesScreen(), 4),
          item(Icons.handshake_rounded, 'Loans',
              s.loans.isEmpty
                  ? 'Money you lent or borrowed'
                  : '${s.loans.length} loan${s.loans.length == 1 ? '' : 's'}',
              const LoansScreen(), 4),
          item(Icons.search_rounded, 'Reports & search',
              'Find anything, filter and total it', const ReportsScreen(), 5),
          item(
              Icons.sms_rounded,
              'Tracking',
              s.trackMode == 'sms'
                  ? 'SMS + manual${s.pending.isEmpty ? '' : ' · ${s.pending.length} to review'}'
                  : s.trackMode == 'manual'
                      ? 'Manual only'
                      : 'Choose manual or SMS',
              const TrackingScreen(),
              6),
          item(Icons.tune_rounded, 'Settings',
              'Currency, theme, backup and export', const SettingsScreen(), 7),
        ],
      ),
    );
  }
}
