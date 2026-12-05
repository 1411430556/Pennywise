import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';

/// 导出数据：设计稿 export.html
class ExportPage extends StatefulWidget {
  const ExportPage({super.key});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  int _mode = 0; // 0 CSV 1 图片 2 备份
  bool _withNote = true;
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final list = s.monthTxns(_month);
    final preview = list.take(5).toList();

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '导出数据',
            left: IcoButton('chevron-left', onTap: () => Navigator.of(context).maybePop()),
          ),
          _option(
            0,
            'wallet',
            'CSV 表格',
            '每笔一行，可用 Excel / 数字表格打开',
          ),
          const SizedBox(height: 12),
          _option(1, 'camera', '图片账单', '导出成一张长图，方便分享'),
          const SizedBox(height: 12),
          _option(2, 'credit-card', '完整备份', '包含账户、分类与全部记录'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _pickMonth(context),
                  child: Container(
                    height: 52,
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: C.dash)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 56, child: Text('时间范围', style: T.sans(C.tXs, c: C.muted))),
                        Expanded(child: Text(Fmt.monthLabel(_month), style: T.sans(C.tSm, c: C.text))),
                        const Tabler('chevron-right', size: 16, color: C.faint),
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 52,
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: C.dash)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 56, child: Text('包含', style: T.sans(C.tXs, c: C.muted))),
                      Expanded(child: Text('支出 · 收入 · 转账', style: T.sans(C.tSm, c: C.text))),
                    ],
                  ),
                ),
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(child: Text('带备注', style: T.sans(C.tSm, c: C.text))),
                      PennySwitch(
                        value: _withNote,
                        onChanged: (v) => setState(() => _withNote = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 预览
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('预览', style: T.sans(C.tXs, c: C.muted)),
                    Text('共 ${list.length} 行', style: T.sans(C.tXs, c: C.muted)),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: C.cardBorder)),
                  ),
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(flex: 42, child: Text('日期', style: T.sans(C.tXs, c: C.muted))),
                      Expanded(
                          flex: 33,
                          child: Text('金额', textAlign: TextAlign.right, style: T.sans(C.tXs, c: C.muted))),
                      Expanded(
                          flex: 25,
                          child: Text('分类', textAlign: TextAlign.right, style: T.sans(C.tXs, c: C.muted))),
                    ],
                  ),
                ),
                for (final t in preview)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: C.dash)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 42,
                          child: Text(Fmt.iso(t.time), style: T.numS(C.tXs, c: C.text)),
                        ),
                        Expanded(
                          flex: 33,
                          child: Text(
                            '${t.kind == TxKind.income ? '+' : '-'}${t.amount.abs().toStringAsFixed(2)}',
                            textAlign: TextAlign.right,
                            style: T.numS(C.tXs, c: t.kind == TxKind.income ? C.success : C.text),
                          ),
                        ),
                        Expanded(
                          flex: 25,
                          child: Text(
                            s.categoryOf(t.categoryId)?.name ?? '其他',
                            textAlign: TextAlign.right,
                            style: T.sans(C.tXs, c: C.text),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          BigButton(
            label: '导出 ${list.length} 笔记录',
            onTap: () => _export(context, list),
          ),
          const SizedBox(height: 12),
          Text(
            '文件存到手机「下载」目录，不上传服务器。',
            textAlign: TextAlign.center,
            style: T.sans(C.tXs, c: C.muted).copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _option(int i, String icon, String title, String sub) {
    final on = _mode == i;
    return GestureDetector(
      onTap: () => setState(() => _mode = i),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: on ? const Color(0x12AF5A1A) : const Color(0xB3FEF9EF),
          border: Border.all(color: on ? C.accent : C.cardBorder),
          borderRadius: BorderRadius.circular(C.rLg),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: on ? C.accent : C.icoBg,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Center(
                child: Tabler(icon, size: 21, color: on ? C.primaryInk : C.icoInk),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: T.sans(C.tSm, c: C.text, w: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(sub, style: T.sans(C.tXs, c: C.muted).copyWith(height: 1.5)),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: on ? C.accent : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: on ? C.accent : const Color(0xFFCDBFA8), width: 1.5),
              ),
              child: on ? const Center(child: Tabler('check', size: 13, color: C.primaryInk)) : null,
            ),
          ],
        ),
      ),
    );
  }

  void _pickMonth(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(C.rLg)),
        title: Text('选择月份', style: T.display(C.tLg, c: C.text)),
        content: SizedBox(
          width: 300,
          height: 320,
          child: YearMonthPicker(
            value: _month,
            onChanged: (d) {
              setState(() => _month = d);
              Navigator.of(ctx).pop();
            },
          ),
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, List<Txn> list) async {
    final s = Store.i;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/pennywise');
      if (!folder.existsSync()) folder.createSync(recursive: true);
      final stamp = '${_month.year}${_month.month.toString().padLeft(2, '0')}';
      if (_mode == 0) {
        final buf = StringBuffer('日期,金额,分类,账户,类型${_withNote ? ',备注' : ''}\n');
        for (final t in list) {
          final c = s.categoryOf(t.categoryId)?.name ?? '';
          final a = s.accountOf(t.accountId)?.name ?? '';
          final amt = '${t.kind == TxKind.income ? '' : '-'}${t.amount.abs().toStringAsFixed(2)}';
          buf.write('${Fmt.iso(t.time)},$amt,$c,$a,${t.kind.name}${_withNote ? ',${t.note}' : ''}\n');
        }
        final f = File('${folder.path}/pennywise-$stamp.csv');
        await f.writeAsString(buf.toString());
        _toast(context, '已导出到 ${f.path}');
      } else if (_mode == 2) {
        final f = File('${folder.path}/pennywise-$stamp.json');
        await f.writeAsString(s.exportJson());
        _toast(context, '已备份到 ${f.path}');
      } else {
        final buf = StringBuffer('Pennywise · ${Fmt.monthLabel(_month)}\n\n');
        for (final t in list) {
          buf.write('${Fmt.iso(t.time)}  ${t.kind == TxKind.income ? '+' : '-'}${t.amount.abs().toStringAsFixed(2)}  '
              '${s.categoryOf(t.categoryId)?.name ?? ''}  ${t.note}\n');
        }
        final f = File('${folder.path}/pennywise-$stamp.txt');
        await f.writeAsString(buf.toString());
        _toast(context, '已导出账单文本到 ${f.path}');
      }
    } catch (e) {
      _toast(context, '导出失败：$e');
    }
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

/// 简单的年 + 月选择器
class YearMonthPicker extends StatefulWidget {
  const YearMonthPicker({super.key, required this.value, required this.onChanged});

  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  State<YearMonthPicker> createState() => _YearMonthPickerState();
}

class _YearMonthPickerState extends State<YearMonthPicker> {
  late int _year = widget.value.year;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IcoButton('chevron-left', onTap: () => setState(() => _year--)),
            Text('$_year 年', style: T.display(C.tLg, c: C.text)),
            IcoButton('chevron-right', onTap: () => setState(() => _year++)),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: GridView.count(
            crossAxisCount: 4,
            childAspectRatio: 1.6,
            children: [
              for (var m = 1; m <= 12; m++)
                GestureDetector(
                  onTap: () => widget.onChanged(DateTime(_year, m)),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: (m == widget.value.month && _year == widget.value.year)
                          ? C.accent
                          : C.surface2,
                      borderRadius: BorderRadius.circular(C.rMd),
                    ),
                    child: Text('$m 月',
                        style: T.sans(C.tXs,
                            c: (m == widget.value.month && _year == widget.value.year)
                                ? C.primaryInk
                                : C.text)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
