import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'seed.dart';

/// 全局数据仓库：本地持久化（shared_preferences + JSON），ChangeNotifier 驱动界面。
class Store extends ChangeNotifier {
  Store._();
  static final Store i = Store._();

  static const _kData = 'pennywise.data.v1';
  static const _kPrefs = 'pennywise.prefs.v1';

  List<Category> categories = Seed.categories();
  List<Account> accounts = Seed.accounts();
  List<Txn> txns = [];
  List<Recurring> recurrings = Seed.recurrings();

  double monthBudget = Seed.monthBudget;
  String userName = '林小满';
  String userSince = '2023 年 3 月';

  // 设置项
  bool dailyReminder = true;
  String reminderTime = '21:30';
  bool overBudgetAlert = true;
  String defaultAccountId = Seed.accWechat;
  String defaultCategoryId = Seed.catFood;
  int monthStartDay = 1;
  bool exportWithNote = true;
  String currency = '人民币 ¥';

  bool loaded = false;

  /// 数据锚点：首次启动时按「今天」生成示例流水。
  DateTime get now => DateTime.now();

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kData);
    if (raw == null) {
      loaded = true;
      await persist();
    } else {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      categories = (j['categories'] as List).map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
      accounts = (j['accounts'] as List).map((e) => Account.fromJson(e as Map<String, dynamic>)).toList();
      txns = (j['txns'] as List).map((e) => Txn.fromJson(e as Map<String, dynamic>)).toList();
      recurrings = (j['recurrings'] as List).map((e) => Recurring.fromJson(e as Map<String, dynamic>)).toList();
      monthBudget = (j['monthBudget'] as num?)?.toDouble() ?? Seed.monthBudget;
      final p = sp.getString(_kPrefs);
      if (p != null) {
        final pj = jsonDecode(p) as Map<String, dynamic>;
        dailyReminder = pj['dailyReminder'] as bool? ?? true;
        reminderTime = pj['reminderTime'] as String? ?? '21:30';
        overBudgetAlert = pj['overBudgetAlert'] as bool? ?? true;
        defaultAccountId = pj['defaultAccountId'] as String? ?? Seed.accWechat;
        defaultCategoryId = pj['defaultCategoryId'] as String? ?? Seed.catFood;
        monthStartDay = pj['monthStartDay'] as int? ?? 1;
        exportWithNote = pj['exportWithNote'] as bool? ?? true;
      }
      loaded = true;
    }
    notifyListeners();
  }

  Future<void> persist() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      _kData,
      jsonEncode({
        'categories': categories.map((e) => e.toJson()).toList(),
        'accounts': accounts.map((e) => e.toJson()).toList(),
        'txns': txns.map((e) => e.toJson()).toList(),
        'recurrings': recurrings.map((e) => e.toJson()).toList(),
        'monthBudget': monthBudget,
      }),
    );
    await sp.setString(
      _kPrefs,
      jsonEncode({
        'dailyReminder': dailyReminder,
        'reminderTime': reminderTime,
        'overBudgetAlert': overBudgetAlert,
        'defaultAccountId': defaultAccountId,
        'defaultCategoryId': defaultCategoryId,
        'monthStartDay': monthStartDay,
        'exportWithNote': exportWithNote,
      }),
    );
  }

  // ── 查询 ───────────────────────────────────────────────
  Category? categoryOf(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Account? accountOf(String id) {
    for (final a in accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  Txn? txnOf(String id) {
    for (final t in txns) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<Category> get expenseCats => categories.where((c) => c.kind == TxKind.expense).toList();
  List<Category> get incomeCats => categories.where((c) => c.kind == TxKind.income).toList();

  bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  bool isSameMonth(DateTime a, DateTime b) => a.year == b.year && a.month == b.month;

  /// 某月的流水，按时间倒序（置顶的排最前）。
  List<Txn> monthTxns(DateTime month) {
    final list = txns.where((t) => isSameMonth(t.time, month)).toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    final pinned = list.where((t) => t.pinned).toList();
    final rest = list.where((t) => !t.pinned).toList();
    return [...pinned, ...rest];
  }

  List<Txn> dayTxns(DateTime day) =>
      txns.where((t) => isSameDay(t.time, day)).toList()..sort((a, b) => b.time.compareTo(a.time));

  List<Txn> recentTxns(int n) {
    final list = [...txns]..sort((a, b) => b.time.compareTo(a.time));
    return list.take(n).toList();
  }

  double monthExpense(DateTime m) => txns
      .where((t) => isSameMonth(t.time, m) && t.kind == TxKind.expense)
      .fold(0.0, (s, t) => s + t.amount.abs());

  double monthIncome(DateTime m) => txns
      .where((t) => isSameMonth(t.time, m) && t.kind == TxKind.income)
      .fold(0.0, (s, t) => s + t.amount.abs());

  double monthBalance(DateTime m) => monthIncome(m) - monthExpense(m);

  double dayExpense(DateTime d) => txns
      .where((t) => isSameDay(t.time, d) && t.kind == TxKind.expense)
      .fold(0.0, (s, t) => s + t.amount.abs());

  int monthCount(DateTime m) => txns.where((t) => isSameMonth(t.time, m)).length;

  /// 某分类在某月的支出合计。
  double catSpent(String catId, [DateTime? month]) {
    final m = month ?? DateTime.now();
    return txns
        .where((t) => t.categoryId == catId && isSameMonth(t.time, m) && t.kind == TxKind.expense)
        .fold(0.0, (s, t) => s + t.amount.abs());
  }

  int catCount(String catId, [DateTime? month]) {
    final m = month ?? DateTime.now();
    return txns.where((t) => t.categoryId == catId && isSameMonth(t.time, m)).length;
  }

  /// 连续记账天数（从今天往回数，允许断在今天）。
  int get streakDays {
    final days = txns.map((t) => DateTime(t.time.year, t.time.month, t.time.day)).toSet();
    var d = DateTime.now();
    var n = 0;
    if (!days.contains(DateTime(d.year, d.month, d.day))) {
      d = d.subtract(const Duration(days: 1));
    }
    while (days.contains(DateTime(d.year, d.month, d.day))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  String exportJson() => jsonEncode({
        'categories': categories.map((e) => e.toJson()).toList(),
        'accounts': accounts.map((e) => e.toJson()).toList(),
        'txns': txns.map((e) => e.toJson()).toList(),
        'recurrings': recurrings.map((e) => e.toJson()).toList(),
        'monthBudget': monthBudget,
      });

  /// 分类支出排行（降序）。
  List<({Category cat, double amount, int count})> catRank(DateTime m) {
    final rows = <({Category cat, double amount, int count})>[];
    for (final c in expenseCats) {
      final amt = catSpent(c.id, m);
      if (amt > 0) rows.add((cat: c, amount: amt, count: catCount(c.id, m)));
    }
    rows.sort((a, b) => b.amount.compareTo(a.amount));
    return rows;
  }

  double get totalAssets => accounts.where((a) => !a.credit).fold(0.0, (s, a) => s + a.balance);
  double get totalDebt => accounts.where((a) => a.credit).fold(0.0, (s, a) => s + a.balance.abs());
  double get netWorth => totalAssets - totalDebt;

  /// 累计记账笔数（全部流水）。
  int get totalTxnCount => txns.length;

  /// 累计记账月份数（有流水的自然月，含本月）。
  int get totalMonthCount {
    if (txns.isEmpty) return 0;
    final months = txns.map((t) => t.time.year * 12 + t.time.month).toSet();
    return months.length;
  }

  double get monthlyFixed => recurrings.where((r) => r.active && !r.repay).fold(0.0, (s, r) => s + r.amount);
  int get activeRecurringCount => recurrings.where((r) => r.active).length;

  /// 最近一笔即将到期的定期账单
  Recurring? get nextRecurring {
    Recurring? best;
    DateTime? bestTime;
    for (final r in recurrings.where((r) => r.active)) {
      final d = r.nextFrom(now);
      if (bestTime == null || d.isBefore(bestTime)) {
        bestTime = d;
        best = r;
      }
    }
    return best;
  }

  // ── 修改 ───────────────────────────────────────────────
  void addTxn(Txn t) {
    txns.add(t);
    persist();
    notifyListeners();
  }

  void updateTxn(Txn t) {
    final i = txns.indexWhere((e) => e.id == t.id);
    if (i >= 0) txns[i] = t;
    persist();
    notifyListeners();
  }

  void removeTxn(String id) {
    txns.removeWhere((t) => t.id == id);
    persist();
    notifyListeners();
  }

  void setMark(Txn t, String? mark) {
    t.mark = mark;
    persist();
    notifyListeners();
  }

  void setPinned(Txn t, bool v) {
    t.pinned = v;
    t.mark = v ? 'pin' : (t.mark == 'pin' ? null : t.mark);
    persist();
    notifyListeners();
  }

  void saveCategory(Category c) {
    final i = categories.indexWhere((e) => e.id == c.id);
    if (i >= 0) {
      categories[i] = c;
    } else {
      categories.add(c);
    }
    persist();
    notifyListeners();
  }

  void removeCategory(String id) {
    categories.removeWhere((c) => c.id == id);
    persist();
    notifyListeners();
  }

  void setMonthBudget(double v) {
    monthBudget = v;
    persist();
    notifyListeners();
  }

  void toggleRecurring(Recurring r, bool v) {
    r.active = v;
    persist();
    notifyListeners();
  }

  void addRecurring(Recurring r) {
    recurrings.add(r);
    persist();
    notifyListeners();
  }

  void updateAccount(Account a) {
    final i = accounts.indexWhere((e) => e.id == a.id);
    if (i >= 0) accounts[i] = a;
    persist();
    notifyListeners();
  }

  void setPref(void Function() change) {
    change();
    persist();
    notifyListeners();
  }

  Future<void> clearAll() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
    txns = [];
    categories = Seed.categories();
    accounts = Seed.accounts();
    recurrings = Seed.recurrings();
    monthBudget = Seed.monthBudget;
    persist();
    notifyListeners();
  }

  String newId() => 't${DateTime.now().microsecondsSinceEpoch}';
}
