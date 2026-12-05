import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/seed.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';

/// 定期账单：设计稿 recurring.html
class RecurringPage extends StatefulWidget {
  const RecurringPage({super.key});

  @override
  State<RecurringPage> createState() => _RecurringPageState();
}

class _RecurringPageState extends State<RecurringPage> {
  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final now = DateTime.now();
    final active = s.recurrings.where((r) => r.active).toList();
    final paused = s.recurrings.where((r) => !r.active).toList();
    final monthly = s.monthlyFixed;
    final next = s.nextRecurring;

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '定期账单',
            left: IcoButton('chevron-left', onTap: () => Navigator.of(context).maybePop()),
          ),
          // 概览
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('每月固定支出',
                          style: T.sans(C.tXs, c: C.muted).copyWith(letterSpacing: 1.2)),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(Fmt.moneyShort(monthly),
                              style: T.numS(C.t2xl, c: C.text, w: FontWeight.w600)),
                          const SizedBox(width: 4),
                          Text('/ 月', style: T.sans(C.tXs, c: C.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(left: 16),
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: C.dash)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${active.length}', style: T.numS(C.t2xl, c: C.primaryDeep)),
                      const SizedBox(height: 4),
                      Text('个在跑', style: T.sans(C.tXs, c: C.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 即将到期
          if (next != null) ...[
            GestureDetector(
              onTap: () => _edit(context, next),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0x14AF5A1A),
                  border: Border.all(color: const Color(0x33AF5A1A)),
                  borderRadius: BorderRadius.circular(C.rMd),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: C.accent,
                        borderRadius: BorderRadius.circular(C.rMd),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${next.nextFrom(now).day}', style: T.numS(C.tBase, c: C.primaryInk, w: FontWeight.w600)),
                          Text('${next.nextFrom(now).month}月', style: T.sans(C.tXs, c: C.primaryInk)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(next.name, style: T.sans(C.tXs, c: C.text, w: FontWeight.w600)),
                          const SizedBox(height: 3),
                          Text(
                            '${_dueText(next, now)} · 从${s.accountOf(next.accountId)?.name ?? ''}扣',
                            style: T.sans(C.tXs, c: C.muted),
                          ),
                        ],
                      ),
                    ),
                    Text(Fmt.moneyShort(next.amount),
                        style: T.numS(C.tSm, c: C.text, w: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          // 进行中
          const GroupTitle('进行中'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                for (var i = 0; i < active.length; i++)
                  _row(s, active[i], i == active.length - 1, now),
              ],
            ),
          ),
          if (paused.isNotEmpty) ...[
            const SizedBox(height: 20),
            const GroupTitle('已暂停'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xB3FEF9EF),
                border: Border.all(color: C.cardBorder),
                borderRadius: BorderRadius.circular(C.rLg),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < paused.length; i++)
                    _row(s, paused[i], i == paused.length - 1, now),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          DashButton(label: '添加定期账单', onTap: () => _add(context)),
          const SizedBox(height: 18),
          const TipBox(
            icon: 'calendar',
            text: '到期当天会自动记一笔，也会提醒你。金额变了可以手动改，改完继续按原周期跑。',
          ),
        ],
      ),
    );
  }

  String _dueText(Recurring r, DateTime now) {
    final d = r.nextFrom(now);
    final days = d.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (days <= 0) return '就是今天';
    if (days == 1) return '明天';
    return '还有 $days 天';
  }

  Widget _row(Store s, Recurring r, bool last, DateTime now) {
    final cat = s.categoryOf(r.categoryId);
    final off = !r.active;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _edit(context, r),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: C.dash)),
        ),
        child: Row(
          children: [
            Opacity(opacity: off ? 0.5 : 1, child: IcoBox(r.icon, size: 40, radius: 12, iconSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: T.sans(C.tSm,
                                c: off ? C.muted : C.text, w: FontWeight.w500)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0x1F396955),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(r.yearly ? '每年' : '每月',
                            style: T.sans(C.tXs, c: const Color(0xFF307A4F))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${r.yearly ? '每年 ${r.month} 月 ${r.day} 日' : '每月 ${r.day} 日'} · ${s.accountOf(r.accountId)?.name ?? ''} · ${r.repay ? '还款' : (cat?.name ?? '')}',
                    style: T.sans(C.tXs, c: C.muted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.money(-r.amount),
                    style: T.numS(C.tSm, c: off ? C.muted : C.text, w: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  off ? '已暂停' : _nextLabel(r, now),
                  style: T.sans(C.tXs, c: C.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _nextLabel(Recurring r, DateTime now) {
    final d = r.nextFrom(now);
    final days = DateTime(d.year, d.month, d.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    if (r.yearly) return '下次 ${d.year} 年';
    if (days <= 7) return '还有 $days 天';
    return '下次 ${d.month} 月 ${d.day} 日';
  }

  void _edit(BuildContext context, Recurring r) {
    final s = Store.i;
    final name = TextEditingController(text: r.name);
    final amount = TextEditingController(text: r.amount.toStringAsFixed(2));
    final day = TextEditingController(text: '${r.day}');
    showSheet<void>(context, StatefulBuilder(
      builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(title: r.name),
            const SizedBox(height: 12),
            _fld(name, '名称'),
            const SizedBox(height: 10),
            _fld(amount, '金额', num: true),
            const SizedBox(height: 10),
            _fld(day, '每月几号', num: true),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: BigButton(
                    label: r.active ? '暂停' : '恢复',
                    color: C.surface2,
                    fg: C.text,
                    onTap: () async {
                      r.active = !r.active;
                      await s.persist();
                      if (ctx.mounted) Navigator.of(ctx).pop();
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
                      r.name = name.text.trim().isEmpty ? r.name : name.text.trim();
                      r.amount = double.tryParse(amount.text) ?? r.amount;
                      final d = int.tryParse(day.text);
                      if (d != null && d >= 1 && d <= 28) r.day = d;
                      await s.persist();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      setState(() {});
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () async {
                s.recurrings.removeWhere((x) => x.id == r.id);
                await s.persist();
                if (ctx.mounted) Navigator.of(ctx).pop();
                setState(() {});
              },
              child: Text('删除这条定期账单', style: T.sans(C.tSm, c: C.over)),
            ),
          ],
        ),
      ),
    )).then((_) => setState(() {}));
  }

  void _add(BuildContext context) {
    final s = Store.i;
    final name = TextEditingController();
    final amount = TextEditingController();
    final day = TextEditingController(text: '1');
    showSheet<void>(context, Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '添加定期账单'),
          const SizedBox(height: 12),
          _fld(name, '名称'),
          const SizedBox(height: 10),
          _fld(amount, '金额', num: true),
          const SizedBox(height: 10),
          _fld(day, '每月几号', num: true),
          const SizedBox(height: 14),
          BigButton(
            label: '添加',
            onTap: () async {
              if (name.text.trim().isEmpty) return;
              s.addRecurring(Recurring(
                id: s.newId(),
                name: name.text.trim(),
                amount: double.tryParse(amount.text) ?? 0,
                icon: 'calendar',
                categoryId: Seed.catHome,
                accountId: s.defaultAccountId,
                day: int.tryParse(day.text) ?? 1,
              ));
              await s.persist();
              if (context.mounted) Navigator.of(context).pop();
              setState(() {});
            },
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }

  Widget _fld(TextEditingController c, String hint, {bool num = false}) {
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
