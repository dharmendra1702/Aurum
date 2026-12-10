import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Manual rates for accounts that use a different currency.
class ExchangeRatesScreen extends StatelessWidget {
  const ExchangeRatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = context.t;
    final cur = s.foreignCurrencies;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: t.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(tr('Exchange rates'), style: AppText.display(24)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
              'Your main currency is ${s.currency.trim()}. Give each other currency its value in ${s.currency.trim()}, and totals add everything up correctly.',
              style: TextStyle(color: t.muted, height: 1.4)),
          const SizedBox(height: 18),
          if (cur.isEmpty)
            const EmptyState(
              icon: Icons.currency_exchange_rounded,
              title: 'No other currencies',
              subtitle:
                  'Set a different currency on an account and it will appear here.',
            )
          else
            for (final c in cur)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RateRow(currency: c),
              ),
        ],
      ),
    );
  }
}

class _RateRow extends StatefulWidget {
  const _RateRow({required this.currency});
  final String currency;

  @override
  State<_RateRow> createState() => _RateRowState();
}

class _RateRowState extends State<_RateRow> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    final r = context.read<AppState>().rates[widget.currency];
    _c = TextEditingController(text: r == null ? '' : r.toString());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final t = context.t;
    return AuCard(
      child: Row(
        children: [
          Text('1 ${widget.currency.trim()} =',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: _c,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (v) {
                final d = double.tryParse(v.trim());
                if (d != null && d > 0) s.setRate(widget.currency, d);
              },
              decoration: InputDecoration(hintText: 'rate'),
            ),
          ),
          const SizedBox(width: 10),
          Text(s.currency.trim(), style: TextStyle(color: t.muted)),
        ],
      ),
    );
  }
}
