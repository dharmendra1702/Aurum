import 'dart:async';

import 'package:flutter/material.dart';
import '../services/screen_secure.dart';
import '../theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db.dart';
import '../models/models.dart';
import '../services/sms_parser.dart';
import '../services/sms_reader.dart';
import '../utils/format.dart';

class MonthPoint {
  final DateTime month;
  final double income;
  final double expense;
  const MonthPoint(this.month, this.income, this.expense);
}

class AppState extends ChangeNotifier {
  final AppDb _db = AppDb();
  late SharedPreferences _prefs;

  bool ready = false;
  List<Account> accounts = [];
  List<Category> categories = [];
  List<TxItem> txs = [];
  List<Budget> budgets = [];
  List<Goal> goals = [];
  List<Recurring> recurring = [];
  List<PendingTx> pending = [];

  /// Merchant (lower-case) -> category id, learned from the user's choices.
  Map<String, int> rules = {};

  String currency = '₹';
  String userName = '';
  bool hideBalance = false;
  ThemeMode themeMode = ThemeMode.dark;
  AppPalette palette = AppPalette.gold;

  // SMS tracking: 'unset' (not chosen yet) | 'manual' | 'sms'
  String trackMode = 'unset';
  bool appLock = false;
  int lockSecs = 0; // 0 = lock as soon as the app is left
  bool smsAuto = false; // add confident matches without asking
  int smsCursor = 0; // newest message already looked at (epoch millis)
  int lastScanAt = 0;
  int lastScanFound = 0;
  bool scanning = false;

  bool get smsOn => trackMode == 'sms';

  // ───────────────────────── lifecycle ─────────────────────────

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    currency = _prefs.getString('currency') ?? '₹';
    userName = _prefs.getString('name') ?? '';
    hideBalance = _prefs.getBool('hide') ?? false;
    themeMode = ThemeMode
        .values[_prefs.getInt('theme') ?? ThemeMode.dark.index];
    palette = AppPalette.values[
        (_prefs.getInt('palette') ?? 0).clamp(0, AppPalette.values.length - 1)];
    trackMode = _prefs.getString('trackMode') ?? 'unset';
    smsAuto = _prefs.getBool('smsAuto') ?? false;
    appLock = _prefs.getBool('lock') ?? false;
    lockSecs = _prefs.getInt('lockSecs') ?? 0;
    smsCursor = _prefs.getInt('smsCursor') ?? 0;
    lastScanAt = _prefs.getInt('lastScanAt') ?? 0;
    lastScanFound = _prefs.getInt('lastScanFound') ?? 0;
    if (!(_prefs.getBool('seeded') ?? false)) {
      await _seed();
      await _prefs.setBool('seeded', true);
    }
    await _load();
    await runRecurring();
    ready = true;
    notifyListeners();
    unawaited(scanSms());
  }

  Future<void> _seed() async {
    const expense = <List<Object>>[
      ['Food & Dining', 'food', 0xFFE07A5F],
      ['Groceries', 'groceries', 0xFF81B29A],
      ['Transport', 'transport', 0xFF6C9BD2],
      ['Fuel', 'fuel', 0xFFE9A23B],
      ['Shopping', 'shopping', 0xFFD98BB0],
      ['Bills', 'bills', 0xFF5BC0BE],
      ['Rent', 'rent', 0xFF9B8AE0],
      ['Health', 'health', 0xFFEF6F7B],
      ['Entertainment', 'entertainment', 0xFFF2CC8F],
      ['Travel', 'travel', 0xFF7FB7BE],
      ['Education', 'education', 0xFFB5C99A],
      ['Subscriptions', 'subscriptions', 0xFFC08497],
      ['Gifts', 'gifts', 0xFFD4AF37],
      ['Other', 'other', 0xFF8E8A80],
    ];
    const income = <List<Object>>[
      ['Salary', 'salary', 0xFF58D6A1],
      ['Freelance', 'freelance', 0xFF5BC0BE],
      ['Investments', 'investment', 0xFFD4AF37],
      ['Interest', 'interest', 0xFF81B29A],
      ['Gifts', 'gifts', 0xFFD98BB0],
      ['Other', 'other', 0xFF8E8A80],
    ];
    for (final e in expense) {
      await _db.insert(
        'categories',
        Category(
                name: e[0] as String,
                icon: e[1] as String,
                color: e[2] as int,
                isIncome: false)
            .toMap(),
      );
    }
    for (final e in income) {
      await _db.insert(
        'categories',
        Category(
                name: e[0] as String,
                icon: e[1] as String,
                color: e[2] as int,
                isIncome: true)
            .toMap(),
      );
    }
    await _db.insert(
      'accounts',
      const Account(name: 'Cash', kind: 'cash', initial: 0, color: 0xFFD4AF37)
          .toMap(),
    );
  }

  Future<void> _load() async {
    accounts = (await _db.all('accounts')).map(Account.fromMap).toList();
    categories = (await _db.all('categories')).map(Category.fromMap).toList();
    txs = (await _db.all('transactions')).map(TxItem.fromMap).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    budgets = (await _db.all('budgets')).map(Budget.fromMap).toList();
    goals = (await _db.all('goals')).map(Goal.fromMap).toList();
    recurring = (await _db.all('recurring')).map(Recurring.fromMap).toList();
    pending = (await _db.all('pending')).map(PendingTx.fromMap).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    rules = {
      for (final r in await _db.all('merchant_rules'))
        r['merchant'] as String: r['category_id'] as int,
    };
  }

  Future<void> _reload() async {
    await _load();
    notifyListeners();
  }

  // ───────────────────────── lookups ─────────────────────────

  Account? acc(int? id) => accounts.where((a) => a.id == id).firstOrNull;
  Category? cat(int? id) => categories.where((c) => c.id == id).firstOrNull;

  List<Category> categoriesFor(bool income) =>
      categories.where((c) => c.isIncome == income).toList();

  String money(double v, {bool compact = false, bool mask = true}) {
    if (hideBalance && mask) return '$currency ••••';
    return Fmt.money(v, currency, compact: compact);
  }

  // ───────────────────────── calculations ─────────────────────────

  static bool sameMonth(int ms, DateTime m) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return d.year == m.year && d.month == m.month;
  }

  double balanceOf(Account a) {
    var b = a.initial;
    for (final t in txs) {
      switch (t.type) {
        case TxType.income:
          if (t.accountId == a.id) b += t.amount;
        case TxType.expense:
          if (t.accountId == a.id) b -= t.amount;
        case TxType.transfer:
          if (t.accountId == a.id) b -= t.amount;
          if (t.toAccountId == a.id) b += t.amount;
      }
    }
    return b;
  }

  double get totalBalance =>
      accounts.fold(0.0, (sum, a) => sum + balanceOf(a));

  List<TxItem> inMonth(DateTime m) =>
      txs.where((t) => sameMonth(t.date, m)).toList();

  double total(TxType type, DateTime month) => txs
      .where((t) => t.type == type && sameMonth(t.date, month))
      .fold(0.0, (s, t) => s + t.amount);

  /// Expense totals keyed by category id (-1 = uncategorised).
  Map<int, double> spentByCategory(DateTime month) {
    final out = <int, double>{};
    for (final t in txs) {
      if (t.type != TxType.expense || !sameMonth(t.date, month)) continue;
      final k = t.categoryId ?? -1;
      out[k] = (out[k] ?? 0) + t.amount;
    }
    return out;
  }

  List<double> dailySpend(DateTime month) {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final out = List<double>.filled(days, 0);
    for (final t in txs) {
      if (t.type != TxType.expense || !sameMonth(t.date, month)) continue;
      out[t.dateTime.day - 1] += t.amount;
    }
    return out;
  }

  List<MonthPoint> monthly(int n) {
    final now = DateTime.now();
    return [
      for (var i = n - 1; i >= 0; i--)
        () {
          final m = DateTime(now.year, now.month - i);
          return MonthPoint(
              m, total(TxType.income, m), total(TxType.expense, m));
        }(),
    ];
  }

  double spentFor(Budget b, DateTime month) {
    final by = spentByCategory(month);
    if (b.categoryId == null) return by.values.fold(0.0, (s, v) => s + v);
    return by[b.categoryId] ?? 0;
  }

  static DateTime nextDate(DateTime d, String every) {
    switch (every) {
      case 'daily':
        return DateTime(d.year, d.month, d.day + 1, d.hour, d.minute);
      case 'weekly':
        return DateTime(d.year, d.month, d.day + 7, d.hour, d.minute);
      default:
        final y = d.month == 12 ? d.year + 1 : d.year;
        final m = d.month == 12 ? 1 : d.month + 1;
        final last = DateUtils.getDaysInMonth(y, m);
        return DateTime(y, m, d.day > last ? last : d.day, d.hour, d.minute);
    }
  }

  // ───────────────────────── transactions ─────────────────────────

  Future<void> addTx(TxItem t) async {
    await _db.insert('transactions', t.toMap());
    await _reload();
  }

  Future<void> updateTx(TxItem t) async {
    await _db.update('transactions', t.toMap());
    await _reload();
  }

  /// Removes from memory first so a Dismissible leaves the tree immediately.
  Future<TxItem> deleteTx(TxItem t) async {
    txs.removeWhere((x) => x.id == t.id);
    notifyListeners();
    await _db.delete('transactions', t.id!);
    return t;
  }

  Future<void> restoreTx(TxItem t) async {
    await _db.insert('transactions', t.toMap());
    await _reload();
  }

  // ───────────────────────── accounts / categories ─────────────────────────

  Future<void> saveAccount(Account a) async {
    if (a.id == null) {
      await _db.insert('accounts', a.toMap());
    } else {
      await _db.update('accounts', a.toMap());
    }
    await _reload();
  }

  Future<void> deleteAccount(int id) async {
    await _db.deleteWhere(
        'transactions', 'account_id = ? OR to_account_id = ?', [id, id]);
    await _db.deleteWhere('recurring', 'account_id = ?', [id]);
    await _db.detachPendingAccount(id);
    await _db.delete('accounts', id);
    await _reload();
  }

  Future<int> saveCategory(Category c) async {
    final id = await _db.insert('categories', c.toMap());
    await _reload();
    return id;
  }

  // ───────────────────────── budgets / goals / recurring ─────────────────────────

  Future<void> saveBudget(Budget b) async {
    // One budget per category (or one overall).
    final existing =
        budgets.where((x) => x.categoryId == b.categoryId).firstOrNull;
    final row = Budget(id: existing?.id, categoryId: b.categoryId, cap: b.cap);
    if (existing == null) {
      await _db.insert('budgets', row.toMap());
    } else {
      await _db.update('budgets', row.toMap());
    }
    await _reload();
  }

  Future<void> deleteBudget(int id) async {
    await _db.delete('budgets', id);
    await _reload();
  }

  Future<void> saveGoal(Goal g) async {
    if (g.id == null) {
      await _db.insert('goals', g.toMap());
    } else {
      await _db.update('goals', g.toMap());
    }
    await _reload();
  }

  Future<void> deleteGoal(int id) async {
    await _db.delete('goals', id);
    await _reload();
  }

  Future<void> contribute(Goal g, double amount) =>
      saveGoal(g.copyWith(
          saved: (g.saved + amount).clamp(0.0, double.infinity).toDouble()));

  Future<void> addRecurring(Recurring r) async {
    await _db.insert('recurring', r.toMap());
    await _load();
    await runRecurring();
  }

  Future<void> deleteRecurring(int id) async {
    await _db.delete('recurring', id);
    await _reload();
  }

  /// Posts every recurring transaction that has come due.
  Future<void> runRecurring() async {
    final now = DateTime.now();
    var changed = false;
    for (final r in List<Recurring>.from(recurring)) {
      var next = DateTime.fromMillisecondsSinceEpoch(r.next);
      var guard = 0;
      var moved = false;
      while (!next.isAfter(now) && guard < 400) {
        await _db.insert(
          'transactions',
          TxItem(
            type: r.type,
            amount: r.amount,
            accountId: r.accountId,
            categoryId: r.categoryId,
            note: r.note,
            date: next.millisecondsSinceEpoch,
          ).toMap(),
        );
        next = nextDate(next, r.every);
        guard++;
        moved = true;
      }
      if (moved) {
        await _db.update(
            'recurring', r.copyWith(next: next.millisecondsSinceEpoch).toMap());
        changed = true;
      }
    }
    if (changed) await _load();
    notifyListeners();
  }

  // ───────────────────────── settings ─────────────────────────

  Future<void> setCurrency(String c) async {
    currency = c;
    await _prefs.setString('currency', c);
    notifyListeners();
  }

  Future<void> setName(String n) async {
    userName = n.trim();
    await _prefs.setString('name', userName);
    notifyListeners();
  }

  Future<void> setHide(bool v) async {
    hideBalance = v;
    await _prefs.setBool('hide', v);
    notifyListeners();
  }

  Future<void> setAppLock(bool v) async {
    appLock = v;
    await _prefs.setBool('lock', v);
    await ScreenSecure.set(v);
    notifyListeners();
  }

  Future<void> setLockSecs(int v) async {
    lockSecs = v;
    await _prefs.setInt('lockSecs', v);
    notifyListeners();
  }

  Future<void> setPalette(AppPalette p) async {
    palette = p;
    await _prefs.setInt('palette', p.index);
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode m) async {
    themeMode = m;
    await _prefs.setInt('theme', m.index);
    notifyListeners();
  }

  // ───────────────────────── SMS tracking ─────────────────────────

  Future<void> setTrackMode(String mode) async {
    trackMode = mode;
    await _prefs.setString('trackMode', mode);
    notifyListeners();
  }

  Future<void> setSmsAuto(bool v) async {
    smsAuto = v;
    await _prefs.setBool('smsAuto', v);
    notifyListeners();
  }

  /// Switches SMS tracking on (permission must already be granted).
  /// [lookbackDays] of 0 means "only messages that arrive from now on".
  /// Returns how many transactions were detected.
  Future<int> enableSms({required int lookbackDays}) async {
    smsCursor = DateTime.now()
        .subtract(Duration(days: lookbackDays))
        .millisecondsSinceEpoch;
    await _prefs.setInt('smsCursor', smsCursor);
    await setTrackMode('sms');
    return scanSms();
  }

  Account? _matchAccount(String? last4) {
    if (last4 != null) {
      final hit = accounts.where((a) => a.hint == last4).firstOrNull;
      if (hit != null) return hit;
    }
    return accounts.length == 1 ? accounts.first : null;
  }

  int? _categoryFor(ParsedSms p) {
    final learned = rules[p.merchant.toLowerCase()];
    if (learned != null && cat(learned) != null) return learned;
    Category? pick(String name) => categories
        .where((c) => c.isIncome == p.isIncome && c.name == name)
        .firstOrNull;
    return (pick(p.categoryHint) ?? pick('Other'))?.id;
  }

  /// Reads new bank/UPI messages, parses them on-device and either adds them
  /// (auto mode, confident match) or queues them for review.
  Future<int> scanSms() async {
    if (!smsOn || scanning || !SmsReader.supported) return 0;
    if (!await SmsReader.hasPermission()) return 0;
    scanning = true;
    notifyListeners();
    var added = 0;
    try {
      final msgs = await SmsReader.readInbox(since: smsCursor);
      msgs.sort((a, b) => a.date.compareTo(b.date));
      final seen = await _db.seenHashes();
      final fresh = <String>[];
      var newest = smsCursor;

      for (final m in msgs) {
        final ms = m.date.millisecondsSinceEpoch;
        if (ms > newest) newest = ms;
        final p = SmsParser.parse(sender: m.sender, body: m.body, date: m.date);
        if (p == null || seen.contains(p.hash)) continue;

        final acc = _matchAccount(p.last4);
        final catId = _categoryFor(p);
        if (smsAuto && p.confident && acc != null) {
          await _db.insert(
            'transactions',
            TxItem(
              type: p.isIncome ? TxType.income : TxType.expense,
              amount: p.amount,
              accountId: acc.id!,
              categoryId: catId,
              note: p.merchant,
              date: ms,
              fromSms: true,
            ).toMap(),
          );
        } else {
          await _db.insert(
            'pending',
            PendingTx(
              isIncome: p.isIncome,
              amount: p.amount,
              merchant: p.merchant,
              accountId: acc?.id,
              categoryId: catId,
              last4: p.last4,
              bank: p.bank,
              date: ms,
              hash: p.hash,
            ).toMap(),
          );
        }
        fresh.add(p.hash);
        added++;
      }

      await _db.markSeen(fresh);
      smsCursor = newest;
      lastScanAt = DateTime.now().millisecondsSinceEpoch;
      lastScanFound = added;
      await _prefs.setInt('smsCursor', smsCursor);
      await _prefs.setInt('lastScanAt', lastScanAt);
      await _prefs.setInt('lastScanFound', lastScanFound);
      await _load();
    } finally {
      scanning = false;
      notifyListeners();
    }
    return added;
  }

  Future<void> acceptPending(PendingTx p) async {
    if (accounts.isEmpty) return;
    // Never trust a stored account id: it may belong to a deleted account.
    final valid = acc(p.accountId) != null;
    final tx = p.toTx(valid ? p.accountId! : accounts.first.id!);
    await _db.insert('transactions', tx.toMap());
    await finishPending(p, tx);
  }

  /// Adds every pending item whose account is known; the rest need a choice.
  Future<void> acceptAllPending() async {
    for (final p in List<PendingTx>.from(pending)) {
      if (p.accountId == null && accounts.length > 1) continue;
      await acceptPending(p);
    }
  }

  /// Call after a pending item has become a real transaction [tx].
  /// Learns the merchant's category and the account's last-4 digits.
  Future<void> finishPending(PendingTx p, TxItem tx) async {
    if (p.id != null) await _db.delete('pending', p.id!);
    if (tx.categoryId != null && tx.type != TxType.transfer) {
      await _db.insert('merchant_rules', {
        'merchant': p.merchant.toLowerCase(),
        'category_id': tx.categoryId,
      });
    }
    final a = acc(tx.accountId);
    if (a != null && p.last4 != null && (a.hint == null || a.hint!.isEmpty)) {
      await _db.update('accounts', a.withHint(p.last4).toMap());
    }
    await _reload();
  }

  Future<void> ignorePending(PendingTx p) async {
    if (p.id != null) await _db.delete('pending', p.id!);
    await _reload();
  }

  Future<void> ignoreAllPending() async {
    await _db.clearTable('pending');
    await _reload();
  }

  Future<void> resetLearning() async {
    await _db.clearTable('merchant_rules');
    await _reload();
  }

  // ───────────────────────── backup / restore ─────────────────────────

  Map<String, dynamic> snapshot() => {
        'app': 'aurum',
        'version': 1,
        'exported': DateTime.now().toIso8601String(),
        'settings': {'currency': currency, 'name': userName},
        'accounts': accounts.map((e) => e.toMap()).toList(),
        'categories': categories.map((e) => e.toMap()).toList(),
        'transactions': txs.map((e) => e.toMap()).toList(),
        'budgets': budgets.map((e) => e.toMap()).toList(),
        'goals': goals.map((e) => e.toMap()).toList(),
        'recurring': recurring.map((e) => e.toMap()).toList(),
        'merchant_rules': [
          for (final e in rules.entries)
            {'merchant': e.key, 'category_id': e.value},
        ],
      };

  Future<void> restore(Map<String, dynamic> data) async {
    if (data['app'] != 'aurum') {
      throw const FormatException('This is not an Aurum backup.');
    }
    final rows = <String, List<Map<String, Object?>>>{
      for (final t in AppDb.tables)
        t: ((data[t] as List?) ?? const [])
            .map((e) => Map<String, Object?>.from(e as Map))
            .toList(),
    };
    await _db.replaceAll(rows);
    // Detections refer to the old accounts and categories; drop them.
    await _db.clearTable('pending');
    final s = data['settings'];
    if (s is Map) {
      currency = (s['currency'] as String?) ?? currency;
      userName = (s['name'] as String?) ?? userName;
      await _prefs.setString('currency', currency);
      await _prefs.setString('name', userName);
    }
    await _prefs.setBool('seeded', true);
    await _reload();
  }

  Future<void> eraseAll() async {
    await _db.replaceAll({});
    await _db.clearTable('pending');
    await _seed();
    await _prefs.setBool('seeded', true);
    await _reload();
  }
}
