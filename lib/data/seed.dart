
import '../theme/tokens.dart';
import 'models.dart';

/// 分类 / 账户 / 定期账单的默认数据，数值与设计稿一致。
class Seed {
  Seed._();

  /// 2023 年 3 月开始记账，示例流水只含最近两个月，更早的历史用基数补齐，
  /// 让「总记账 / 记账月份」与设计稿一致。
  static const totalTxns = 1842;
  static const totalMonths = 33;
  

  static const catFood = 'food';
  static const catBus = 'bus';
  static const catShop = 'shop';
  static const catDaily = 'daily';
  static const catFun = 'fun';
  static const catStudy = 'study';
  static const catGift = 'gift';
  static const catHome = 'home';
  static const catPhone = 'phone';
  static const catOther = 'other';

  static const catSalary = 'salary';
  static const catRoyalty = 'royalty';
  static const catInvest = 'invest';
  static const catOtherIn = 'other-in';

  static const accCash = 'cash';
  static const accBank = 'bank';
  static const accWechat = 'wechat';
  static const accHuabei = 'huabei';
  static const accCredit = 'credit';
  static const accTransit = 'transit';

  static List<Category> categories() => [
        Category(id: catFood, name: '餐饮', icon: 'coffee', budget: 2000, color: C.primary, locked: true),
        Category(id: catBus, name: '交通', icon: 'bus', budget: 1200, color: C.accent, locked: true),
        Category(id: catShop, name: '购物', icon: 'shopping-cart', budget: 500, color: C.cat2),
        Category(id: catDaily, name: '日用百货', icon: 'pill', budget: 600, color: C.cat3, locked: true),
        Category(id: catFun, name: '娱乐', icon: 'music', budget: 500, color: C.cat2),
        Category(id: catStudy, name: '学习', icon: 'book', budget: 300, color: C.cat3),
        Category(id: catGift, name: '人情', icon: 'gift', budget: 800, color: C.cat3),
        Category(id: catHome, name: '居住', icon: 'home', budget: 2200, color: C.cat3, locked: true),
        Category(id: catPhone, name: '通讯', icon: 'phone', budget: 100, color: C.cat2),
        Category(id: catOther, name: '其他', icon: 'coins', budget: 0, color: C.cat4, locked: true),
        Category(id: catSalary, name: '工资', icon: 'wallet', kind: TxKind.income, color: C.accent, locked: true),
        Category(id: catRoyalty, name: '稿费', icon: 'coins', kind: TxKind.income, color: C.accent),
        Category(id: catInvest, name: '理财', icon: 'chart-pie', kind: TxKind.income, color: C.accent),
        Category(id: catOtherIn, name: '其他收入', icon: 'gift', kind: TxKind.income, color: C.accent),
      ];

  static List<Account> accounts() => [
        Account(id: accCash, name: '现金', icon: 'wallet', balance: 428.00),
        Account(id: accBank, name: '招行储蓄卡', icon: 'credit-card', balance: 24600.00, note: '尾号 4821'),
        Account(id: accWechat, name: '微信钱包', icon: 'cash', balance: 1852.00),
        Account(
          id: accHuabei,
          name: '花呗',
          icon: 'credit-card',
          balance: -5600.00,
          note: '额度 ¥8,000',
          credit: true,
          limit: 8000,
          due: 1240.00,
        ),
        Account(
          id: accCredit,
          name: '招行信用卡',
          icon: 'credit-card',
          balance: 0,
          note: '尾号 7733',
          credit: true,
          limit: 20000,
          due: 0,
        ),
      ];

  static List<Recurring> recurrings() => [
        Recurring(
          id: 'r_rent',
          name: '房租',
          amount: 2200,
          icon: 'home',
          categoryId: catHome,
          accountId: accBank,
          day: 1,
        ),
        Recurring(
          id: 'r_netease',
          name: '网易云音乐年费',
          amount: 102,
          icon: 'music',
          categoryId: catFun,
          accountId: accHuabei,
          day: 3,
          month: 12,
          yearly: true,
        ),
        Recurring(
          id: 'r_huabei',
          name: '花呗自动还款',
          amount: 1240,
          icon: 'credit-card',
          categoryId: catOther,
          accountId: accBank,
          day: 10,
          repay: true,
        ),
        Recurring(
          id: 'r_geek',
          name: '极客时间会员',
          amount: 59,
          icon: 'book',
          categoryId: catStudy,
          accountId: accWechat,
          day: 18,
          active: false,
        ),
      ];

  static const double monthBudget = 6300;
}
