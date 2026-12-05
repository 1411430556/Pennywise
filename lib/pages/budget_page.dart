import 'package:material_ui/material_ui.dart';

import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';

/// 预算：设计稿 budget.html
class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final now = DateTime.now();
    final spent = s.monthExpense(now);
    final budget = s.monthBudget;
    final used = budget == 0 ? 0.0 : spent / budget;
    final left = budget - spent;
    final daysLeft = Fmt.daysLeft(now) + 1;
    final perDay = daysLeft == 0 ? 0.0 : left / daysLeft;
    final cats = s.expenseCats.where((c) => c.budget > 0).toList();

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '预算',
            left: IcoButton('chevron-left', onTap: () => Navigator.of(context).maybePop()),
          ),
          HeroCard(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('${now.month} 月总预算',
                        style: T.sans(C.tXs, c: C.muted).copyWith(letterSpacing: 1.2)),
                    const Spacer(),
                    Text('还剩 $daysLeft 天', style: T.sans(C.tXs, c: C.primaryDeep)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(Fmt.moneyShort(spent), style: T.numS(C.t3xl, c: C.text, w: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Text('已花 / 预算 ${Fmt.money(budget)}', style: T.sans(C.tSm, c: C.muted)),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(C.rFull),
                  child: LinearProgressIndicator(
                    value: used.clamp(0.0, 1.0),
                    minHeight: 12,
                    backgroundColor: const Color(0xFFE7DBC8),
                    valueColor: AlwaysStoppedAnimation(left < 0 ? C.overBar : C.accent),
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('已用 ${(used * 100).round()}%', style: T.sans(C.tXs, c: C.muted)),
                    Text(
                      left < 0 ? '已超 ¥${(-left).toStringAsFixed(2)}' : '还能花 ${Fmt.money(left)}',
                      style: T.sans(C.tXs,
                          c: left < 0 ? C.primaryDeep : C.text, w: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('日均 ¥${(spent / Fmt.daysInMonth(now)).toStringAsFixed(1)}', style: T.sans(C.tXs, c: C.muted)),
                    Text('按剩余天数每天可用 ¥${perDay.toStringAsFixed(1)}',
                        style: T.sans(C.tXs, c: C.text, w: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                for (var i = 0; i < cats.length; i++)
                  _budgetRow(s, cats[i].id, cats[i].name, cats[i].icon, cats[i].budget,
                      i == cats.length - 1),
              ],
            ),
          ),
          const SizedBox(height: 16),
          BigButton(label: '调整预算', onTap: () => _editBudget(context)),
          const SizedBox(height: 18),
          const TipBox(
            icon: 'chart-pie',
            text: '预算按自然月计算，分类预算超出后会变红提醒。',
          ),
        ],
      ),
    );
  }

  Widget _budgetRow(Store s, String id, String name, String icon, double budget, bool last) {
    final spent = s.catSpent(id);
    final ratio = budget == 0 ? 0.0 : spent / budget;
    final over = spent > budget;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: C.dash)),
      ),
      child: Row(
        children: [
          IcoBox(icon, size: 38, radius: 11, iconSize: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: Text(name, style: T.sans(C.tXs, c: C.text, w: FontWeight.w500))),
                    Text(Fmt.moneyShort(spent),
                        style: T.numS(C.tXs, c: C.text, w: FontWeight.w600)),
                    Text(' / ${Fmt.moneyShort(budget)}', style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(C.rFull),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: const Color(0xFFE7DBC8),
                    valueColor: AlwaysStoppedAnimation(over ? C.overBar : C.accent),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      over
                          ? '已超支 ${((ratio - 1) * 100).round()}%'
                          : '还剩 ${Fmt.money(budget - spent)}',
                      style: T.sans(C.tXs, c: over ? C.over : C.muted,
                          w: over ? FontWeight.w600 : FontWeight.w400),
                    ),
                    Text('已用 ${(ratio * 100).round()}%', style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editBudget(BuildContext context) {
    final s = Store.i;
    final c = TextEditingController(text: s.monthBudget.toStringAsFixed(0));
    showSheet<void>(context, Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '调整本月预算'),
          const SizedBox(height: 12),
          TextField(
            controller: c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: T.numS(C.tLg, c: C.text),
            cursorColor: C.accent,
            decoration: InputDecoration(
              prefixText: '¥ ',
              prefixStyle: T.numS(C.tLg, c: C.muted),
              filled: true,
              fillColor: C.surface2,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(C.rMd), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 14),
          BigButton(
            label: '保存',
            onTap: () async {
              final v = double.tryParse(c.text);
              if (v != null && v >= 0) {
                s.setMonthBudget(v);
                await s.persist();
              }
              if (context.mounted) Navigator.of(context).pop();
              setState(() {});
            },
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }
}
