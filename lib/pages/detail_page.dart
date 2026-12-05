import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';
import 'add_page.dart';

/// 这笔账：设计稿 detail.html
class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.txnId});

  final String txnId;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final t = s.txnOf(widget.txnId);
    if (t == null) {
      return const Scaffold(backgroundColor: C.bg, body: Center(child: Text('记录不存在')));
    }
    final cat = s.categoryOf(t.categoryId);
    final acc = s.accountOf(t.accountId);
    final sameDay = s.txns
        .where((x) => x.id != t.id && s.isSameDay(x.time, t.time))
        .toList();

    return Scaffold(
      backgroundColor: C.bg,
      body: PaperBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppTopBar(
                title: '这笔账',
                left: IcoButton('chevron-left', onTap: () => Navigator.of(context).maybePop()),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeroCard(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                        child: Column(
                          children: [
                            IcoBox(cat?.icon ?? 'other', size: 52, radius: 16, iconSize: 25),
                            const SizedBox(height: 12),
                            Text(cat?.name ?? '其他', style: T.display(C.tMd, c: C.muted)),
                            const SizedBox(height: 6),
                            Text(
                              '${t.kind == TxKind.income ? '+' : '-'}${t.amount.toStringAsFixed(2)}',
                              style: T.numS(C.t3xl, c: C.text, w: FontWeight.w600)
                                  .copyWith(letterSpacing: -1.1),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${Fmt.full(t.time)} · ${Fmt.time(t.time)}',
                              style: T.sans(C.tXs, c: C.muted),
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
                            KvRow(k: '分类', v: cat?.name ?? '其他', last: false),
                            KvRow(k: '账户', v: acc?.name ?? '现金', last: false),
                            KvRow(
                              k: '类型',
                              v: t.kind == TxKind.income ? '收入' : (t.kind == TxKind.transfer ? '转账' : '支出'),
                              last: false,
                            ),
                            KvRow(k: '备注', v: t.note.isEmpty ? '—' : t.note, last: false, vColor: t.note.isEmpty ? C.faint : null),
                            KvRow(k: '时间', v: Fmt.time(t.time), last: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: BigButton(
                              label: '编辑',
                              icon: 'pencil',
                              height: 48,
                              onTap: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => AddPage(editing: t)),
                                );
                                setState(() {});
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (_) => _confirmDialog(context),
                              );
                              if (ok == true) {
                                s.removeTxn(t.id);
                                await s.persist();
                                if (context.mounted) Navigator.of(context).pop();
                              }
                            },
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFF5C5B4)),
                                borderRadius: BorderRadius.circular(C.rMd),
                              ),
                              child: const Center(
                                child: Tabler('trash', size: 19, color: C.over),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (sameDay.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8, left: 2),
                          child: Text('同一天还有', style: T.sans(C.tXs, c: C.faint)),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xB3FEF9EF),
                            border: Border.all(color: C.cardBorder),
                            borderRadius: BorderRadius.circular(C.rLg),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              for (var i = 0; i < sameDay.length; i++)
                                _miniRow(s, sameDay[i], i == sameDay.length - 1),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniRow(Store s, Txn t, bool last) {
    final cat = s.categoryOf(t.categoryId);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => DetailPage(txnId: t.id)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: C.dash)),
        ),
        child: Row(
          children: [
            IcoBox(cat?.icon ?? 'other', size: 36, radius: 11, iconSize: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cat?.name ?? '其他', style: T.sans(C.tXs, c: C.text, w: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(
                    '${s.accountOf(t.accountId)?.name ?? ''} · ${Fmt.time(t.time)}',
                    style: T.sans(C.tXs, c: C.muted),
                  ),
                ],
              ),
            ),
            Text(
              '${t.kind == TxKind.income ? '+' : '-'}${t.amount.toStringAsFixed(2)}',
              style: T.numS(C.tXs, c: C.text, w: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirmDialog(BuildContext context) {
    return AlertDialog(
      backgroundColor: C.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(C.rLg)),
      title: Text('删除这笔账？', style: T.display(C.tLg, c: C.text)),
      content: Text('删除后无法恢复。', style: T.sans(C.tSm, c: C.muted)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('取消', style: T.sans(C.tSm, c: C.muted)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('删除', style: T.sans(C.tSm, c: C.over, w: FontWeight.w600)),
        ),
      ],
    );
  }
}
