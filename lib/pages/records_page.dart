import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/swipe_row.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';
import 'detail_page.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key, this.onOpenStats});

  final VoidCallback? onOpenStats;

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  late DateTime _month;
  int _filter = 0; // 0 全部 1 支出 2 收入 3 转账
  final _search = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _month = DateTime(n.year, n.month);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _shift(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final all = s.monthTxns(_month);
    final q = _search.text.trim();
    final list = all.where((t) {
      if (_filter == 1 && t.kind != TxKind.expense) return false;
      if (_filter == 2 && t.kind != TxKind.income) return false;
      if (_filter == 3 && t.kind != TxKind.transfer) return false;
      if (q.isNotEmpty) {
        final c = s.categoryOf(t.categoryId);
        final a = s.accountOf(t.accountId);
        final hay = '${c?.name ?? ''}${a?.name ?? ''}${t.note}';
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    // 按天分组（保持原有顺序）
    final groups = <String, List<Txn>>{};
    final keys = <String>[];
    for (final t in list) {
      final k = Fmt.iso(t.time);
      if (!groups.containsKey(k)) {
        groups[k] = [];
        keys.add(k);
      }
      groups[k]!.add(t);
    }

    final exp = s.monthExpense(_month);
    final inc = s.monthIncome(_month);

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '明细',
            left: _searching
                ? IcoButton('x', onTap: () => setState(() {
                      _searching = false;
                      _search.clear();
                    }))
                : null,
            right: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IcoButton('search', onTap: () => setState(() => _searching = true)),
                if (widget.onOpenStats != null)
                  IcoButton('chart-pie', onTap: widget.onOpenStats),
              ],
            ),
          ),
          if (_searching)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xB3FEF9EF),
                border: Border.all(color: C.cardBorder),
                borderRadius: BorderRadius.circular(C.rMd),
              ),
              child: Row(
                children: [
                  const Tabler('search', size: 17, color: C.faint),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      autofocus: true,
                      style: T.sans(C.tSm, c: C.text),
                      cursorColor: C.accent,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: '搜索分类、账户或备注',
                        hintStyle: T.sans(C.tSm, c: C.faint),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
          // 月份切换
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IcoButton('chevron-left', onTap: () => _shift(-1)),
                SizedBox(
                  width: 110,
                  child: Text(
                    Fmt.monthLabel(_month),
                    textAlign: TextAlign.center,
                    style: T.display(C.tBase, c: C.text),
                  ),
                ),
                IcoButton('chevron-right', onTap: () => _shift(1)),
              ],
            ),
          ),
          // 三段汇总
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: C.dash), bottom: BorderSide(color: C.dash)),
            ),
            child: Row(
              children: [
                _sumCell('支出', Fmt.money(exp), C.primaryDeep, false),
                _vline(),
                _sumCell('收入', Fmt.money(inc), C.success, false),
                _vline(),
                _sumCell('结余', Fmt.money(inc - exp), C.text, true),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 筛选
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _filter = i),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _filter == i ? C.accent : const Color(0xB3FEF9EF),
                      border: Border.all(color: _filter == i ? C.accent : C.cardBorder),
                      borderRadius: BorderRadius.circular(C.rFull),
                    ),
                    child: Text(
                      ['全部', '支出', '收入', '转账'][i],
                      style: T.sans(C.tXs,
                          c: _filter == i ? C.primaryInk : C.muted,
                          w: _filter == i ? FontWeight.w600 : FontWeight.w400),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          if (keys.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: EmptyHint(icon: 'list-check', text: '这个月还没有记录'),
            ),
          for (final k in keys) ...[
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 8, left: 2, right: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(Fmt.dayLabel(groups[k]!.first.time), style: T.display(C.tMd, c: C.text)),
                  const SizedBox(width: 6),
                  Text(Fmt.daySub(groups[k]!.first.time), style: T.sans(C.tXs, c: C.faint)),
                  const Spacer(),
                  Text(
                    _daySummary(s, groups[k]!),
                    style: T.sans(C.tXs, c: C.muted),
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
              child: Column(
                children: [
                  for (var i = 0; i < groups[k]!.length; i++)
                    SwipeRow(
                      txn: groups[k]![i],
                      border: i != groups[k]!.length - 1,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => DetailPage(txnId: groups[k]![i].id)),
                        );
                        setState(() {});
                      },
                      onChanged: () => setState(() {}),
                      onDelete: () => setState(() {}),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _daySummary(Store s, List<Txn> day) {
    final e = day.where((t) => t.kind == TxKind.expense).fold<double>(0, (a, b) => a + b.amount.abs());
    final i = day.where((t) => t.kind == TxKind.income).fold<double>(0, (a, b) => a + b.amount);
    if (e > 0) return '支出 ${Fmt.money(e)}';
    if (i > 0) return '收入 ${Fmt.money(i)}';
    return '';
  }

  Widget _sumCell(String k, String v, Color color, bool bold) {
    return Expanded(
      child: Column(
        children: [
          Text(k, style: T.sans(C.tXs, c: C.muted)),
          const SizedBox(height: 4),
          Text(v, style: T.numS(C.tBase, c: color, w: bold ? FontWeight.w600 : FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _vline() => Container(width: 1, height: 26, color: C.dash);
}
