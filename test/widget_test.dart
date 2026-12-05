import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pennywise/data/store.dart';
import 'package:pennywise/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('首页可以渲染出总支出与记一笔按钮', (WidgetTester tester) async {
    await Store.i.load();
    await tester.pumpWidget(const PennyApp());
    await tester.pumpAndSettle();

    expect(find.text('今天也记一笔'), findsOneWidget);
    expect(find.text('记一笔'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
  });

  test('首次启动没有任何流水，但分类与账户齐全', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.i.load();
    final now = DateTime.now();
    expect(Store.i.txns, isEmpty);
    expect(Store.i.monthExpense(now), 0);
    expect(Store.i.expenseCats, isNotEmpty);
    expect(Store.i.accounts, isNotEmpty);
  });
}
