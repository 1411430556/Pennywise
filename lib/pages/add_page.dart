import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/seed.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';

/// 记一笔：设计稿 add.html
class AddPage extends StatefulWidget {
  const AddPage({super.key, this.editing, this.now});

  final Txn? editing;

  /// 固定「现在」，仅用于截图测试，正常运行时为 null。
  final DateTime? now;

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  int _kind = 0; // 0 支出 1 收入 2 转账
  String _buf = '18.00';
  String _catId = Seed.catFood;
  String _accId = Seed.accWechat;
  late DateTime _time;
  String? _note;

  @override
  void initState() {
    super.initState();
    _time = widget.now ?? DateTime.now();
    final s = Store.i;
    if (widget.editing != null) {
      final t = widget.editing!;
      _kind = t.kind.index;
      _catId = t.categoryId;
      _accId = t.accountId;
      _time = t.time;
      _note = t.note;
      _buf = t.amount.toStringAsFixed(2);
    } else {
      _accId = s.defaultAccountId;
      _catId = _kind == 1 ? Seed.catSalary : s.defaultCategoryId;
      if (_kind == 1) _catId = Seed.catSalary;
    }
  }

  List<Category> get _cats {
    final s = Store.i;
    return _kind == 1 ? s.incomeCats : s.expenseCats;
  }

  void _tapKey(String k) {
    setState(() {
      if (k == 'del') {
        if (_buf.isNotEmpty) _buf = _buf.substring(0, _buf.length - 1);
        return;
      }
      if (k == '.') {
        if (_buf.contains('.')) return;
        _buf = _buf.isEmpty ? '0.' : '$_buf.';
        return;
      }
      final dot = _buf.indexOf('.');
      if (dot >= 0 && _buf.length - dot > 2) return;
      if (_buf == '0') {
        _buf = k;
      } else {
        _buf += k;
      }
      if (_buf.replaceAll('.', '').length > 9) {
        _buf = _buf.substring(0, _buf.length - 1);
      }
    });
  }

  double get _amount {
    final v = double.tryParse(_buf);
    if (v == null) return 0;
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final bottom = MediaQuery.of(context).padding.bottom;
    // 小屏（可用高度不足）时压缩分类区、信息行与按键高度，保证键盘和 0 键完整可见
    final compact = MediaQuery.of(context).size.height < 820;
    final metaH = compact ? 40.0 : 44.0;
    final keyH = compact ? 50.0 : 52.0;
    final gap = compact ? 4.0 : 5.0;
    // 分类区固定两行高度（与设计稿一致），更多分类在区内滚动，避免挤走下方信息卡
    final cellW = (MediaQuery.of(context).size.width - 40 - 18) / 4;
    final catH = cellW / 0.86 * 2 + 2;
    return Scaffold(
      backgroundColor: C.bg,
      body: PaperBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppTopBar(
                title: '',
                left: IcoButton(
                  'x',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      // 支出/收入/转账
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < 3; i++) ...[
                              if (i > 0) const SizedBox(width: 30),
                              GestureDetector(
                                onTap: () => setState(() {
                                  _kind = i;
                                  final list = i == 1
                                      ? s.incomeCats
                                      : s.expenseCats;
                                  if (!list.any((c) => c.id == _catId)) {
                                    _catId = list.first.id;
                                  }
                                }),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    2,
                                    10,
                                    2,
                                    8,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        ['支出', '收入', '转账'][i],
                                        style: T.display(
                                          C.tBase,
                                          c: _kind == i
                                              ? C.primaryDeep
                                              : C.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        width: _kind == i ? 22 : 0,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: C.accent,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // 金额
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                right: 4,
                                bottom: 14,
                              ),
                              child: Text(
                                '¥',
                                style: T.numS(C.t2xl, c: C.muted),
                              ),
                            ),
                            Text(
                              _buf.isEmpty ? '0' : _buf,
                              style: T
                                  .numS(C.t4xl, c: C.text, w: FontWeight.w600)
                                  .copyWith(letterSpacing: -0.9),
                            ),
                            const SizedBox(width: 3),
                            Container(width: 2, height: 38, color: C.accent),
                          ],
                        ),
                      ),
                      Text(
                        _kind == 0
                            ? '记完这笔记账本会更新'
                            : (_kind == 1 ? '记一笔收入' : '从一个账户转到另一个'),
                        style: T.sans(C.tXs, c: C.muted),
                      ),
                      const SizedBox(height: 6),
                      // 分类：固定两行高，超出部分在区内滚动
                      SizedBox(
                        height: catH,
                        child: GridView.count(
                          crossAxisCount: 4,
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          mainAxisSpacing: 2,
                          crossAxisSpacing: 6,
                          childAspectRatio: 0.86,
                          physics: const BouncingScrollPhysics(),
                          children: [
                            for (final c in _cats)
                              _catCell(
                                c.icon,
                                c.name,
                                c.id == _catId,
                                () => setState(() => _catId = c.id),
                              ),
                          ],
                        ),
                      ),
                      // 元信息
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xCCFEF9EF),
                            border: Border.all(color: C.cardBorder),
                            borderRadius: BorderRadius.circular(C.rLg),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Column(
                            children: [
                              _metaRow(
                                '账户',
                                () async {
                                  final a = await showSheet<Account>(
                                    context,
                                    _AccountPicker(selected: _accId),
                                  );
                                  if (a != null) setState(() => _accId = a.id);
                                },
                                value: _accName(s),
                                dot: _accColor(s),
                                height: metaH,
                              ),
                              _metaRow(
                                '日期',
                                () async {
                                  final d = await showDatePicker(
                                    context: context,
                                    initialDate: _time,
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (d != null) {
                                    setState(
                                      () => _time = DateTime(
                                        d.year,
                                        d.month,
                                        d.day,
                                        _time.hour,
                                        _time.minute,
                                      ),
                                    );
                                  }
                                },
                                value: _timeLabel(),
                                height: metaH,
                              ),
                              _metaRow(
                                '备注',
                                () async {
                                  final r = await showSheet<String>(
                                    context,
                                    _NoteSheet(initial: _note),
                                  );
                                  if (r != null)
                                    setState(
                                      () => _note = r.isEmpty ? null : r,
                                    );
                                },
                                value: _note,
                                hint: '写点什么，比如和谁一起',
                                placeholder: true,
                                last: true,
                                height: metaH,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 数字键盘：固定行高（设计稿 4 行 × 52），上方内容超出时可滚动，保证 0 键不被挤出屏幕
              Padding(
                padding: EdgeInsets.fromLTRB(8, 8, 8, 10 + bottom),
                child: _pad(keyH: keyH, gap: gap),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _accName(Store s) {
    final i = s.accounts.indexWhere((a) => a.id == _accId);
    return i < 0 ? '选择' : s.accounts[i].name;
  }

  Color _accColor(Store s) {
    final i = s.accounts.indexWhere((a) => a.id == _accId);
    const colors = [C.primary, C.accent, C.cat2, C.cat3, C.cat4];
    return colors[i < 0 ? 0 : i % colors.length];
  }

  String _timeLabel() {
    final now = DateTime.now();
    final sameDay =
        _time.year == now.year &&
        _time.month == now.month &&
        _time.day == now.day;
    final t =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    return '${_time.month} 月 ${_time.day} 日${sameDay ? ' · 今天' : ''} $t';
  }

  Widget _metaRow(
    String k,
    VoidCallback onTap, {
    String? value,
    String? hint,
    bool placeholder = false,
    bool last = false,
    Color? dot,
    double height = 44,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: C.dash, width: 1)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(k, style: T.sans(C.tXs, c: C.muted)),
            ),
            if (dot != null) ...[Dot(dot, size: 8), const SizedBox(width: 6)],
            Expanded(
              child: Text(
                value ?? hint ?? '选择',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.sans(
                  C.tXs,
                  c: placeholder && value == null ? C.faint : C.text,
                ),
              ),
            ),
            const Tabler('chevron-right', size: 15, color: C.faint),
          ],
        ),
      ),
    );
  }

  Widget _catCell(String icon, String name, bool on, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: on ? C.accent : C.icoBg,
              borderRadius: BorderRadius.circular(C.rLg),
              boxShadow: on
                  ? const [
                      BoxShadow(
                        color: Color(0x33302518),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Tabler(
                icon,
                size: 22,
                color: on ? C.primaryInk : C.icoInk,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: T.sans(
              C.tXs,
              c: on ? C.primaryDeep : C.muted,
              w: on ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pad({required double keyH, required double gap}) {
    Widget box({required Widget child, Color? bg, VoidCallback? onTap}) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: keyH,
          decoration: BoxDecoration(
            color: bg ?? C.paper,
            borderRadius: BorderRadius.circular(C.rMd),
            boxShadow: const [
              BoxShadow(
                color: Color(0x124A3625),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: child,
        ),
      );
    }

    Widget key(String label, {int flex = 100, double fs = 24}) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: box(
          onTap: () => _tapKey(label),
          child: Text(
            label,
            style: T.numS(fs, c: C.text, w: FontWeight.w500),
          ),
        ),
      ),
    );

    // 设计稿：4 列（前 3 列 1fr、第 4 列 1.25fr）× 4 行，行高固定 54；
    // 删除键占第 1 行第 4 列，保存键占第 4 列第 2~4 行。
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            key('1'),
            key('2'),
            key('3'),
            Expanded(
              flex: 125,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: box(
                  bg: C.surface2,
                  onTap: () => _tapKey('del'),
                  child: const Tabler('chevron-left', size: 22, color: C.text),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              flex: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(children: [key('4'), key('5'), key('6')]),
                  SizedBox(height: gap),
                  Row(children: [key('7'), key('8'), key('9')]),
                  SizedBox(height: gap),
                  Row(children: [key('0', flex: 200), key('.')]),
                ],
              ),
            ),
            Expanded(
              flex: 125,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _save,
                  child: Container(
                    height: keyH * 3 + gap * 2,
                    decoration: BoxDecoration(
                      color: C.accent,
                      borderRadius: BorderRadius.circular(C.rMd),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x384A3625),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                          spreadRadius: -6,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '保存',
                      style: T.sans(
                        C.tBase,
                        c: C.primaryInk,
                        w: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _save() async {
    final s = Store.i;
    if (_amount <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('金额不能为零')));
      return;
    }
    if (widget.editing != null) {
      final t = widget.editing!;
      t
        ..amount = _amount
        ..categoryId = _catId
        ..accountId = _accId
        ..time = _time
        ..note = _note ?? ''
        ..kind = TxKind.values[_kind];
      s.updateTxn(t);
    } else {
      s.addTxn(
        Txn(
          id: s.newId(),
          amount: _amount,
          categoryId: _catId,
          accountId: _accId,
          time: _time,
          note: _note ?? '',
          kind: TxKind.values[_kind],
        ),
      );
    }
    await s.persist();
    if (mounted) Navigator.of(context).pop(true);
  }
}

class _AccountPicker extends StatelessWidget {
  const _AccountPicker({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '选择账户'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              children: [
                for (var i = 0; i < s.accounts.length; i++)
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(s.accounts[i]),
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        border: i == s.accounts.length - 1
                            ? null
                            : const Border(bottom: BorderSide(color: C.dash)),
                      ),
                      child: Row(
                        children: [
                          IcoBox(
                            s.accounts[i].icon,
                            size: 32,
                            radius: 10,
                            iconSize: 17,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.accounts[i].name,
                              style: T.sans(C.tSm, c: C.text),
                            ),
                          ),
                          if (s.accounts[i].id == selected)
                            const Tabler('check', size: 18, color: C.accent),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({this.initial});

  final String? initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial ?? '',
  );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '备注'),
          Container(
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: C.surface2,
              borderRadius: BorderRadius.circular(C.rMd),
            ),
            child: TextField(
              controller: _c,
              autofocus: true,
              maxLines: 3,
              minLines: 1,
              style: T.sans(C.tSm, c: C.text),
              cursorColor: C.accent,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: '写点什么，比如和谁一起',
                hintStyle: T.sans(C.tSm, c: C.faint),
              ),
            ),
          ),
          const SizedBox(height: 14),
          BigButton(
            label: '确定',
            onTap: () => Navigator.of(context).pop(_c.text),
          ),
        ],
      ),
    );
  }
}
