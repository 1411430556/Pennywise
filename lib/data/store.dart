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
      txns = _seedTxns(DateTime.now());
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

  /// 首次启动的示例流水，数值与设计稿一致（按「今天」相对生成）。
  static List<Txn> _seedTxns(DateTime now) {
    DateTime at(int daysAgo, int h, int m) {
      final d = now.subtract(Duration(days: daysAgo));
      return DateTime(d.year, d.month, d.day, h, m);
    }

    var n = 0;
    Txn t(int daysAgo, int h, int m, double amount, String cat, String acc, String note) => Txn(
          id: 'seed${n++}',
          amount: amount,
          categoryId: cat,
          accountId: acc,
          time: at(daysAgo, h, m),
          note: note,
          kind: amount > 0 ? TxKind.income : TxKind.expense,
        );

    return [
      // 今天 12/5 · 支出 168.50（3 条）
      t(0, 9, 12, -18.00, Seed.catFood, Seed.accWechat, '瑞幸咖啡'),
      t(0, 8, 36, -4.00, Seed.catBus, Seed.accWechat, '地铁 2 号线'),
      t(0, 7, 20, -146.50, Seed.catDaily, Seed.accBank, '盒马鲜生'),
      // 昨天 12/4 · 支出 2,346.50（3 条）
      t(1, 19, 40, -2200.00, Seed.catHome, Seed.accBank, '房租'),
      t(1, 15, 2, 1200.00, Seed.catRoyalty, Seed.accBank, '稿费到账'),
      t(1, 11, 15, -146.50, Seed.catOther, Seed.accCash, '药房'),
      // 12/3 · 支出 482.00（2 条）
      t(2, 20, 30, -380.00, Seed.catGift, Seed.accWechat, '朋友生日礼物'),
      t(2, 12, 0, -102.00, Seed.catFun, Seed.accHuabei, '网易云音乐年费'),
      // 12/2 · 支出 462.40
      t(3, 12, 20, -32.00, Seed.catFood, Seed.accWechat, '楼下面馆'),
      t(3, 18, 5, -286.40, Seed.catDaily, Seed.accBank, '超市采购'),
      t(3, 9, 0, -46.00, Seed.catBus, Seed.accWechat, '打车'),
      t(3, 14, 30, -98.00, Seed.catFun, Seed.accWechat, '电影票'),
      // 12/1 · 支出 827.10 + 工资
      t(4, 10, 0, -100.00, Seed.catPhone, Seed.accWechat, '话费充值'),
      t(4, 16, 40, -527.10, Seed.catShop, Seed.accHuabei, '冬装'),
      t(4, 8, 50, -200.00, Seed.catFood, Seed.accWechat, '同事聚餐'),
      t(4, 9, 30, 11600.00, Seed.catSalary, Seed.accBank, '工资到账'),
      // 11/13–11/30 共 18 天，合计 4,870.50：用于「比上月少 12%」与连续记账 23 天
      t(5, 9, 0, -1200.00, Seed.catHome, Seed.accBank, '房租'),
      t(6, 12, 30, -380.00, Seed.catFood, Seed.accWechat, '火锅'),
      t(7, 18, 10, -256.00, Seed.catDaily, Seed.accBank, '超市'),
      t(8, 12, 20, -320.00, Seed.catFood, Seed.accWechat, '日料'),
      t(9, 8, 40, -180.00, Seed.catBus, Seed.accWechat, '打车'),
      t(10, 15, 0, -420.00, Seed.catShop, Seed.accHuabei, '运动鞋'),
      t(11, 8, 30, -96.00, Seed.catBus, Seed.accWechat, '地铁充值'),
      t(12, 12, 10, -260.00, Seed.catFood, Seed.accBank, '午餐'),
      t(13, 20, 0, -150.00, Seed.catFun, Seed.accWechat, '电影票'),
      t(14, 17, 30, -300.00, Seed.catDaily, Seed.accBank, '日用品'),
      t(15, 12, 0, -220.00, Seed.catFood, Seed.accWechat, '外卖'),
      t(16, 9, 20, -120.00, Seed.catBus, Seed.accWechat, '打车'),
      t(17, 12, 40, -180.00, Seed.catFood, Seed.accBank, '面馆'),
      t(18, 19, 0, -240.00, Seed.catDaily, Seed.accBank, '超市'),
      t(19, 12, 15, -160.00, Seed.catFood, Seed.accWechat, '快餐'),
      t(20, 16, 30, -140.00, Seed.catFun, Seed.accWechat, '视频会员'),
      t(21, 12, 5, -200.00, Seed.catFood, Seed.accBank, '聚餐'),
      t(22, 10, 0, -48.50, Seed.catOther, Seed.accCash, '快递'),
    ];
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
    txns = _seedTxns(DateTime.now());
    categories = Seed.categories();
    accounts = Seed.accounts();
    recurrings = Seed.recurrings();
    monthBudget = Seed.monthBudget;
    persist();
    notifyListeners();
  }

  String newId() => 't${DateTime.now().microsecondsSinceEpoch}';
}
