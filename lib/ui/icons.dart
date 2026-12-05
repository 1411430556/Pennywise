// 由 tools/gen_svg_icons.py 从 design-app/assets/icons.svg 自动生成，勿手改。
import 'dart:ui';

/// 24x24 视口的描边图标路径表（Tabler outline，stroke-width 2，圆头圆角）。
final Map<String, List<Path>> _iconPaths = <String, List<Path>>{
  'home': _build(() {
    final p = Path();
    p.moveTo(5, 12);
    p.lineTo(3, 12);
    p.lineTo(12, 3);
    p.lineTo(21, 12);
    p.lineTo(19, 12);
    p.moveTo(5, 12);
    p.lineTo(5, 19);
    p.arcToPoint(Offset(7, 21), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(17, 21);
    p.arcToPoint(Offset(19, 19), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(19, 12);
    p.moveTo(9, 21);
    p.lineTo(9, 15);
    p.arcToPoint(Offset(11, 13), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(13, 13);
    p.arcToPoint(Offset(15, 15), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(15, 21);
    return p;
  }),
  'list-check': _build(() {
    final p = Path();
    p.moveTo(3.5, 5.5);
    p.lineTo(5, 7);
    p.lineTo(7.5, 4.5);
    p.moveTo(3.5, 11.5);
    p.lineTo(5, 13);
    p.lineTo(7.5, 10.5);
    p.moveTo(3.5, 17.5);
    p.lineTo(5, 19);
    p.lineTo(7.5, 16.5);
    p.moveTo(11, 6);
    p.lineTo(20, 6);
    p.moveTo(11, 12);
    p.lineTo(20, 12);
    p.moveTo(11, 18);
    p.lineTo(20, 18);
    return p;
  }),
  'chart-pie': _build(() {
    final p = Path();
    p.moveTo(10, 3.2);
    p.arcToPoint(Offset(20.8, 14), radius: Radius.elliptical(9, 9), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(19.8, 13), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(13, 13);
    p.arcToPoint(Offset(11, 11), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(11, 4);
    p.arcToPoint(Offset(10, 3.2), radius: Radius.elliptical(0.9, 0.9), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(15, 3.5);
    p.arcToPoint(Offset(20.5, 9), radius: Radius.elliptical(9, 9), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(16, 9);
    p.arcToPoint(Offset(15, 8), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(15, 3.5);
    return p;
  }),
  'user': _build(() {
    final p = Path();
    p.moveTo(8, 7);
    p.arcToPoint(Offset(16, 7), radius: Radius.elliptical(4, 4), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(8, 7), radius: Radius.elliptical(4, 4), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(6, 21);
    p.lineTo(6, 19);
    p.arcToPoint(Offset(10, 15), radius: Radius.elliptical(4, 4), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(14, 15);
    p.arcToPoint(Offset(18, 19), radius: Radius.elliptical(4, 4), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(18, 21);
    return p;
  }),
  'plus': _build(() {
    final p = Path();
    p.moveTo(12, 5);
    p.lineTo(12, 19);
    p.moveTo(5, 12);
    p.lineTo(19, 12);
    return p;
  }),
  'chevron-left': _build(() {
    final p = Path();
    p.moveTo(15, 6);
    p.lineTo(9, 12);
    p.lineTo(15, 18);
    return p;
  }),
  'chevron-right': _build(() {
    final p = Path();
    p.moveTo(9, 6);
    p.lineTo(15, 12);
    p.lineTo(9, 18);
    return p;
  }),
  'calendar': _build(() {
    final p = Path();
    p.moveTo(4, 7);
    p.arcToPoint(Offset(6, 5), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(18, 5);
    p.arcToPoint(Offset(20, 7), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(20, 19);
    p.arcToPoint(Offset(18, 21), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(6, 21);
    p.arcToPoint(Offset(4, 19), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(4, 7);
    p.moveTo(16, 3);
    p.lineTo(16, 7);
    p.moveTo(8, 3);
    p.lineTo(8, 7);
    p.moveTo(4, 11);
    p.lineTo(20, 11);
    return p;
  }),
  'wallet': _build(() {
    final p = Path();
    p.moveTo(17, 8);
    p.lineTo(17, 5);
    p.arcToPoint(Offset(16, 4), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(6, 4);
    p.arcToPoint(Offset(6, 8), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(18, 8);
    p.arcToPoint(Offset(19, 9), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(19, 12);
    p.moveTo(19, 16);
    p.lineTo(19, 19);
    p.arcToPoint(Offset(18, 20), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(6, 20);
    p.arcToPoint(Offset(4, 18), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(4, 6);
    p.moveTo(20, 12);
    p.lineTo(20, 16);
    p.lineTo(16, 16);
    p.arcToPoint(Offset(16, 12), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(20, 12);
    return p;
  }),
  'credit-card': _build(() {
    final p = Path();
    p.moveTo(3, 8);
    p.arcToPoint(Offset(6, 5), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(18, 5);
    p.arcToPoint(Offset(21, 8), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(21, 16);
    p.arcToPoint(Offset(18, 19), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(6, 19);
    p.arcToPoint(Offset(3, 16), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(3, 8);
    p.moveTo(3, 10);
    p.lineTo(21, 10);
    p.moveTo(7, 15);
    p.lineTo(7.01, 15);
    p.moveTo(11, 15);
    p.lineTo(13, 15);
    return p;
  }),
  'settings': _build(() {
    final p = Path();
    p.moveTo(10.325, 4.317);
    p.cubicTo(10.751, 2.561, 13.249, 2.561, 13.675, 4.317);
    p.arcToPoint(Offset(16.248, 5.383), radius: Radius.elliptical(1.724, 1.724), rotation: 0, largeArc: false, clockwise: false);
    p.cubicTo(17.791, 4.443, 19.558, 6.209, 18.618, 7.753);
    p.arcToPoint(Offset(19.683, 10.325), radius: Radius.elliptical(1.724, 1.724), rotation: 0, largeArc: false, clockwise: false);
    p.cubicTo(21.439, 10.751, 21.439, 13.249, 19.683, 13.675);
    p.arcToPoint(Offset(18.617, 16.248), radius: Radius.elliptical(1.724, 1.724), rotation: 0, largeArc: false, clockwise: false);
    p.cubicTo(19.557, 17.791, 17.791, 19.558, 16.247, 18.618);
    p.arcToPoint(Offset(13.675, 19.683), radius: Radius.elliptical(1.724, 1.724), rotation: 0, largeArc: false, clockwise: false);
    p.cubicTo(13.249, 21.439, 10.751, 21.439, 10.325, 19.683);
    p.arcToPoint(Offset(7.752, 18.617), radius: Radius.elliptical(1.724, 1.724), rotation: 0, largeArc: false, clockwise: false);
    p.cubicTo(6.209, 19.557, 4.442, 17.791, 5.382, 16.247);
    p.arcToPoint(Offset(4.317, 13.675), radius: Radius.elliptical(1.724, 1.724), rotation: 0, largeArc: false, clockwise: false);
    p.cubicTo(2.561, 13.249, 2.561, 10.751, 4.317, 10.325);
    p.arcToPoint(Offset(5.383, 7.752), radius: Radius.elliptical(1.724, 1.724), rotation: 0, largeArc: false, clockwise: false);
    p.cubicTo(4.443, 6.209, 6.209, 4.442, 7.753, 5.382);
    p.cubicTo(8.753, 5.99, 10.049, 5.452, 10.325, 4.317);
    p.moveTo(9, 12);
    p.arcToPoint(Offset(15, 12), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(9, 12), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: false);
    return p;
  }),
  'bell': _build(() {
    final p = Path();
    p.moveTo(10, 5);
    p.arcToPoint(Offset(14, 5), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: true);
    p.arcToPoint(Offset(18, 11), radius: Radius.elliptical(7, 7), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(18, 14);
    p.arcToPoint(Offset(20, 17), radius: Radius.elliptical(4, 4), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(4, 17);
    p.arcToPoint(Offset(6, 14), radius: Radius.elliptical(4, 4), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(6, 11);
    p.arcToPoint(Offset(10, 5), radius: Radius.elliptical(7, 7), rotation: 0, largeArc: false, clockwise: true);
    p.moveTo(9, 17);
    p.lineTo(9, 18);
    p.arcToPoint(Offset(15, 18), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(15, 17);
    return p;
  }),
  'search': _build(() {
    final p = Path();
    p.moveTo(3, 10);
    p.arcToPoint(Offset(17, 10), radius: Radius.elliptical(7, 7), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(3, 10), radius: Radius.elliptical(7, 7), rotation: 0, largeArc: true, clockwise: false);
    p.moveTo(21, 21);
    p.lineTo(15, 15);
    return p;
  }),
  'x': _build(() {
    final p = Path();
    p.moveTo(18, 6);
    p.lineTo(6, 18);
    p.moveTo(6, 6);
    p.lineTo(18, 18);
    return p;
  }),
  'check': _build(() {
    final p = Path();
    p.moveTo(5, 12);
    p.lineTo(10, 17);
    p.lineTo(20, 7);
    return p;
  }),
  'coffee': _build(() {
    final p = Path();
    p.moveTo(3, 14);
    p.cubicTo(3.83, 14.642, 5.077, 15.017, 6.5, 15);
    p.cubicTo(7.923, 15.017, 9.17, 14.642, 10, 14);
    p.cubicTo(10.83, 13.358, 12.077, 12.983, 13.5, 13);
    p.cubicTo(14.923, 12.983, 16.17, 13.358, 17, 14);
    p.moveTo(8, 3);
    p.arcToPoint(Offset(7, 5), radius: Radius.elliptical(2.4, 2.4), rotation: 0, largeArc: false, clockwise: false);
    p.arcToPoint(Offset(8, 7), radius: Radius.elliptical(2.4, 2.4), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(12, 3);
    p.arcToPoint(Offset(11, 5), radius: Radius.elliptical(2.4, 2.4), rotation: 0, largeArc: false, clockwise: false);
    p.arcToPoint(Offset(12, 7), radius: Radius.elliptical(2.4, 2.4), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(3, 10);
    p.lineTo(17, 10);
    p.lineTo(17, 15);
    p.arcToPoint(Offset(11, 21), radius: Radius.elliptical(6, 6), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(9, 21);
    p.arcToPoint(Offset(3, 15), radius: Radius.elliptical(6, 6), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(3, 10);
    p.moveTo(16.746, 16.726);
    p.arcToPoint(Offset(16.998, 11.171), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: true, clockwise: false);
    return p;
  }),
  'bus': _build(() {
    final p = Path();
    p.moveTo(4, 17);
    p.arcToPoint(Offset(8, 17), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(4, 17), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.moveTo(16, 17);
    p.arcToPoint(Offset(20, 17), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(16, 17), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.moveTo(4, 17);
    p.lineTo(2, 17);
    p.lineTo(2, 6);
    p.arcToPoint(Offset(3, 5), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(17, 5);
    p.arcToPoint(Offset(22, 12), radius: Radius.elliptical(5, 7), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(22, 17);
    p.lineTo(20, 17);
    p.moveTo(16, 17);
    p.lineTo(8, 17);
    p.moveTo(16, 5);
    p.lineTo(17.5, 12);
    p.lineTo(22, 12);
    p.moveTo(2, 10);
    p.lineTo(17, 10);
    p.moveTo(7, 5);
    p.lineTo(7, 10);
    p.moveTo(12, 5);
    p.lineTo(12, 10);
    return p;
  }),
  'shopping-cart': _build(() {
    final p = Path();
    p.moveTo(4, 19);
    p.arcToPoint(Offset(8, 19), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(4, 19), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.moveTo(15, 19);
    p.arcToPoint(Offset(19, 19), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(15, 19), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.moveTo(17, 17);
    p.lineTo(6, 17);
    p.lineTo(6, 3);
    p.lineTo(4, 3);
    p.moveTo(6, 5);
    p.lineTo(20, 6);
    p.lineTo(19, 13);
    p.lineTo(6, 13);
    return p;
  }),
  'pill': _build(() {
    final p = Path();
    p.moveTo(4.5, 12.5);
    p.lineTo(12.5, 4.5);
    p.arcToPoint(Offset(19.5, 11.5), radius: Radius.elliptical(4.94, 4.94), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(11.5, 19.5);
    p.arcToPoint(Offset(4.5, 12.5), radius: Radius.elliptical(4.94, 4.94), rotation: 0, largeArc: false, clockwise: true);
    p.moveTo(8.5, 8.5);
    p.lineTo(15.5, 15.5);
    return p;
  }),
  'book': _build(() {
    final p = Path();
    p.moveTo(3, 19);
    p.arcToPoint(Offset(12, 19), radius: Radius.elliptical(9, 9), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(21, 19), radius: Radius.elliptical(9, 9), rotation: 0, largeArc: false, clockwise: true);
    p.moveTo(3, 6);
    p.arcToPoint(Offset(12, 6), radius: Radius.elliptical(9, 9), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(21, 6), radius: Radius.elliptical(9, 9), rotation: 0, largeArc: false, clockwise: true);
    p.moveTo(3, 6);
    p.lineTo(3, 19);
    p.moveTo(12, 6);
    p.lineTo(12, 19);
    p.moveTo(21, 6);
    p.lineTo(21, 19);
    return p;
  }),
  'coins': _build(() {
    final p = Path();
    p.moveTo(9, 14);
    p.cubicTo(9, 15.657, 11.686, 17, 15, 17);
    p.cubicTo(18.314, 17, 21, 15.657, 21, 14);
    p.cubicTo(21, 12.343, 18.314, 11, 15, 11);
    p.cubicTo(11.686, 11, 9, 12.343, 9, 14);
    p.moveTo(9, 14);
    p.lineTo(9, 18);
    p.cubicTo(9, 19.656, 11.686, 21, 15, 21);
    p.cubicTo(18.314, 21, 21, 19.656, 21, 18);
    p.lineTo(21, 14);
    p.moveTo(3, 6);
    p.cubicTo(3, 7.072, 4.144, 8.062, 6, 8.598);
    p.cubicTo(7.856, 9.134, 10.144, 9.134, 12, 8.598);
    p.cubicTo(13.856, 8.062, 15, 7.072, 15, 6);
    p.cubicTo(15, 4.928, 13.856, 3.938, 12, 3.402);
    p.cubicTo(10.144, 2.866, 7.856, 2.866, 6, 3.402);
    p.cubicTo(4.144, 3.938, 3, 4.928, 3, 6);
    p.moveTo(3, 6);
    p.lineTo(3, 16);
    p.cubicTo(3, 16.888, 3.772, 17.45, 5, 18);
    p.moveTo(3, 11);
    p.cubicTo(3, 11.888, 3.772, 12.45, 5, 13);
    return p;
  }),
  'gift': _build(() {
    final p = Path();
    p.moveTo(3, 9);
    p.arcToPoint(Offset(4, 8), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(20, 8);
    p.arcToPoint(Offset(21, 9), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(21, 11);
    p.arcToPoint(Offset(20, 12), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(4, 12);
    p.arcToPoint(Offset(3, 11), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(3, 9);
    p.moveTo(12, 8);
    p.lineTo(12, 21);
    p.moveTo(19, 12);
    p.lineTo(19, 19);
    p.arcToPoint(Offset(17, 21), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(7, 21);
    p.arcToPoint(Offset(5, 19), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(5, 12);
    p.moveTo(7.5, 8);
    p.arcToPoint(Offset(7.5, 3), radius: Radius.elliptical(2.5, 2.5), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(12, 8), radius: Radius.elliptical(4.8, 8), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(16.5, 3), radius: Radius.elliptical(4.8, 8), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(16.5, 8), radius: Radius.elliptical(2.5, 2.5), rotation: 0, largeArc: false, clockwise: true);
    return p;
  }),
  'music': _build(() {
    final p = Path();
    p.moveTo(3, 17);
    p.arcToPoint(Offset(9, 17), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(3, 17), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(13, 17);
    p.arcToPoint(Offset(19, 17), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(13, 17), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(9, 17);
    p.lineTo(9, 4);
    p.lineTo(19, 4);
    p.lineTo(19, 17);
    p.moveTo(9, 8);
    p.lineTo(19, 8);
    return p;
  }),
  'phone': _build(() {
    final p = Path();
    p.moveTo(5, 4);
    p.lineTo(9, 4);
    p.lineTo(11, 9);
    p.lineTo(8.5, 10.5);
    p.arcToPoint(Offset(13.5, 15.5), radius: Radius.elliptical(11, 11), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(15, 13);
    p.lineTo(20, 15);
    p.lineTo(20, 19);
    p.arcToPoint(Offset(18, 21), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(3, 6), radius: Radius.elliptical(16, 16), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(5, 4), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    return p;
  }),
  'pencil': _build(() {
    final p = Path();
    p.moveTo(4, 20);
    p.lineTo(8, 20);
    p.lineTo(18.5, 9.5);
    p.arcToPoint(Offset(14.5, 5.5), radius: Radius.elliptical(2.828, 2.828), rotation: 0, largeArc: true, clockwise: false);
    p.lineTo(4, 16);
    p.lineTo(4, 20);
    p.moveTo(13.5, 6.5);
    p.lineTo(17.5, 10.5);
    return p;
  }),
  'camera': _build(() {
    final p = Path();
    p.moveTo(5, 7);
    p.lineTo(6, 7);
    p.arcToPoint(Offset(8, 5), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: false);
    p.arcToPoint(Offset(9, 4), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(15, 4);
    p.arcToPoint(Offset(16, 5), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(18, 7), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: false);
    p.lineTo(19, 7);
    p.arcToPoint(Offset(21, 9), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(21, 18);
    p.arcToPoint(Offset(19, 20), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(5, 20);
    p.arcToPoint(Offset(3, 18), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(3, 9);
    p.arcToPoint(Offset(5, 7), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: true);
    p.moveTo(9, 13);
    p.arcToPoint(Offset(15, 13), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(9, 13), radius: Radius.elliptical(3, 3), rotation: 0, largeArc: false, clockwise: false);
    return p;
  }),
  'qrcode': _build(() {
    final p = Path();
    p.moveTo(4, 5);
    p.arcToPoint(Offset(5, 4), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(9, 4);
    p.arcToPoint(Offset(10, 5), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(10, 9);
    p.arcToPoint(Offset(9, 10), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(5, 10);
    p.arcToPoint(Offset(4, 9), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(4, 5);
    p.moveTo(7, 17);
    p.lineTo(7, 17.01);
    p.moveTo(14, 5);
    p.arcToPoint(Offset(15, 4), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(19, 4);
    p.arcToPoint(Offset(20, 5), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(20, 9);
    p.arcToPoint(Offset(19, 10), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(15, 10);
    p.arcToPoint(Offset(14, 9), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(14, 5);
    p.moveTo(7, 7);
    p.lineTo(7, 7.01);
    p.moveTo(4, 15);
    p.arcToPoint(Offset(5, 14), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(9, 14);
    p.arcToPoint(Offset(10, 15), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(10, 19);
    p.arcToPoint(Offset(9, 20), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(5, 20);
    p.arcToPoint(Offset(4, 19), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(4, 15);
    p.moveTo(17, 7);
    p.lineTo(17, 7.01);
    p.moveTo(14, 14);
    p.lineTo(17, 14);
    p.moveTo(20, 14);
    p.lineTo(20, 14.01);
    p.moveTo(14, 14);
    p.lineTo(14, 17);
    p.moveTo(14, 20);
    p.lineTo(17, 20);
    p.moveTo(17, 17);
    p.lineTo(20, 17);
    p.moveTo(20, 17);
    p.lineTo(20, 20);
    return p;
  }),
  'dots': _build(() {
    final p = Path();
    p.moveTo(4, 12);
    p.arcToPoint(Offset(6, 12), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(4, 12), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: true, clockwise: false);
    p.moveTo(11, 12);
    p.arcToPoint(Offset(13, 12), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(11, 12), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: true, clockwise: false);
    p.moveTo(18, 12);
    p.arcToPoint(Offset(20, 12), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(18, 12), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: true, clockwise: false);
    return p;
  }),
  'cash': _build(() {
    final p = Path();
    p.moveTo(7, 15);
    p.lineTo(4, 15);
    p.arcToPoint(Offset(3, 14), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(3, 6);
    p.arcToPoint(Offset(4, 5), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(16, 5);
    p.arcToPoint(Offset(17, 6), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(17, 9);
    p.moveTo(7, 10);
    p.arcToPoint(Offset(8, 9), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(20, 9);
    p.arcToPoint(Offset(21, 10), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(21, 18);
    p.arcToPoint(Offset(20, 19), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(8, 19);
    p.arcToPoint(Offset(7, 18), radius: Radius.elliptical(1, 1), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(7, 10);
    p.moveTo(12, 14);
    p.arcToPoint(Offset(16, 14), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: true, clockwise: false);
    p.arcToPoint(Offset(12, 14), radius: Radius.elliptical(2, 2), rotation: 0, largeArc: false, clockwise: false);
    return p;
  }),
  'refresh': _build(() {
    final p = Path();
    p.moveTo(20, 11);
    p.arcToPoint(Offset(4.5, 9), radius: Radius.elliptical(8.1, 8.1), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(4, 5);
    p.lineTo(4, 9);
    p.lineTo(8, 9);
    p.moveTo(4, 13);
    p.arcToPoint(Offset(19.5, 15), radius: Radius.elliptical(8.1, 8.1), rotation: 0, largeArc: false, clockwise: false);
    p.moveTo(20, 19);
    p.lineTo(20, 15);
    p.lineTo(16, 15);
    return p;
  }),
  // 以下为滑动行与分类锁用的补充图标（20x20 视口，等比放大到 24）。
  'star': _build(() {
    final p = Path();
    p.moveTo(12, 2.88);
    p.lineTo(14.76, 8.4);
    p.lineTo(20.76, 9.24);
    p.lineTo(16.44, 13.44);
    p.lineTo(17.52, 19.44);
    p.lineTo(12, 16.56);
    p.lineTo(6.48, 19.44);
    p.lineTo(7.56, 13.44);
    p.lineTo(3.24, 9.24);
    p.lineTo(9.24, 8.4);
    p.close();
    return p;
  }, filled: true),
  'pin': _build(() {
    final p = Path();
    p.moveTo(8.16, 4.2);
    p.lineTo(15.84, 4.2);
    p.lineTo(14.76, 9.96);
    p.lineTo(17.88, 12.84);
    p.lineTo(17.88, 14.4);
    p.lineTo(6.12, 14.4);
    p.lineTo(6.12, 12.84);
    p.lineTo(9.24, 9.96);
    p.close();
    p.moveTo(12, 14.4);
    p.lineTo(12, 19.92);
    return p;
  }),
  'trash': _build(() {
    final p = Path();
    p.moveTo(5.04, 6.96);
    p.lineTo(18.96, 6.96);
    p.moveTo(9.36, 6.96);
    p.lineTo(9.36, 5.16);
    p.arcToPoint(Offset(10.44, 4.08), radius: Radius.elliptical(1.08, 1.08), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(13.56, 4.08);
    p.arcToPoint(Offset(14.64, 5.16), radius: Radius.elliptical(1.08, 1.08), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(14.64, 6.96);
    p.moveTo(6.96, 6.96);
    p.lineTo(7.92, 18.72);
    p.arcToPoint(Offset(9.24, 19.92), radius: Radius.elliptical(1.32, 1.32), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(14.76, 19.92);
    p.arcToPoint(Offset(16.08, 18.72), radius: Radius.elliptical(1.32, 1.32), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(17.04, 6.96);
    return p;
  }),
  'lock': _build(() {
    final p = Path();
    p.moveTo(7.2, 10.8);
    p.lineTo(16.8, 10.8);
    p.arcToPoint(Offset(18, 12), radius: Radius.elliptical(1.2, 1.2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(18, 18);
    p.arcToPoint(Offset(16.8, 19.2), radius: Radius.elliptical(1.2, 1.2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(7.2, 19.2);
    p.arcToPoint(Offset(6, 18), radius: Radius.elliptical(1.2, 1.2), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(6, 12);
    p.arcToPoint(Offset(7.2, 10.8), radius: Radius.elliptical(1.2, 1.2), rotation: 0, largeArc: false, clockwise: true);
    p.moveTo(8.4, 10.8);
    p.lineTo(8.4, 7.2);
    p.arcToPoint(Offset(12, 3.6), radius: Radius.elliptical(3.6, 3.6), rotation: 0, largeArc: false, clockwise: true);
    p.arcToPoint(Offset(15.6, 7.2), radius: Radius.elliptical(3.6, 3.6), rotation: 0, largeArc: false, clockwise: true);
    p.lineTo(15.6, 10.8);
    return p;
  }),
};

List<Path> _build(Path Function() f, {bool filled = false}) => <Path>[f()];

/// 需要填充（而非描边）的图标。
const Set<String> filledIcons = <String>{'star'};

/// 取图标路径（缓存后复用，避免每帧重建）。
List<Path>? iconPaths(String name) => _iconPaths[name];

/// 全部图标名，供设置页「图标预览」使用。
List<String> get iconNames => _iconPaths.keys.toList(growable: false);
