import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'widgets.dart';

/// 底部导航：首页 / 明细 / ＋ / 统计 / 我的
class PennyTabBar extends StatelessWidget {
  const PennyTabBar({super.key, required this.index, required this.onTap, required this.onAdd});

  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final h = C.tabbarH + bottom;
    return SizedBox(
      height: h,
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xF0F7EFE0),
              border: Border(top: BorderSide(color: C.line)),
            ),
            padding: EdgeInsets.only(bottom: bottom),
            child: Row(
              children: [
                _tab('home', '首页', 0),
                _tab('list-check', '明细', 1),
                Expanded(child: _addButton()),
                _tab('chart-pie', '统计', 2),
                _tab('user', '我的', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(String icon, String label, int i) {
    final on = index == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Tabler(icon, size: 22, color: on ? C.primaryDeep : C.inkSoft),
            const SizedBox(height: 3),
            Text(
              label,
              style: T.sans(C.tXs, c: on ? C.primaryDeep : C.inkSoft, w: on ? FontWeight.w500 : FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addButton() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onAdd,
      child: Center(
        child: Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(
            color: C.accent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Color(0xD94A3625), blurRadius: 18, offset: Offset(0, 8), spreadRadius: -6),
              BoxShadow(color: C.bg, blurRadius: 0, spreadRadius: 4),
            ],
          ),
          child: const Center(child: Tabler('plus', size: 24, color: C.primaryInk)),
        ),
      ),
    );
  }
}
