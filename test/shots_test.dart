import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pennywise/data/store.dart';
import 'package:pennywise/main.dart';
import 'package:pennywise/pages/accounts_page.dart';
import 'package:pennywise/pages/add_page.dart';
import 'package:pennywise/pages/budget_page.dart';
import 'package:pennywise/pages/categories_page.dart';
import 'package:pennywise/pages/export_page.dart';
import 'package:pennywise/pages/recurring_page.dart';
import 'package:pennywise/pages/settings_page.dart';
import 'package:pennywise/theme/tokens.dart';

Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  await loader.load();
}

Future<void> _boot() async {
  SharedPreferences.setMockInitialValues({});
  await Store.i.load();
  if (File('C:/Windows/Fonts/msyh.ttc').existsSync()) {
    await _loadFont('Inter', 'C:/Windows/Fonts/msyh.ttc');
    await _loadFont('PingFang SC', 'C:/Windows/Fonts/msyh.ttc');
    await _loadFont('Microsoft YaHei', 'C:/Windows/Fonts/msyh.ttc');
    await _loadFont('Noto Sans CJK SC', 'C:/Windows/Fonts/msyh.ttc');
    await _loadFont('sans-serif', 'C:/Windows/Fonts/msyh.ttc');
  }
  await _loadFont('ZCOOLXiaoWei', 'assets/fonts/ZCOOLXiaoWei-Regular.ttf');
}

/// 截图基准是在本机用 Windows 中文字体（微软雅黑）渲染出来的，
/// Linux CI 上字体不同必然像素不一致，所以只在有该字体时跑。
final bool _canShoot = File('C:/Windows/Fonts/msyh.ttc').existsSync();

void main() {
  if (!_canShoot) {
    test('golden 截图需要本机中文字体（微软雅黑）', () {},
        skip: '跳过：本机没有 C:/Windows/Fonts/msyh.ttc');
    return;
  }

  testWidgets('shot: 首页', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(const PennyApp());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01_home.png'),
    );
  });

  testWidgets('shot: 明细', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(const PennyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('明细'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02_records.png'),
    );
  });

  testWidgets('shot: 统计', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(const PennyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('统计'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03_stats.png'),
    );
  });

  testWidgets('shot: 我的', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(const PennyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04_me.png'),
    );
  });

  testWidgets('shot: 记一笔', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), debugShowCheckedModeBanner: false, home: AddPage(now: DateTime(2026, 12, 5, 9, 12))));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05_add.png'),
    );
  });

  testWidgets('shot: 账户', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), debugShowCheckedModeBanner: false, home: AccountsPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06_accounts.png'),
    );
  });

  testWidgets('shot: 预算', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), debugShowCheckedModeBanner: false, home: BudgetPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/07_budget.png'),
    );
  });

  testWidgets('shot: 定期账单', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), debugShowCheckedModeBanner: false, home: RecurringPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/08_recurring.png'),
    );
  });

  testWidgets('shot: 分类管理', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), debugShowCheckedModeBanner: false, home: CategoriesPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/09_categories.png'),
    );
  });

  testWidgets('shot: 导出', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), debugShowCheckedModeBanner: false, home: ExportPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/10_export.png'),
    );
  });

  testWidgets('shot: 设置', (tester) async {
    await _boot();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), debugShowCheckedModeBanner: false, home: SettingsPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/11_settings.png'),
    );
  });
}
