import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/store.dart';
import 'services/storage_service.dart';
import 'state/update_controller.dart';
import 'pages/add_page.dart';
import 'pages/home_page.dart';
import 'pages/me_page.dart';
import 'pages/records_page.dart';
import 'pages/stats_page.dart';
import 'theme/tokens.dart';
import 'ui/tabbar.dart';
import 'ui/update_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.i.load();
  await StorageService.instance.init();
  runApp(const PennyApp());
}

class PennyApp extends StatelessWidget {
  const PennyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pennywise',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  bool _updateDialogShown = false;

  @override
  void initState() {
    super.initState();
    // 每次打开 App 都静默查一次更新；有新版本就弹出对话框，用户可选择更新或稍后
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdateOnStart());
  }

  Future<void> _checkUpdateOnStart() async {
    try {
      await updateController.autoCheck();
    } catch (_) {
      return; // 检查失败保持安静，不打扰用户
    }
    if (!mounted || _updateDialogShown || !updateController.hasUpdate) return;
    _updateDialogShown = true;
    await showUpdateDialog(context, updateController);
    // 关掉弹窗后让设置页的红点状态同步刷新
    if (mounted) setState(() {});
  }

  void _open(int i) => setState(() => _index = i);

  Future<void> _add() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddPage()));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: C.bg,
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _index,
              children: [
                HomePage(onOpenRecords: () => _open(1)),
                RecordsPage(onOpenStats: () => _open(2)),
                const StatsPage(),
                const MePage(),
              ],
            ),
          ),
          bottomNavigationBar: PennyTabBar(index: _index, onTap: _open, onAdd: _add),
        );
      },
    );
  }
}
