import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../util/fmt.dart';

/// 分类管理：设计稿 categories.html
class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  int _tab = 0; // 0 支出 1 收入
  String? _sel;

  static const _iconChoices = [
    'coffee', 'bus', 'shopping-cart', 'book', 'music', 'gift', 'phone', 'home',
    'pill', 'coins', 'wallet', 'credit-card', 'calendar', 'pencil', 'camera', 'dots',
  ];
  static const _colorChoices = [C.primary, C.accent, C.cat2, C.cat3];

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final list = _tab == 0 ? s.expenseCats : s.incomeCats;
    final sel = list.where((c) => c.id == _sel).firstOrNull ?? list.firstOrNull;

    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '分类管理',
            left: IcoButton('chevron-left', onTap: () => Navigator.of(context).maybePop()),
          ),
          // 支出/收入
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: C.surface2,
              borderRadius: BorderRadius.circular(C.rFull),
            ),
            child: Row(
              children: [
                for (var i = 0; i < 2; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _tab = i;
                        _sel = null;
                      }),
                      child: Container(
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _tab == i ? C.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(C.rFull),
                          boxShadow: _tab == i ? C.shadowSm : null,
                        ),
                        child: Text(['支出分类', '收入分类'][i],
                            style: T.sans(C.tXs,
                                c: _tab == i ? C.text : C.muted,
                                w: _tab == i ? FontWeight.w600 : FontWeight.w400)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 网格
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xB3FEF9EF),
              border: Border.all(color: C.cardBorder),
              borderRadius: BorderRadius.circular(C.rLg),
            ),
            child: Column(
              children: [
                Wrap(
                  children: [
                    for (final c in list)
                      SizedBox(
                        width: (MediaQuery.of(context).size.width - 40 - 18) / 4,
                        child: CatCell(
                          icon: c.icon,
                          label: c.name,
                          selected: c.id == sel?.id,
                          locked: false,
                          onTap: () => setState(() => _sel = c.id),
                        ),
                      ),
                    SizedBox(
                      width: (MediaQuery.of(context).size.width - 40 - 18) / 4,
                      child: GestureDetector(
                        onTap: () => _addCategory(context, _tab == 1),
                        child: Column(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(C.rLg),
                                border: Border.all(color: const Color(0xFFD6C6B0)),
                              ),
                              child: const Center(
                                child: Tabler('plus', size: 20, color: C.primaryDeep),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('新建', style: T.sans(C.tXs, c: C.primaryDeep)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (sel != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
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
                      Text(sel.name, style: T.display(C.tMd, c: C.text)),
                      const Spacer(),
                      Text('${s.catCount(sel.id)} 笔 · ${Fmt.money(s.catSpent(sel.id))}',
                          style: T.sans(C.tXs, c: C.muted)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _fieldRow('名称', Text(sel.name, style: T.sans(C.tSm, c: C.text))),
                  _fieldRow(
                    '图标',
                    Row(
                      children: [
                        Tabler(sel.icon, size: 20, color: C.icoInk),
                        const SizedBox(width: 8),
                        Text('点击更换', style: T.sans(C.tSm, c: C.faint)),
                      ],
                    ),
                    onTap: () => _pickIcon(context, sel),
                  ),
                  _fieldRow(
                    '颜色',
                    Row(
                      children: [
                        for (final c in _colorChoices)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: c,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _fieldRow(
                    '每月预算',
                    Text(
                      sel.budget > 0 ? Fmt.money(sel.budget) : '未设置',
                      style: T.sans(C.tSm, c: sel.budget > 0 ? C.text : C.faint),
                    ),
                    onTap: () => _editBudget(context, sel),
                  ),
                  _fieldRow(
                    '显示在首页',
                    PennySwitch(
                      value: sel.showOnHome,
                      onChanged: (v) async {
                        s.setPref(() => sel.showOnHome = v);
                        setState(() {});
                      },
                    ),
                    last: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: BigButton(
                          label: '删除分类',
                          color: C.surface2,
                          fg: C.over,
                          height: 46,
                          onTap: sel.locked
                              ? null
                              : () async {
                                  s.removeCategory(sel.id);
                                  await s.persist();
                                  setState(() => _sel = null);
                                },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: BigButton(
                          label: '保存',
                          height: 46,
                          onTap: () async {
                            await s.persist();
                            setState(() {});
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(content: Text('已保存')));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _fieldRow(String k, Widget v, {VoidCallback? onTap, bool last = false}) {
    final row = Container(
      height: 52,
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: C.dash)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(k, maxLines: 1, softWrap: false, style: T.sans(C.tXs, c: C.muted)),
          ),
          Expanded(child: Align(alignment: Alignment.centerLeft, child: v)),
          if (onTap != null) const Tabler('chevron-right', size: 16, color: C.faint),
        ],
      ),
    );
    if (onTap == null) return row;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: row);
  }

  void _pickIcon(BuildContext context, Category c) {
    showSheet<void>(context, Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '选择图标'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final i in _iconChoices)
                GestureDetector(
                  onTap: () {
                    c.icon = i;
                    Navigator.of(context).pop();
                    setState(() {});
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: i == c.icon ? C.accent : C.icoBg,
                      borderRadius: BorderRadius.circular(C.rLg),
                    ),
                    child: Center(
                      child: Tabler(i, size: 22, color: i == c.icon ? C.primaryInk : C.icoInk),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }

  void _editBudget(BuildContext context, Category c) {
    final s = Store.i;
    final ctl = TextEditingController(text: c.budget > 0 ? c.budget.toStringAsFixed(0) : '');
    showSheet<void>(context, Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(title: '${c.name} 预算'),
          const SizedBox(height: 12),
          TextField(
            controller: ctl,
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
              c.budget = double.tryParse(ctl.text) ?? 0;
              s.saveCategory(c);
              await s.persist();
              if (context.mounted) Navigator.of(context).pop();
              setState(() {});
            },
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }

  void _addCategory(BuildContext context, bool income) {
    final s = Store.i;
    final name = TextEditingController();
    showSheet<void>(context, Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '新建分类'),
          const SizedBox(height: 12),
          TextField(
            controller: name,
            autofocus: true,
            style: T.sans(C.tSm, c: C.text),
            cursorColor: C.accent,
            decoration: InputDecoration(
              hintText: '分类名称',
              hintStyle: T.sans(C.tSm, c: C.faint),
              filled: true,
              fillColor: C.surface2,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(C.rMd), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 14),
          BigButton(
            label: '添加',
            onTap: () async {
              if (name.text.trim().isEmpty) return;
              final c = Category(
                id: s.newId(),
                name: name.text.trim(),
                icon: income ? 'coins' : 'dots',
                kind: income ? TxKind.income : TxKind.expense,
              );
              s.saveCategory(c);
              await s.persist();
              if (context.mounted) Navigator.of(context).pop();
              setState(() => _sel = c.id);
            },
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }
}
