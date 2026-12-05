import 'package:material_ui/material_ui.dart';

import '../data/seed.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';
import 'accounts_page.dart';
import 'budget_page.dart';
import 'categories_page.dart';
import 'export_page.dart';
import 'recurring_page.dart';
import 'settings_page.dart';

/// 我的：设计稿 me.html
class MePage extends StatefulWidget {
  const MePage({super.key});

  @override
  State<MePage> createState() => _MePageState();
}

class _MePageState extends State<MePage> {
  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final now = DateTime.now();

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(title: '我的', right: IcoButton('settings', onTap: () => _open(const SettingsPage()))),
          // 名片
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7DBC8),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD6C6B0)),
                  ),
                  alignment: Alignment.center,
                  child: Text(s.userName.characters.first,
                      style: T.display(C.t2xl, c: const Color(0xFF7A5F45))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.userName, style: T.display(C.tLg, c: C.text)),
                      const SizedBox(height: 4),
                      Text('从 ${s.userSince}开始记账', style: T.sans(C.tXs, c: C.muted)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(left: 14),
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: C.dash)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${s.streakDays} 天', style: T.numS(C.tLg, c: C.primaryDeep)),
                      const SizedBox(height: 2),
                      Text('连续记账', style: T.sans(C.tXs, c: C.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 三个数字
          Row(
            children: [
              _mini('总记账', Fmt.thousands(Seed.totalTxns)),
              const SizedBox(width: 10),
              _mini('记账月份', '${Seed.totalMonths}'),
              const SizedBox(width: 10),
              _mini('总资产', Fmt.moneyShort(s.totalAssets)),
            ],
          ),
          const SizedBox(height: 20),
          // 账户
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                for (var i = 0; i < s.accounts.length; i++)
                  ItRow(
                    icon: s.accounts[i].icon,
                    label: s.accounts[i].name,
                    sub: s.accounts[i].credit && s.accounts[i].due > 0
                        ? '本期应还 ${Fmt.moneyShort(s.accounts[i].due)}'
                        : (s.accounts[i].note.isEmpty ? null : s.accounts[i].note),
                    value: Fmt.money(s.accounts[i].balance),
                    last: i == s.accounts.length - 1,
                    onTap: () => _open(const AccountsPage()),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const GroupTitle('预算与计划'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                ItRow(
                  icon: 'chart-pie',
                  label: '本月预算',
                  value: '已用 ${((s.monthExpense(now) / (s.monthBudget == 0 ? 1 : s.monthBudget)) * 100).round()}%',
                  onTap: () => _open(const BudgetPage()),
                ),
                ItRow(
                  icon: 'calendar',
                  label: '定期账单',
                  value: '${s.activeRecurringCount} 个在跑 / ${Fmt.moneyShort(s.monthlyFixed)} 每月',
                  onTap: () => _open(const RecurringPage()),
                ),
                ItRow(
                  icon: 'list-check',
                  label: '分类管理',
                  value: '${s.expenseCats.length + s.incomeCats.length} 个',
                  last: true,
                  onTap: () => _open(const CategoriesPage()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const GroupTitle('其他'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                ItRow(
                  icon: 'wallet',
                  label: '导出数据',
                  value: 'CSV / 图片',
                  onTap: () => _open(const ExportPage()),
                ),
                ItRow(
                  icon: 'bell',
                  label: '每日提醒',
                  last: false,
                  trailing: PennySwitch(
                    value: s.dailyReminder,
                    onChanged: (v) async {
                      s.setPref(() => s.dailyReminder = v);
                      setState(() {});
                    },
                  ),
                  onTap: () async {
                    s.setPref(() => s.dailyReminder = !s.dailyReminder);
                    setState(() {});
                  },
                ),
                ItRow(
                  icon: 'settings',
                  label: '设置',
                  last: true,
                  onTap: () => _open(const SettingsPage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mini(String k, String v) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xB3FEF9EF),
          border: Border.all(color: C.cardBorder),
          borderRadius: BorderRadius.circular(C.rMd),
        ),
        child: Column(
          children: [
            Text(k, style: T.sans(C.tXs, c: C.muted)),
            const SizedBox(height: 4),
            Text(v, style: T.numS(C.tMd, c: C.text, w: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)).then((_) {
      if (mounted) setState(() {});
    });
  }
}
