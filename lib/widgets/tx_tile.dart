import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../screens/add_transaction_sheet.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';

class TxTile extends StatelessWidget {
  const TxTile({super.key, required this.tx});
  final TxItem tx;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = context.t;
    final from = s.acc(tx.accountId);
    final isTransfer = tx.type == TxType.transfer;
    final cat = s.cat(tx.categoryId);

    final Color color = isTransfer
        ? t.gold2
        : (cat?.colorValue ?? t.muted);
    final IconData icon =
        isTransfer ? Icons.swap_horiz_rounded : iconFor(cat?.icon ?? 'other');
    final title = isTransfer
        ? 'Transfer'
        : (tx.note.isNotEmpty ? tx.note : (cat?.name ?? 'Uncategorised'));
    final sub = isTransfer
        ? '${from?.name ?? '?'} → ${s.acc(tx.toAccountId)?.name ?? '?'}'
        : '${cat?.name ?? 'Uncategorised'} · ${from?.name ?? '?'}';

    final sign = tx.type == TxType.income
        ? '+'
        : tx.type == TxType.expense
            ? '-'
            : '';
    final amountColor = tx.type == TxType.income
        ? Pal.income
        : tx.type == TxType.expense
            ? t.text
            : t.gold2;

    return Dismissible(
      key: ValueKey('tx-${tx.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Pal.expense.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Pal.expense),
      ),
      onDismissed: (_) {
        final messenger = ScaffoldMessenger.of(context);
        s.deleteTx(tx).then((removed) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: const Text('Transaction deleted'),
              action: SnackBarAction(
                label: 'UNDO',
                textColor: t.gold,
                onPressed: () => s.restoreTx(removed),
              ),
            ));
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AuCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          radius: 20,
          onTap: () => showAddTransaction(context, edit: tx),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (tx.fromSms) ...[
                          Icon(Icons.sms_rounded, size: 12, color: t.gold),
                          const SizedBox(width: 5),
                        ],
                        Expanded(
                          child: Text(sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: t.muted, fontSize: 12.5)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$sign${tx.type == TxType.income ? s.incomeMoney(tx.amount) : s.money(tx.amount)}',
                style: AppText.display(17, color: amountColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
