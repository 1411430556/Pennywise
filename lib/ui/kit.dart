import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../util/fmt.dart';
import 'widgets.dart';

/// 顶部总览卡（首页 / 统计 / 账户 / 预算 共用的「票据」造型）
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(22, 22, 22, 20),
    this.stripOpacity = 0.5,
    this.radius = const BorderRadius.only(
      topLeft: Radius.circular(6),
      topRight: Radius.circular(6),
      bottomLeft: Radius.circular(C.rXl),
      bottomRight: Radius.circular(C.rXl),
    ),
  });

  final Widget child;
  final EdgeInsets padding;
  final double stripOpacity;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.paper,
        border: Border.all(color: C.cardBorder),
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: Color(0xB3FFFFFF), blurRadius: 0, offset: Offset(0, 1)),
          ...C.shadowSm,
          BoxShadow(color: Color(0x1F4A3625), blurRadius: 60, offset: Offset(0, 26), spreadRadius: -14),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 6,
            child: CustomPaint(painter: _DashStripPainter(C.accent.withValues(alpha: stripOpacity))),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

class _DashStripPainter extends CustomPainter {
  _DashStripPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 18) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 10, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_DashStripPainter old) => old.color != color;
}

/// 印章小标签（已记账 5 天）
class Seal extends StatelessWidget {
  const Seal(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -3 * 3.1415926 / 180,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFC98A4A)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          text,
          style: T.display(C.tXs, c: const Color(0xFF8A4A12)).copyWith(letterSpacing: 1),
        ),
      ),
    );
  }
}

/// 大金额：¥ 4,286.50
class BigAmount extends StatelessWidget {
  const BigAmount(this.value, {super.key, this.size = C.t4xl, this.color = C.text, this.symbolSize});

  final double value;
  final double size;
  final Color color;
  final double? symbolSize;

  @override
  Widget build(BuildContext context) {
    final (i, d) = Fmt.split(value);
    final small = symbolSize ?? size * 0.43;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: size * 0.22),
          child: Text('¥', style: T.numS(small, w: FontWeight.w400, c: const Color(0xFF736458))),
        ),
        const SizedBox(width: 6),
        Text(
          i,
          style: T.numS(size, c: color).copyWith(letterSpacing: -0.03 * size),
        ),
        Text(
          '.$d',
          style: T.numS(small, w: FontWeight.w500, c: const Color(0xFF736458)),
        ),
      ],
    );
  }
}

/// 小圆点
class Dot extends StatelessWidget {
  const Dot(this.color, {super.key, this.size = 6});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}

/// 浅绿小胶囊
class MiniChip extends StatelessWidget {
  const MiniChip(this.text, {super.key, this.color = C.tipInk, this.bg = const Color(0x24396955)});
  final String text;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: T.sans(C.tXs, c: color)),
    );
  }
}

/// 键值行（设置、明细用）
class KvRow extends StatelessWidget {
  const KvRow({
    super.key,
    required this.k,
    required this.v,
    this.vColor,
    this.chevron = false,
    this.onTap,
    this.last = false,
    this.kWidth = 56,
    this.trailing,
  });

  final String k;
  final String v;
  final Color? vColor;
  final bool chevron;
  final VoidCallback? onTap;
  final bool last;
  final double kWidth;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: C.dash, width: 1)),
        ),
        child: Row(
          children: [
            SizedBox(width: kWidth, child: Text(k, style: T.sans(C.tSm, c: C.muted))),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  v,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.sans(C.tMd, c: vColor ?? C.text),
                ),
              ),
            ),
            if (trailing != null) trailing!,
            if (chevron) ...[const SizedBox(width: 6), const Tabler('chevron-right', size: 16, color: C.faint)],
          ],
        ),
      ),
    );
  }
}

/// 图标 + 标题 + 说明 + 右侧值的行（列表入口）
class ItRow extends StatelessWidget {
  const ItRow({
    super.key,
    required this.icon,
    required this.label,
    this.sub,
    this.value,
    this.valueColor,
    this.chevron = true,
    this.onTap,
    this.last = false,
    this.trailing,
    this.iconSize = 34,
  });

  final String icon;
  final String label;
  final String? sub;
  final String? value;
  final Color? valueColor;
  final bool chevron;
  final VoidCallback? onTap;
  final bool last;
  final Widget? trailing;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: C.dash, width: 1)),
        ),
        child: Row(
          children: [
            IcoBox(icon, size: iconSize, radius: iconSize * 0.3, iconSize: iconSize * 0.53),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: T.sans(C.tMd, c: C.text)),
                  if (sub != null) ...[
                    const SizedBox(height: 2),
                    Text(sub!, style: T.sans(C.tXs, c: C.muted)),
                  ],
                ],
              ),
            ),
            if (value != null)
              Text(value!, style: T.numS(C.tSm, w: FontWeight.w400, c: valueColor ?? C.muted)),
            if (trailing != null) trailing!,
            if (chevron) ...[const SizedBox(width: 6), const Tabler('chevron-right', size: 16, color: C.faint)],
          ],
        ),
      ),
    );
  }
}

/// 主按钮
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.height = 52,
    this.color = C.accent,
    this.fg = C.primaryInk,
    this.fontSize = C.tBase,
    this.radius = 14,
    this.shadow = true,
  });

  final String label;
  final String? icon;
  final VoidCallback? onTap;
  final double height;
  final Color color;
  final Color fg;
  final double fontSize;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadow
              ? const [BoxShadow(color: Color(0xA64A3625), blurRadius: 14, offset: Offset(0, 6), spreadRadius: -6)]
              : null,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Tabler(icon!, size: 19, color: fg), const SizedBox(width: 8)],
            Text(label, style: T.sans(fontSize, w: FontWeight.w600, c: fg)),
          ],
        ),
      ),
    );
  }
}

/// 虚线描边按钮（新增账户 / 新增账单）
class DashButton extends StatelessWidget {
  const DashButton({super.key, required this.label, this.icon = 'plus', this.onTap, this.height = 52});

  final String label;
  final String icon;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashBorderPainter(),
        child: Container(
          height: height,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Tabler(icon, size: 19, color: C.primaryDeep),
              const SizedBox(width: 6),
              Text(label, style: T.sans(C.tBase, w: FontWeight.w600, c: C.primaryDeep)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14));
    final paint = Paint()
      ..color = const Color(0xFFD6C6B0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
    canvas.drawRRect(rrect, Paint()..color = const Color(0xB3FEF9EF));
  }

  @override
  bool shouldRepaint(_DashBorderPainter old) => false;
}

/// 页面底：纸纹 + 内容滚动
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
    this.scrollable = true,
    this.controller,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool scrollable;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Material(
      type: MaterialType.transparency,
      child: PaperBackground(
        child: scrollable
            ? SingleChildScrollView(
                controller: controller,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                child: content,
              )
            : content,
      ),
    );
  }
}

/// 日期/月份选择小箭头按钮
class StepButton extends StatelessWidget {
  const StepButton(this.icon, {super.key, this.onTap});
  final String icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: Center(child: Tabler(icon, size: 20, color: C.muted)),
      ),
    );
  }
}

/// 底部弹层容器
Future<R?> showSheet<R>(
  BuildContext context,
  Widget child, {
  double? height,
  bool isDismissible = true,
}) {
  return showModalBottomSheet<R>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x4D302318),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(maxHeight: height ?? MediaQuery.of(ctx).size.height * 0.86),
          decoration: const BoxDecoration(
            color: C.paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(C.rXl)),
          ),
          child: SafeArea(top: false, child: child),
        ),
      );
    },
  );
}

/// 弹层顶部把手 + 标题
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 4,
          margin: const EdgeInsets.only(top: 10, bottom: 12),
          decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            children: [
              Expanded(child: Text(title, style: T.display(C.tMd, c: C.text))),
              if (action != null) action!,
            ],
          ),
        ),
        const DashLine(),
      ],
    );
  }
}

/// 圆角方形「分类格子」
class CatCell extends StatelessWidget {
  const CatCell({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
    this.locked = false,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: selected ? C.accent : C.icoBg,
                  borderRadius: BorderRadius.circular(C.rLg),
                  boxShadow: selected
                      ? const [
                          BoxShadow(color: Color(0xCC4A3625), blurRadius: 14, offset: Offset(0, 6), spreadRadius: -6),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Tabler(icon, size: 22, color: selected ? C.primaryInk : C.icoInk),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: T.sans(
                  C.tXs,
                  c: selected ? C.primaryDeep : C.muted,
                  w: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
          if (locked)
            const Positioned(
              right: 0,
              top: 2,
              child: Tabler('lock', size: 13, color: C.faint),
            ),
        ],
      ),
    );
  }
}

/// 供页面共用的阴影
List<BoxShadow> get softShadow => C.shadowSm;

/// 让 CustomPaint 的裁剪边界正常工作
ClipRRect clipAll(Widget child, double radius) =>
    ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);

/// 模糊背景（tabbar 用）
Widget blurBackdrop({required Widget child, required double sigma}) => BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child,
    );
