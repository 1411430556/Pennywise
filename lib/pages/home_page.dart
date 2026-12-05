import 'package:material_ui/material_ui.dart';

import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/swipe_row.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';
import 'add_page.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onOpenRecords});

  final VoidCallback onOpenRecords;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final now = DateTime.now();
    final exp = s.monthExpense(now);
    final inc = s.monthIncome(now);
    final prev = DateTime(now.year, now.month - 1);
    final prevExp = s.monthExpense(prev);
    final today = s.dayTxns(now);
    final daysLeft = Fmt.daysLeft(now) + 1;
    final used = s.monthBudget > 0 ? exp / s.monthBudget : 0.0;
    final remain = s.monthBudget - exp;
    final avg = exp / Fmt.daysInMonth(now);

    final week = Fmt.weekdays[(now.weekday - 1) % 7];
    final bookedDays = <String>{};
    for (final t in s.txns.where((t) => s.isSameMonth(t.time, now))) {
      bookedDays.add(Fmt.iso(t.time));
    }

    String cmpText = '和上月持平';
    if (prevExp > 0 && exp < prevExp) {
      cmpText = '比上月少 ${(((prevExp - exp) / prevExp) * 100).round()}%';
    } else if (prevExp > 0 && exp > prevExp) {
      cmpText = '比上月多 ${(((exp - prevExp) / prevExp) * 100).round()}%';
    }

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 8, C.pageX, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 头部
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${now.month} 月 ${now.day} 日 · 星期$week',
                      style: T.sans(C.tXs, c: C.muted).copyWith(letterSpacing: 0.7),
                    ),
                    const SizedBox(height: 5),
                    Text('今天也记一笔', style: T.display(C.t2xl, c: C.text).copyWith(height: 1.25)),
                  ],
                ),
              ),
              Container(
                width: 42,
                height: 42,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7DBC8),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD6C6B0)),
                ),
                alignment: Alignment.center,
                child: Text(s.userName.characters.first, style: T.display(C.tBase, c: const Color(0xFF7A5F45))),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 总览卡
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Fmt.monthLabel(now)} · 支出',
                        style: T.sans(C.tXs, c: C.muted).copyWith(letterSpacing: 1.4),
                      ),
                    ),
                    Seal('已记账 ${bookedDays.length} 天'),
                  ],
                ),
                const SizedBox(height: 14),
                BigAmount(exp),
                const SizedBox(height: 6),
                Row(
                  children: [
                    MiniChip(cmpText),
                    const SizedBox(width: 8),
                    Text('收入 ${Fmt.money(inc)}', style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.only(top: 14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: C.line, width: 1)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('本月预算 ${Fmt.money(s.monthBudget, symbol: true).replaceAll('.00', '')}',
                              style: T.sans(C.tXs, c: C.muted)),
                          Text('还剩 ${Fmt.money(remain < 0 ? 0 : remain)}',
                              style: T.numS(C.tXs, w: FontWeight.w500, c: C.muted)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      PennyBar(
                        value: used,
                        height: 7,
                        color: C.accent,
                      ),
                      const SizedBox(height: 9),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('已用 ${(used * 100).round()}%', style: T.sans(C.tXs, c: C.muted)),
                          Text('日均 ¥${avg.toStringAsFixed(1)}', style: T.sans(C.tXs, c: C.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 今日 / 结余
          Row(
            children: [
              Expanded(
                child: _pairCell('今日支出', Fmt.money(s.dayExpense(now)), C.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _pairCell('本月结余', Fmt.money(s.monthBalance(now)), C.accent),
              ),
            ],
          ),
          const SizedBox(height: 18),

          BigButton(
            label: '记一笔',
            icon: 'plus',
            height: 52,
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddPage()));
              setState(() {});
            },
          ),
          const SizedBox(height: 6),

          // 今天的流水
          Padding(
            padding: const EdgeInsets.only(top: 26, bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text('今天的流水', style: T.display(C.tLg, c: C.text))),
                GestureDetector(
                  onTap: widget.onOpenRecords,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                    child: Text('全部', style: T.sans(C.tXs, c: C.primaryDeep)),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xA6FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            clipBehavior: Clip.antiAlias,
            child: today.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 26),
                    child: EmptyHint(icon: 'coins', text: '今天还没有记账'),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < today.length; i++)
                        SwipeRow(
                          txn: today[i],
                          border: i != today.length - 1,
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => DetailPage(txnId: today[i].id)),
                            );
                            setState(() {});
                          },
                          onChanged: () => setState(() {}),
                          onDelete: () => setState(() {}),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          const TipBox(
            icon: 'chevron-left',
            text: '左滑记账项可置顶或删除，右滑可标记',
          ),
          const SizedBox(height: 8),
          Text('还剩 $daysLeft 天到月底', style: T.sans(C.tXs, c: C.faint)),
        ],
      ),
    );
  }

  Widget _pairCell(String k, String v, Color dot) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xC7FEF9EF),
        border: Border.all(color: C.cardBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Dot(dot, size: 6),
              const SizedBox(width: 5),
              Text(k, style: T.sans(C.tXs, c: C.muted)),
            ],
          ),
          const SizedBox(height: 5),
          Text(v, style: T.numS(C.tLg, c: C.text)),
        ],
      ),
    );
  }
}
