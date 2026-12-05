import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'icons.dart';

/// 24x24 描边图标（Tabler outline，stroke 2，圆头圆角）
class Tabler extends StatelessWidget {
  const Tabler(this.name, {super.key, this.size = 22, this.color = C.text, this.stroke = 2});

  final String name;
  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final paths = iconPaths(name);
    if (paths == null) return SizedBox(width: size, height: size);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _IconPainter(paths, color, stroke)),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.paths, this.color, this.stroke);

  final List<Path> paths;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);
    final p = Paint()
      ..color = color
      ..style = stroke == 0 ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    for (final path in paths) {
      canvas.drawPath(path, p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.color != color || old.paths != paths || old.stroke != stroke;
}

/// 图标底座（圆角方块 + 底色）
class IcoBox extends StatelessWidget {
  const IcoBox(
    this.icon, {
    super.key,
    this.size = 38,
    this.radius = 11,
    this.iconSize = 19,
    this.bg = C.icoBg,
    this.fg = C.icoInk,
    this.on = false,
  });

  final String icon;
  final double size;
  final double radius;
  final double iconSize;
  final Color bg;
  final Color fg;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: on ? C.primary : bg,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Tabler(icon, size: iconSize, color: on ? C.primaryInk : fg),
    );
  }
}

/// 纸纹底：米黄 + 每 28px 一条横线
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: C.bg),
      child: CustomPaint(painter: _RulePainter(), child: child),
    );
  }
}

class _RulePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x0AAF5A1A)
      ..strokeWidth = 1;
    for (double y = 27; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y + .5), Offset(size.width, y + .5), p);
    }
  }

  @override
  bool shouldRepaint(_RulePainter oldDelegate) => false;
}

/// 页头：标题（手账体）+ 左右图标按钮
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.left,
    this.right,
    this.center = false,
  });

  final String? title;
  final Widget? left;
  final Widget? right;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final t = title == null
        ? const SizedBox.shrink()
        : Text(title!, style: T.display(C.t2xl, c: C.text));
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 10),
      child: SizedBox(
        height: 46,
        child: Row(
          children: [
            SizedBox(width: 44, child: Align(alignment: Alignment.centerLeft, child: left)),
            Expanded(
              child: center
                  ? Center(child: t)
                  : Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(left: 2), child: t)),
            ),
            if (right == null)
              const SizedBox(width: 44)
            else
              right!,
          ],
        ),
      ),
    );
  }
}

class IcoButton extends StatelessWidget {
  const IcoButton(this.icon, {super.key, this.onTap, this.color = C.text, this.size = 21});

  final String icon;
  final VoidCallback? onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: Tabler(icon, size: size, color: color)),
      ),
    );
  }
}

/// 卡片（纸面 + 细边 + 内高光 + 阴影）
class Card extends StatelessWidget {
  const Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = C.rLg,
    this.margin = EdgeInsets.zero,
    this.color = const Color(0xB2FEF9EF),
    this.border = true,
    this.shadow = true,
    this.topStrip = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final EdgeInsets margin;
  final Color color;
  final bool border;
  final bool shadow;

  /// 顶部虚线色条（总览卡专用）
  final bool topStrip;

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.only(
      topLeft: Radius.circular(topStrip ? 6 : radius),
      topRight: Radius.circular(topStrip ? 6 : radius),
      bottomLeft: Radius.circular(radius),
      bottomRight: Radius.circular(radius),
    );
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: topStrip ? C.paper : color,
        borderRadius: br,
        border: border ? Border.all(color: C.cardBorder) : null,
        boxShadow: shadow ? const [...C.shadowSm] : null,
      ),
      child: ClipRRect(
        borderRadius: br,
        child: Stack(
          children: [
            if (topStrip)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: .5,
                  child: SizedBox(height: 6, child: CustomPaint(painter: _StripPainter())),
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = C.primary;
    for (double x = 0; x < size.width; x += 18) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 10, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_StripPainter oldDelegate) => false;
}

/// 分组标题（小字 + 字距）
class GroupTitle extends StatelessWidget {
  const GroupTitle(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
      child: Row(
        children: [
          Text(text, style: T.sans(C.tXs, c: C.faint).copyWith(letterSpacing: 1.2)),
          const Spacer(),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// 分组容器（浅纸底 + 边 + 圆角）
class Group extends StatelessWidget {
  const Group({super.key, required this.children, this.padding = const EdgeInsets.symmetric(horizontal: 14)});

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xB2FEF9EF),
        border: Border.all(color: C.cardBorder),
        borderRadius: BorderRadius.circular(C.rLg),
      ),
      padding: padding,
      child: Column(children: children),
    );
  }
}

/// 虚线分隔
class DashLine extends StatelessWidget {
  const DashLine({super.key, this.color = C.dash});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(color)),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// 提示条
class TipBox extends StatelessWidget {
  const TipBox({super.key, required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x12396955),
        border: Border.all(color: const Color(0x29396955)),
        borderRadius: BorderRadius.circular(C.rMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Tabler(icon, size: 18, color: C.tipInk)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: T.sans(C.tXs, c: C.tipInk, h: 1.6))),
        ],
      ),
    );
  }
}

/// 开关（44x26，胶囊）
class PennySwitch extends StatelessWidget {
  const PennySwitch({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44,
        height: 26,
        decoration: BoxDecoration(
          color: value ? C.primary : C.barTrack,
          borderRadius: BorderRadius.circular(C.rFull),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: const Cubic(.22, 1, .36, 1),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: const BoxDecoration(
              color: C.surface,
              shape: BoxShape.circle,
              boxShadow: [...C.shadowSm],
            ),
          ),
        ),
      ),
    );
  }
}

/// 分段控件（胶囊底 + 白片选中）
class Segmented extends StatelessWidget {
  const Segmented({
    super.key,
    required this.items,
    required this.index,
    this.onChanged,
    this.height = 44,
    this.fontSize = C.tXs,
  });

  final List<String> items;
  final int index;
  final ValueChanged<int>? onChanged;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: C.surface2, borderRadius: BorderRadius.circular(C.rFull)),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onChanged == null ? null : () => onChanged!(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? C.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(C.rFull),
                    boxShadow: i == index ? const [...C.shadowSm] : null,
                  ),
                  child: Text(
                    items[i],
                    style: T.sans(
                      fontSize,
                      c: i == index ? C.text : C.muted,
                      w: i == index ? FontWeight.w600 : FontWeight.w400,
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

/// 横向进度条
class PennyBar extends StatelessWidget {
  const PennyBar({
    super.key,
    required this.value,
    this.height = 7,
    this.color = C.primary,
    this.track = C.barTrack,
  });

  final double value;
  final double height;
  final Color color;
  final Color track;

  @override
  Widget build(BuildContext context) {
    final v = value.isNaN || value.isInfinite ? 0.0 : value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(C.rFull),
      child: Stack(
        children: [
          Container(height: height, color: track),
          FractionallySizedBox(widthFactor: v, child: Container(height: height, color: color)),
        ],
      ),
    );
  }
}

/// 空状态
class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Tabler(icon, size: 30, color: C.faint),
          const SizedBox(height: 10),
          Text(text, style: T.sans(C.tSm, c: C.faint)),
        ],
      ),
    );
  }
}

/// 环形图（donut）
class Donut extends StatelessWidget {
  const Donut({
    super.key,
    required this.segments,
    this.size = 132,
    this.stroke = 15,
    this.gap = 0,
    this.trackColor = C.barTrack,
    this.center,
  });

  final List<({double value, Color color})> segments;
  final double size;
  final double stroke;
  final double gap;
  final Color trackColor;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(segments, stroke, gap, trackColor),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments, this.stroke, this.gap, this.track);

  final List<({double value, Color color})> segments;
  final double stroke;
  final double gap;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    final total = segments.fold<double>(0, (a, b) => a + b.value);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final s in segments) {
      if (s.value <= 0) continue;
      final sweep = (s.value / total) * math.pi * 2;
      final g = gap > 0 && sweep > gap ? gap : 0.0;
      canvas.drawArc(
        rect,
        start + g / 2,
        sweep - g,
        false,
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

/// 把图片渲染成 PNG 字节（导出图片账单用）
Future<Uint8List?> captureWidget(GlobalKey key, {double pixelRatio = 2.0}) async {
  final ctx = key.currentContext;
  if (ctx == null) return null;
  final boundary = ctx.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return null;
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data?.buffer.asUint8List();
}
