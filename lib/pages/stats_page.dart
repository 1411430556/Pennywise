import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';

/// 统计：设计稿 stats.html
class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  int _period = 1; // 0 周 1 月 2 年
  late DateTime _anchor = DateTime.now();
  late DateTime _week = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final now = _anchor;

    final List<Txn> scope;
    if (_period == 1) {
      scope = s.txns.where((t) => s.isSameMonth(t.time, now)).toList();
    } else if (_period == 0) {
      final start = _week.subtract(Duration(days: _week.weekday - 1));
      final from = DateTime(start.year, start.month, start.day);
      final to = from.add(const Duration(days: 7));
      scope = s.txns.where((t) => !t.time.isBefore(from) && t.time.isBefore(to)).toList();
    } else {
      scope = s.txns.where((t) => t.time.year == now.year).toList();
    }

    final expense = scope.where((t) => t.kind == TxKind.expense).fold<double>(0, (a, b) => a + b.amount.abs());
    final count = scope.where((t) => t.kind == TxKind.expense).length;

    // 分类占比
    final byCat = <String, double>{};
    for (final t in scope.where((t) => t.kind == TxKind.expense)) {
      byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount.abs();
    }
    final rank = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    const palette = [C.accent, C.success, C.cat2, C.cat3, C.cat4];
    final top = rank.take(4).toList();
    final restTotal = rank.skip(4).fold<double>(0, (a, b) => a + b.value);
    final segments = <({double value, Color color})>[
      for (var i = 0; i < top.length; i++) (value: top[i].value, color: palette[i % palette.length]),
      if (restTotal > 0) (value: restTotal, color: C.cat4),
    ];

    // 七日柱
    final bars = <({String label, double value, bool now})>[];
    for (var i = 6; i >= 0; i--) {
      final d = _period == 0
          ? _week.subtract(Duration(days: _week.weekday - 1)).add(Duration(days: 6 - i))
          : now.subtract(Duration(days: i));
      final v = s.txns
          .where((t) => t.kind == TxKind.expense && s.isSameDay(t.time, d))
          .fold<double>(0, (a, b) => a + b.amount.abs());
      final isToday = s.isSameDay(d, DateTime.now());
      bars.add((label: isToday ? '今天' : Fmt.weekdays[(d.weekday - 1) % 7], value: v, now: isToday));
    }
    final maxBar = bars.fold<double>(1, (a, b) => math.max(a, b.value));

    final periodLabel = _period == 0
        ? '${Fmt.monthShort(_week)}第${((_week.day - 1) ~/ 7) + 1}周'
        : (_period == 1 ? Fmt.monthLabel(now) : '${now.year} 年');
    final daySpan = _period == 1 ? Fmt.daysInMonth(now) : 7;
    final dailyAvg = expense / daySpan;

    // 环比（仅月视图）
    final prev = DateTime(now.year, now.month - 1);
    final prevExpense = s.txns
        .where((t) => t.kind == TxKind.expense && s.isSameMonth(t.time, prev))
        .fold<double>(0, (a, b) => a + b.amount.abs());
    final diff = prevExpense - expense;
    final pct = prevExpense == 0 ? 0 : (diff / prevExpense * 100).round();

    // 最近 7 天日均
    final weekSum = bars.fold<double>(0, (a, b) => a + b.value);

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '统计',
            right: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IcoButton('chevron-left', onTap: () => _shift(-1)),
                IcoButton('chevron-right', onTap: () => _shift(1)),
              ],
            ),
          ),
          // 周期切换
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: C.surface2,
              borderRadius: BorderRadius.circular(C.rFull),
            ),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _period = i),
                      child: Container(
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _period == i ? C.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(C.rFull),
                          boxShadow: _period == i ? C.shadowSm : null,
                        ),
                        child: Text(
                          ['周', '月', '年'][i],
                          style: T.sans(C.tXs,
                              c: _period == i ? C.text : C.muted,
                              w: _period == i ? FontWeight.w600 : FontWeight.w400),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 总额
          HeroCard(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$periodLabel · 总支出',
                    style: T.sans(C.tXs, c: C.muted).copyWith(letterSpacing: 1.2)),
                const SizedBox(height: 8),
                BigAmount(expense, size: C.t3xl),
                const SizedBox(height: 10),
                Row(
                  children: [
                    MiniChip('$count 笔'),
                    const SizedBox(width: 8),
                    Text('日均 ¥${dailyAvg.toStringAsFixed(1)}', style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
                if (_period == 1 && prevExpense > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      MiniChip(diff >= 0 ? '↓ $pct%' : '↑ ${-pct}%',
                          color: diff >= 0 ? C.success : C.primaryDeep),
                      const SizedBox(width: 8),
                      Text(
                        diff >= 0
                            ? '比上月少花 ${Fmt.money(diff)}'
                            : '比上月多花 ${Fmt.money(-diff)}',
                        style: T.sans(C.tXs, c: C.muted),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 分类占比
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('钱花在哪', style: T.display(C.tMd, c: C.text)),
                    const Spacer(),
                    Text('共 $count 笔', style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
                const SizedBox(height: 14),
                if (segments.isEmpty)
                  const SizedBox(height: 60, child: Center(child: Text('暂无数据')))
                else
                  Row(
                    children: [
                      Donut(
                        segments: segments,
                        size: 132,
                        stroke: 15,
                        gap: 2,
                        trackColor: const Color(0xFFE7DBC8),
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${((top.isEmpty ? 0 : top.first.value / (expense == 0 ? 1 : expense)) * 100).round()}%',
                              style: T.numS(C.tLg, c: C.text, w: FontWeight.w600),
                            ),
                            Text(
                              top.isEmpty ? '—' : (s.categoryOf(top.first.key)?.name ?? ''),
                              style: T.sans(C.tXs, c: C.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          children: [
                            for (var i = 0; i < segments.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        color: segments[i].color,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        i < top.length ? (s.categoryOf(top[i].key)?.name ?? '其他') : '其他 ${rank.length - 4} 类',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.sans(C.tXs, c: C.text),
                                      ),
                                    ),
                                    Text(
                                      '${((segments[i].value / (expense == 0 ? 1 : expense)) * 100).round()}%',
                                      style: T.sans(C.tXs, c: C.muted),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 七日
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('这七天', style: T.display(C.tMd, c: C.text)),
                    const Spacer(),
                    Text('日均 ${Fmt.money(weekSum / 7)}', style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final b in bars)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  width: 22,
                                  height: math.max(4, 92 * b.value / maxBar),
                                  decoration: BoxDecoration(
                                    color: b.now ? C.accent : const Color(0xFFE7DBC8),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(6),
                                      topRight: Radius.circular(6),
                                      bottomLeft: Radius.circular(3),
                                      bottomRight: Radius.circular(3),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  b.label,
                                  style: T.sans(C.tXs,
                                      c: b.now ? C.primaryDeep : C.faint,
                                      w: b.now ? FontWeight.w600 : FontWeight.w400),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 排行
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('花得最多的', style: T.display(C.tMd, c: C.text)),
                    const Spacer(),
                    Text(_period == 1 ? '本月' : (_period == 0 ? '本周' : '本年'),
                        style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
                const SizedBox(height: 14),
                if (rank.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: EmptyHint(icon: 'chart-pie', text: '还没有支出记录'),
                  ),
                for (var i = 0; i < math.min(5, rank.length); i++)
                  _rankRow(s, rank[i], i, scope),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _shift(int d) {
    setState(() {
      if (_period == 1) {
        _anchor = DateTime(_anchor.year, _anchor.month + d);
      } else if (_period == 0) {
        _week = _week.add(Duration(days: 7 * d));
      } else {
        _anchor = DateTime(_anchor.year + d, _anchor.month);
      }
    });
  }

  Widget _rankRow(Store s, MapEntry<String, double> e, int i, List<Txn> scope) {
    final cat = s.categoryOf(e.key);
    final total = scope
        .where((t) => t.kind == TxKind.expense && t.categoryId == e.key)
        .fold<double>(0, (a, b) => a + b.amount.abs());
    final cnt = scope.where((t) => t.kind == TxKind.expense && t.categoryId == e.key).length;
    final ratio = total == 0 ? 0.0 : e.value / total;
    return Padding(
      padding: EdgeInsets.only(bottom: i == 4 ? 0 : 14),
      child: Row(
        children: [
          IcoBox(cat?.icon ?? 'other', size: 38, radius: 11, iconSize: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: Text(cat?.name ?? '其他', style: T.sans(C.tXs, c: C.text, w: FontWeight.w500))),
                    Text(Fmt.moneyShort(e.value), style: T.numS(C.tXs, c: C.text, w: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(C.rFull),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE7DBC8),
                    valueColor: const AlwaysStoppedAnimation(C.accent),
                  ),
                ),
                const SizedBox(height: 5),
                Text('$cnt 笔 · 平均 ${Fmt.money(e.value / (cnt == 0 ? 1 : cnt))}',
                    style: T.sans(C.tXs, c: C.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
