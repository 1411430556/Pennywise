import 'package:material_ui/material_ui.dart';

/// 账目类型
enum TxKind { expense, income, transfer }

/// 分类
class Category {
  Category({
    required this.id,
    required this.name,
    required this.icon,
    this.kind = TxKind.expense,
    this.color,
    this.budget = 0,
    this.showOnHome = true,
    this.locked = false,
  });

  final String id;
  String name;
  String icon;
  TxKind kind;
  Color? color;
  double budget;
  bool showOnHome;

  /// 系统默认分类（不可删除）
  bool locked;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'kind': kind.index,
        'color': color?.toARGB32(),
        'budget': budget,
        'showOnHome': showOnHome,
        'locked': locked,
      };

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'] as String,
        name: j['name'] as String,
        icon: j['icon'] as String,
        kind: TxKind.values[j['kind'] as int? ?? 0],
        color: j['color'] == null ? null : Color(j['color'] as int),
        budget: (j['budget'] as num? ?? 0).toDouble(),
        showOnHome: j['showOnHome'] as bool? ?? true,
        locked: j['locked'] as bool? ?? false,
      );
}

/// 账户
class Account {
  Account({
    required this.id,
    required this.name,
    required this.icon,
    required this.balance,
    this.note = '',
    this.credit = false,
    this.limit = 0,
    this.due = 0,
  });

  final String id;
  String name;
  String icon;
  double balance;
  String note;

  /// 信用卡 / 花呗等负债账户
  bool credit;
  double limit;
  double due;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'balance': balance,
        'note': note,
        'credit': credit,
        'limit': limit,
        'due': due,
      };

  factory Account.fromJson(Map<String, dynamic> j) => Account(
        id: j['id'] as String,
        name: j['name'] as String,
        icon: j['icon'] as String,
        balance: (j['balance'] as num).toDouble(),
        note: j['note'] as String? ?? '',
        credit: j['credit'] as bool? ?? false,
        limit: (j['limit'] as num? ?? 0).toDouble(),
        due: (j['due'] as num? ?? 0).toDouble(),
      );
}

/// 一笔账
class Txn {
  Txn({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.accountId,
    required this.time,
    this.note = '',
    this.kind = TxKind.expense,
    this.mark,
    this.pinned = false,
  });

  final String id;
  double amount;
  String categoryId;
  String accountId;
  DateTime time;
  String note;
  TxKind kind;

  /// 'star' 标记 / 'pin' 置顶
  String? mark;
  bool pinned;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'categoryId': categoryId,
        'accountId': accountId,
        'time': time.toIso8601String(),
        'note': note,
        'kind': kind.index,
        'mark': mark,
        'pinned': pinned,
      };

  factory Txn.fromJson(Map<String, dynamic> j) => Txn(
        id: j['id'] as String,
        amount: (j['amount'] as num).toDouble(),
        categoryId: j['categoryId'] as String,
        accountId: j['accountId'] as String,
        time: DateTime.parse(j['time'] as String),
        note: j['note'] as String? ?? '',
        kind: TxKind.values[j['kind'] as int? ?? 0],
        mark: j['mark'] as String?,
        pinned: j['pinned'] as bool? ?? false,
      );
}

/// 定期账单
class Recurring {
  Recurring({
    required this.id,
    required this.name,
    required this.amount,
    required this.icon,
    required this.categoryId,
    required this.accountId,
    this.day = 1,
    this.yearly = false,
    this.month = 1,
    this.active = true,
    this.repay = false,
  });

  final String id;
  String name;
  double amount;
  String icon;
  String categoryId;
  String accountId;
  int day;
  bool yearly;
  int month;
  bool active;

  /// 还款类账单（信用卡/花呗还款），不计入「每月固定支出」
  bool repay;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'icon': icon,
        'categoryId': categoryId,
        'accountId': accountId,
        'day': day,
        'yearly': yearly,
        'month': month,
        'active': active,
        'repay': repay,
      };

  factory Recurring.fromJson(Map<String, dynamic> j) => Recurring(
        id: j['id'] as String,
        name: j['name'] as String,
        amount: (j['amount'] as num).toDouble(),
        icon: j['icon'] as String,
        categoryId: j['categoryId'] as String,
        accountId: j['accountId'] as String,
        day: j['day'] as int? ?? 1,
        yearly: j['yearly'] as bool? ?? false,
        month: j['month'] as int? ?? 1,
        active: j['active'] as bool? ?? true,
        repay: j['repay'] as bool? ?? false,
      );

  /// 下一次到期时间
  DateTime nextFrom(DateTime now) {
    if (yearly) {
      var d = DateTime(now.year, month, day);
      if (!d.isAfter(now)) d = DateTime(now.year + 1, month, day);
      return d;
    }
    var d = DateTime(now.year, now.month, day);
    if (!d.isAfter(now)) d = DateTime(now.year, now.month + 1, day);
    return d;
  }
}
