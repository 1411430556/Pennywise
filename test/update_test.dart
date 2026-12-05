import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pennywise/models/release_info.dart';
import 'package:pennywise/services/update_service.dart';
import 'package:pennywise/state/update_controller.dart';
import 'package:pennywise/theme/tokens.dart';
import 'package:pennywise/ui/update_sheet.dart';

/// 返回固定版本的假服务，避免测试真的访问 GitHub
class _FakeService extends UpdateService {
  _FakeService(this.release);

  final ReleaseInfo release;
  int calls = 0;

  @override
  Future<LatestReleaseResult> fetchLatest({String? etag}) async {
    calls++;
    return LatestReleaseResult(release: release, etag: '"fake"');
  }
}

ReleaseInfo _release(String version) => ReleaseInfo(
  version: version,
  tag: 'v$version',
  body: '## 修正\n\n- 记账页布局重排\n- 保存按钮改为竖长条',
  publishedAt: DateTime(2026, 12, 5),
  assets: [
    ReleaseAsset(
      name: 'pennywise-$version.apk',
      size: 54884014,
      downloadUrl: 'https://example.com/pennywise-$version.apk',
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Pennywise',
      packageName: 'com.pennywise.pennywise',
      version: '1.0.2',
      buildNumber: '3',
      buildSignature: '',
    );
  });

  test('启动静默检查：远端版本更高时标记为有新版本', () async {
    final service = _FakeService(_release('1.0.3'));
    final controller = UpdateController(service: service);

    await controller.autoCheck();

    expect(service.calls, 1);
    expect(controller.hasUpdate, isTrue);
    expect(controller.phase, UpdatePhase.available);
    expect(controller.release?.version, '1.0.3');
    expect(controller.asset?.name, 'pennywise-1.0.3.apk');
  });

  test('启动静默检查：版本相同时不提示', () async {
    final service = _FakeService(_release('1.0.2'));
    final controller = UpdateController(service: service);

    await controller.autoCheck();

    expect(controller.hasUpdate, isFalse);
    expect(controller.phase, UpdatePhase.upToDate);
  });

  testWidgets('自动弹窗展示版本号、更新内容与两个选择', (tester) async {
    final service = _FakeService(_release('1.0.3'));
    final controller = UpdateController(service: service);
    // 用 runAsync 跑真实异步：测试环境里 path_provider 的平台通道不会返回，
    // 走 fake async 会一直挂着
    await tester.runAsync(() => controller.autoCheck());

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showUpdateDialog(context, controller),
            child: const Text('打开'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    // 弹窗有入场动画，用有限次 pump，避免 pumpAndSettle 被无限动画卡住
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('发现新版本 v1.0.3'), findsOneWidget);
    expect(find.textContaining('记账页布局重排'), findsOneWidget);
    expect(find.text('立即更新'), findsOneWidget);
    expect(find.text('以后再说'), findsOneWidget);

    // 点遮罩不应关闭
    await tester.tapAt(const Offset(4, 4));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('发现新版本 v1.0.3'), findsOneWidget);

    // 点「以后再说」才关闭
    await tester.tap(find.text('以后再说'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('发现新版本 v1.0.3'), findsNothing);
  });
}
