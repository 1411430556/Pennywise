import 'package:material_ui/material_ui.dart';

import '../data/store.dart';
import '../state/update_controller.dart';
import '../theme/tokens.dart';
import '../ui/kit.dart';
import '../ui/widgets.dart';
import '../ui/update_sheet.dart';
import '../util/fmt.dart';

/// 设置：设计稿 settings.html
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    return PageScaffold(
      padding: const EdgeInsets.fromLTRB(C.pageX, 0, C.pageX, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopBar(
            title: '设置',
            left: IcoButton('chevron-left', onTap: () => Navigator.of(context).maybePop()),
          ),
          const GroupTitle('提醒'),
          _grp([
            ItRow(
              icon: 'bell',
              label: '每日记账提醒',
              trailing: PennySwitch(
                value: s.dailyReminder,
                onChanged: (v) => _pref(() => s.dailyReminder = v),
              ),
            ),
            ItRow(
              icon: 'calendar',
              label: '提醒时间',
              value: s.reminderTime,
              onTap: () => _pickTime(context),
            ),
            ItRow(
              icon: 'chart-pie',
              label: '超预算提醒',
              last: true,
              trailing: PennySwitch(
                value: s.overBudgetAlert,
                onChanged: (v) => _pref(() => s.overBudgetAlert = v),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          const GroupTitle('记账偏好'),
          _grp([
            ItRow(
              icon: 'wallet',
              label: '默认账户',
              value: s.accountOf(s.defaultAccountId)?.name ?? '现金',
              onTap: () => _pickDefaultAccount(context),
            ),
            ItRow(
              icon: 'list-check',
              label: '默认分类',
              value: s.categoryOf(s.defaultCategoryId)?.name ?? '餐饮',
              onTap: () => _pickDefaultCategory(context),
            ),
            ItRow(
              icon: 'coins',
              label: '货币',
              value: '人民币 ¥',
              last: false,
              onTap: () {},
            ),
            ItRow(
              icon: 'calendar',
              label: '每月起始日',
              value: '每月 ${s.monthStartDay} 日',
              last: true,
              onTap: () => _pickStartDay(context),
            ),
          ]),
          const SizedBox(height: 20),
          const GroupTitle('隐私与安全'),
          _grp([
            ItRow(icon: 'wallet', label: '导出与备份', value: 'CSV / 图片', onTap: () {}),
            ItRow(
              icon: 'trash',
              label: '清空所有数据',
              last: true,
              onTap: () => _clearAll(context),
            ),
          ]),
          const SizedBox(height: 20),
          const GroupTitle('关于'),
          _grp([
            AnimatedBuilder(
              animation: updateController,
              builder: (context, _) {
                final c = updateController;
                final busy = c.phase == UpdatePhase.checking;
                return ItRow(
                  icon: 'refresh',
                  label: '检查更新',
                  value: busy
                      ? '检查中…'
                      : (c.currentVersionName.isEmpty ? '—' : 'v${c.currentVersionName}'),
                  valueColor: c.hasUnseenUpdate ? C.primaryDeep : null,
                  last: true,
                  trailing: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: C.accent),
                        )
                      : (c.hasUnseenUpdate
                          ? Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: const BoxDecoration(color: C.primary, shape: BoxShape.circle),
                            )
                          : null),
                  onTap: () => _checkUpdate(context),
                );
              },
            ),
          ]),
          const SizedBox(height: 26),
          Column(
            children: [
              Text('Pennywise', style: T.display(C.tMd, c: C.muted)),
              const SizedBox(height: 6),
              Text('数据只存在本机', style: T.sans(C.tXs, c: C.faint)),
              const SizedBox(height: 3),
              Text('记账 ${Store.i.totalMonthCount} 个月 · 共 ${Fmt.thousands(Store.i.totalTxnCount)} 笔',
                  style: T.sans(C.tXs, c: C.faint)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _grp(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xB3FEF9EF),
        border: Border.all(color: C.cardBorder),
        borderRadius: BorderRadius.circular(C.rLg),
      ),
      child: Column(children: children),
    );
  }

  void _pref(VoidCallback fn) async {
    Store.i.setPref(fn);
    setState(() {});
  }

  void _pickTime(BuildContext context) {
    final s = Store.i;
    final parts = s.reminderTime.split(':');
    showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.first) ?? 21,
        minute: int.tryParse(parts.last) ?? 30,
      ),
    ).then((v) {
      if (v != null) {
        _pref(() => s.reminderTime =
            '${v.hour.toString().padLeft(2, '0')}:${v.minute.toString().padLeft(2, '0')}');
      }
    });
  }

  void _pickDefaultAccount(BuildContext context) {
    final s = Store.i;
    showSheet<void>(context, SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '默认账户'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              children: [
                for (var i = 0; i < s.accounts.length; i++)
                  GestureDetector(
                    onTap: () {
                      _pref(() => s.defaultAccountId = s.accounts[i].id);
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        border: i == s.accounts.length - 1
                            ? null
                            : const Border(bottom: BorderSide(color: C.dash)),
                      ),
                      child: Row(
                        children: [
                          IcoBox(s.accounts[i].icon, size: 32, radius: 10, iconSize: 17),
                          const SizedBox(width: 12),
                          Expanded(child: Text(s.accounts[i].name, style: T.sans(C.tSm, c: C.text))),
                          if (s.accounts[i].id == s.defaultAccountId)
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
    )).then((_) => setState(() {}));
  }

  void _pickDefaultCategory(BuildContext context) {
    final s = Store.i;
    showSheet<void>(context, SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '默认分类'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in s.expenseCats)
                  GestureDetector(
                    onTap: () {
                      _pref(() => s.defaultCategoryId = c.id);
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: c.id == s.defaultCategoryId ? C.accent : C.surface2,
                        borderRadius: BorderRadius.circular(C.rMd),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Tabler(c.icon,
                              size: 17,
                              color: c.id == s.defaultCategoryId ? C.primaryInk : C.icoInk),
                          const SizedBox(width: 6),
                          Text(c.name,
                              style: T.sans(C.tXs,
                                  c: c.id == s.defaultCategoryId ? C.primaryInk : C.text)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }

  void _pickStartDay(BuildContext context) {
    final s = Store.i;
    showSheet<void>(context, SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(title: '每月起始日'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var d = 1; d <= 28; d++)
                  GestureDetector(
                    onTap: () {
                      _pref(() => s.monthStartDay = d);
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: 52,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: d == s.monthStartDay ? C.accent : C.surface2,
                        borderRadius: BorderRadius.circular(C.rMd),
                      ),
                      child: Text('$d 日',
                          style: T.sans(C.tXs,
                              c: d == s.monthStartDay ? C.primaryInk : C.text)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    )).then((_) => setState(() {}));
  }

  void _clearAll(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(C.rLg)),
        title: Text('清空所有数据？', style: T.display(C.tLg, c: C.text)),
        content: Text('所有记账记录、账户和分类都会恢复成初始状态，无法撤销。',
            style: T.sans(C.tSm, c: C.muted).copyWith(height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('取消', style: T.sans(C.tSm, c: C.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('清空', style: T.sans(C.tSm, c: C.over, w: FontWeight.w600)),
          ),
        ],
      ),
    ).then((ok) async {
      if (ok == true) {
        await Store.i.clearAll();
        if (mounted) setState(() {});
      }
    });
  }

  /// 手动检查：打开弹层并强制请求一次（不等 30 分钟节流）
  Future<void> _checkUpdate(BuildContext context) async {
    final c = updateController;
    final wasAvailable = c.phase == UpdatePhase.available;
    showUpdateSheet(context, c);
    // 已发现新版本时不再重复请求，弹层直接展示可下载状态
    if (!wasAvailable) {
      await c.check();
    }
    c.markSeen();
  }
}
