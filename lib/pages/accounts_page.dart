import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';

/// 账户：设计稿 accounts.html
class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final now = DateTime.now();
    final assets = s.totalAssets;
    final debt = s.totalDebt;
    final funds = s.accounts.where((a) => !a.credit).toList();
    final credits = s.accounts.where((a) => a.credit).toList();

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '账户',
            left: IcoButton('chevron-left', onTap: () => Navigator.of(context).maybePop()),
          ),
          HeroCard(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('我的净资产', style: T.sans(C.tXs, c: C.muted).copyWith(letterSpacing: 1.2)),
                const SizedBox(height: 8),
                BigAmount(s.netWorth, size: C.t3xl),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: C.dash)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Dot(C.accent),
                              const SizedBox(width: 5),
                              Text('资产', style: T.sans(C.tXs, c: C.muted)),
                            ]),
                            const SizedBox(height: 4),
                            Text(Fmt.money(assets),
                                style: T.numS(C.tMd, c: C.text, w: FontWeight.w600)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Dot(C.primary),
                              const SizedBox(width: 5),
                              Text('负债', style: T.sans(C.tXs, c: C.muted)),
                            ]),
                            const SizedBox(height: 4),
                            Text(Fmt.money(-debt),
                                style: T.numS(C.tMd, c: C.primaryDeep, w: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const GroupTitle('资金账户'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                for (var i = 0; i < funds.length; i++)
                  _accRow(s, funds[i], i == funds.length - 1, assets, now),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const GroupTitle('信用与负债'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                for (var i = 0; i < credits.length; i++)
                  _accRow(s, credits[i], i == credits.length - 1, assets, now),
              ],
            ),
          ),
          const SizedBox(height: 18),
          DashButton(label: '添加账户', onTap: () => _addAccount(context)),
          const SizedBox(height: 18),
          const TipBox(
            icon: 'wallet',
            text: '余额按初始金额加记账流水计算，信用卡与花呗记为负债。',
          ),
        ],
      ),
    );
  }

  Widget _accRow(Store s, Account a, bool last, double assets, DateTime now) {
    final share = assets > 0 && !a.credit ? (a.balance / assets * 100) : null;
    final monthSpend = s.txns
        .where((t) => t.accountId == a.id && t.kind == TxKind.expense && s.isSameMonth(t.time, now))
        .fold<double>(0, (x, y) => x + y.amount.abs());
    final monthCount = s.txns
        .where((t) => t.accountId == a.id && t.kind == TxKind.expense && s.isSameMonth(t.time, now))
        .length;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _editAccount(context, a),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: C.dash)),
        ),
        child: Row(
          children: [
            IcoBox(a.icon, size: 40, radius: 12, iconSize: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(a.name, style: T.sans(C.tSm, c: C.text, w: FontWeight.w500)),
                      if (a.note.isNotEmpty) ...[
                        const SizedBox(width: 5),
                        Text(a.note, style: T.sans(C.tXs, c: C.faint)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    a.credit
                        ? (a.due > 0
                            ? '本期应还 ${Fmt.moneyShort(a.due)}'
                            : '本月支出 ${Fmt.moneyShort(monthSpend)} · 已还清')
                        : '本月支出 ${Fmt.moneyShort(monthSpend)} · $monthCount 笔',
                    style: T.sans(C.tXs, c: C.muted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Fmt.money(a.balance),
                  style: T.numS(C.tSm, c: a.credit ? C.primaryDeep : C.text, w: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  a.credit
                      ? '可用额度 ${Fmt.moneyShort(a.limit + a.balance)}'
                      : '占总资产 ${share?.toStringAsFixed(1) ?? '0'}%',
                  style: T.sans(C.tXs, c: C.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addAccount(BuildContext context) {
    final s = Store.i;
    final name = TextEditingController();
    showSheet<void>(context, StatefulBuilder(
      builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader(title: '添加账户'),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              autofocus: true,
              style: T.sans(C.tSm, c: C.text),
              cursorColor: C.accent,
              decoration: InputDecoration(
                hintText: '账户名称',
                hintStyle: T.sans(C.tSm, c: C.faint),
                filled: true,
                fillColor: C.surface2,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(C.rMd), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            BigButton(
              label: '添加',
              onTap: () async {
                if (name.text.trim().isEmpty) return;
                s.accounts.add(Account(
                  id: s.newId(),
                  name: name.text.trim(),
                  icon: 'wallet',
                  balance: 0,
                ));
                await s.persist();
                if (ctx.mounted) Navigator.of(ctx).pop();
                setState(() {});
              },
            ),
          ],
        ),
      ),
    )).then((_) => setState(() {}));
  }

  void _editAccount(BuildContext context, Account a) {
    final s = Store.i;
    final name = TextEditingController(text: a.name);
    final bal = TextEditingController(text: a.balance.toStringAsFixed(2));
    showSheet<void>(context, Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(title: a.name),
          const SizedBox(height: 12),
          _field(name, '账户名称'),
          const SizedBox(height: 10),
          _field(bal, '当前余额', num: true),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: BigButton(
                  label: '删除',
                  color: C.surface2,
                  fg: C.over,
                  onTap: () async {
                    s.accounts.removeWhere((x) => x.id == a.id);
                    await s.persist();
                    if (context.mounted) Navigator.of(context).pop();
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: BigButton(
                  label: '保存',
                  onTap: () async {
                    a.name = name.text.trim().isEmpty ? a.name : name.text.trim();
                    a.balance = double.tryParse(bal.text) ?? a.balance;
                    await s.persist();
                    if (context.mounted) Navigator.of(context).pop();
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }

  Widget _field(TextEditingController c, String hint, {bool num = false}) {
    return TextField(
      controller: c,
      keyboardType: num ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: T.sans(C.tSm, c: C.text),
      cursorColor: C.accent,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: T.sans(C.tSm, c: C.faint),
        filled: true,
        fillColor: C.surface2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(C.rMd), borderSide: BorderSide.none),
      ),
    );
  }
}
