import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme/tokens.dart';
import '../util/fmt.dart';
import 'widgets.dart';

/// 可滑动记账行：左滑露出「置顶 / 删除」，右滑露出「标记」。
/// 交互曲线、位移与透明度均按设计稿 app.css 还原。
class SwipeRow extends StatefulWidget {
  const SwipeRow({
    super.key,
    required this.txn,
    this.onTap,
    this.showDate = false,
    this.border = true,
    this.onDelete,
    this.onChanged,
  });

  final Txn txn;
  final VoidCallback? onTap;

  /// 副标题里是否显示「昨天」这类日期前缀
  final bool showDate;
  final bool border;
  final VoidCallback? onDelete;
  final VoidCallback? onChanged;

  @override
  State<SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<SwipeRow> with SingleTickerProviderStateMixin {
  static const double _left = -113;
  static const double _right = 64;

  late final AnimationController _ctrl;
  double _from = 0;
  double _to = 0;
  double _dragStart = 0;
  double _dragTotal = 0;

  double get _x => _from + (_to - _from) * _ctrl.value;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _settleTo(double target) {
    _from = _x;
    _to = target;
    _ctrl.forward(from: 0);
  }

  void _onDragStart(DragStartDetails d) {
    _ctrl.stop();
    _dragStart = _x;
    _dragTotal = 0;
  }

  void _onDragUpdate(DragUpdateDetails d) {
    _dragTotal += d.delta.dx;
    var nx = _dragStart + _dragTotal;
    if (nx < _left) nx = _left + (nx - _left) * 0.24;
    if (nx > _right) nx = _right + (nx - _right) * 0.24;
    setState(() {
      _from = nx;
      _to = nx;
    });
  }

  void _onDragEnd(DragEndDetails d) {
    final x = _from;
    if (x < _left * 0.4) {
      _settleTo(_left);
    } else if (x > _right * 0.42) {
      _settleTo(_right);
    } else {
      _settleTo(0);
    }
  }

  double get _rl => (-_x / -_left).clamp(0.0, 1.0);
  double get _rr => (_x / _right).clamp(0.0, 1.0);

  void _doPin() {
    final s = Store.i;
    s.setPinned(widget.txn, !widget.txn.pinned);
    _settleTo(0);
    widget.onChanged?.call();
  }

  void _doDelete() {
    Store.i.removeTxn(widget.txn.id);
    _settleTo(0);
    widget.onDelete?.call();
  }

  void _doStar() {
    final s = Store.i;
    final has = widget.txn.mark == 'star';
    s.setMark(widget.txn, has ? null : 'star');
    _settleTo(0);
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    final t = widget.txn;
    final cat = s.categoryOf(t.categoryId);
    final acc = s.accountOf(t.accountId);
    final income = t.kind == TxKind.income;
    final rl = _rl, rr = _rr;
    final mark = t.pinned ? 'pin' : t.mark;

    final when = widget.showDate ? '${Fmt.dayShort(t.time)} ${Fmt.time(t.time)}' : Fmt.time(t.time);
    final sub = '${cat?.name ?? '其他'} · ${acc?.name ?? '现金'} · $when';
    final title = t.note.isNotEmpty ? t.note : (cat?.name ?? '一笔账');

    Widget act({
      required String icon,
      required Color color,
      required double opacity,
      required double scale,
      required double dx,
      required VoidCallback onTap,
      double iconSize = 19,
      bool filled = false,
    }) {
      return Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(
            scale: scale,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                width: 54,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-0.6, -1),
                    end: const Alignment(0.4, 1),
                    colors: [Color.alphaBlend(const Color(0x24FFFFFF), color), color],
                  ),
                  borderRadius: BorderRadius.circular(C.rMd),
                  boxShadow: const [
                    BoxShadow(color: Color(0x384A3625), blurRadius: 12, offset: Offset(0, 4), spreadRadius: -2),
                    BoxShadow(color: Color(0x38FFFFFF), blurRadius: 0, offset: Offset(0, 1), spreadRadius: 0),
                  ],
                ),
                child: Center(child: Tabler(icon, size: iconSize, color: C.primaryInk, stroke: filled ? 0 : 1.9)),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 64,
      child: Stack(
        children: [
          // 右滑露出的「标记」
          Positioned(
            left: 0,
            top: 8,
            bottom: 8,
            child: act(
              icon: 'star',
              color: C.accent,
              opacity: (rr * 1.25).clamp(0.0, 1.0),
              scale: 0.74 + 0.26 * rr,
              dx: (rr - 1) * 12,
              onTap: _doStar,
              filled: true,
            ),
          ),
          // 左滑露出的「置顶 / 删除」
          Positioned(
            right: 0,
            top: 8,
            bottom: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                act(
                  icon: 'pin',
                  color: C.primary,
                  opacity: (rl * 1.25).clamp(0.0, 1.0),
                  scale: 0.74 + 0.26 * rl,
                  dx: (1 - rl) * 14,
                  onTap: _doPin,
                ),
                act(
                  icon: 'trash',
                  color: C.dangerDeep,
                  opacity: (rl * 1.15).clamp(0.0, 1.0),
                  scale: 0.7 + 0.3 * rl,
                  dx: (1 - rl) * 9,
                  onTap: _doDelete,
                ),
              ],
            ),
          ),
          // 前景卡片
          Transform.translate(
            offset: Offset(_x, 0),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: _onDragStart,
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: _onDragEnd,
              onTap: () {
                if (_x.abs() > 1) {
                  _settleTo(0);
                } else {
                  widget.onTap?.call();
                }
              },
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: C.paper,
                  border: widget.border
                      ? const Border(bottom: BorderSide(color: C.dash, width: 1))
                      : null,
                ),
                child: Transform.translate(
                  offset: Offset(rl * 58, 0),
                  child: Row(
                    children: [
                      Opacity(
                        opacity: (1 - rl * 1.45).clamp(0.0, 1.0),
                        child: IcoBox(cat?.icon ?? 'coins', size: 38, radius: 11, iconSize: 19),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: T.sans(C.tMd, w: FontWeight.w500, c: C.text, h: 1.3),
                                  ),
                                ),
                                if (mark != null)
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.only(left: 5),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: mark == 'pin' ? C.accent : C.warn,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.sans(C.tXs, c: C.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Opacity(
                        opacity: (1 - rl * 1.45).clamp(0.0, 1.0),
                        child: Text(
                          '${income ? '+' : '-'}${Fmt.money(t.amount.abs(), symbol: false)}',
                          style: T.numS(C.tBase, c: income ? C.accent : C.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
