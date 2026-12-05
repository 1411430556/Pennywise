# Pennywise

一款本地优先的安卓记账 App：纸质账本质感的界面，支出 / 收入 / 转账三类流水，账户、预算、定期账单、分类、统计、导出一应俱全。数据只存在手机本机，不联网、不上传、不需要账号。

<p>
  <img src="docs/screens/home.png" width="24%" alt="首页" />
  <img src="docs/screens/stats.png" width="24%" alt="统计" />
  <img src="docs/screens/records.png" width="24%" alt="明细" />
  <img src="docs/screens/add.png" width="24%" alt="记一笔" />
</p>

## 功能

- **记一笔**：支出 / 收入 / 转账，分类、账户、日期时间、备注，自带数字键盘。
- **首页**：本月支出与环比、收入、预算进度、今日支出与今日流水。
- **明细**：按月查看全部流水，按天分组，左滑删除、点击编辑。
- **统计**：周 / 月 / 年三种周期，总支出与环比、分类占比环形图、近七天柱状图、分类排行。
- **账户**：资金账户与信用卡 / 花呗分开统计，净资产 = 资产 − 负债，含额度与可用额度。
- **预算**：总预算与分类预算，超支会标红；按剩余天数算每天还能花多少。
- **定期账单**：房租、会员、还款等固定支出的登记与下次到期日推算，可暂停，不计入支出的还款类单独区分。
- **分类管理**：增删改、图标与颜色、每月预算、是否显示在首页。
- **导出**：CSV 表格、账单文本、完整备份（JSON），可选时间范围与是否带备注。
- **设置**：每日提醒与提醒时间、超预算提醒、默认账户与分类、每月起始日、清空数据。
- **应用内更新**：启动时静默检查 GitHub Release，有新版本可直接下载并调起系统安装器。

## 界面

12 屏界面，App 里按设计稿 1:1 还原。下表是每屏对应的代码文件：

| 屏 | 文件 | 说明 |
| --- | --- | --- |
| 首页 | `lib/pages/home_page.dart` | 本月概览 + 今日流水 |
| 明细 | `lib/pages/records_page.dart` | 按月流水，按天分组 |
| 统计 | `lib/pages/stats_page.dart` | 周 / 月 / 年 |
| 我的 | `lib/pages/me_page.dart` | 资产、预算、账单、分类入口 |
| 记一笔 | `lib/pages/add_page.dart` | 数字键盘录入 |
| 流水详情 | `lib/pages/detail_page.dart` | 查看 / 编辑 / 删除 |
| 账户 | `lib/pages/accounts_page.dart` | 资金账户与信用账户 |
| 预算 | `lib/pages/budget_page.dart` | 总预算与分类预算 |
| 定期账单 | `lib/pages/recurring_page.dart` | 自动记账的固定支出 |
| 分类管理 | `lib/pages/categories_page.dart` | 分类与预算配置 |
| 导出 | `lib/pages/export_page.dart` | CSV / 账单文本 / 备份 |
| 设置 | `lib/pages/settings_page.dart` | 提醒与偏好 |

设计变量（颜色、字号、圆角、间距）集中在 `lib/theme/tokens.dart`，通用组件在 `lib/ui/`。

## 技术栈

- Flutter 3.50.1 / Dart 3.14，`material_ui` 1.12（Material 3），界面组件全部自绘
- 状态管理：`ChangeNotifier` + `InheritedNotifier`（`lib/data/store.dart` 的 `Store.i`），无第三方状态库
- 持久化：`shared_preferences` 存两份 JSON —— `pennywise.data.v1`（分类、账户、流水、账单、预算）与 `pennywise.prefs.v1`（提醒与偏好）
- 图表：`CustomPainter` 手绘环形图与柱状图，无图表库
- 字体：标题用 `ZCOOLXiaoWei`（站酷小薇），正文用系统字体
- 更新：`dart:io HttpClient` 调 GitHub API，`MethodChannel` 调原生安装器

运行时依赖只有 `material_ui`、`shared_preferences`、`path_provider`、`package_info_plus`。

## 目录结构

```
lib/
  main.dart              入口，启动后静默检查更新
  data/
    models.dart          Category / Account / Txn / Recurring
    store.dart           全部业务逻辑与持久化（单例 Store.i）
    seed.dart            首次启动的默认分类、账户、预算
  pages/                 12 个页面
  ui/                    通用组件（卡片、进度条、标签栏、弹层…）
  theme/tokens.dart      颜色、字号、间距、圆角
  util/fmt.dart          金额、日期格式化
  models/                GitHub Release 与下载线路模型
  services/              更新检查、APK 多源下载、安装、存储
  state/                 更新状态机
  utils/                 semver 比较、纯 Dart sha256
test/
  widget_test.dart       业务逻辑测试
  shots_test.dart        11 屏 golden 截图比对
  goldens/               截图基准
android/                 原生壳、签名配置、FileProvider、安装器
.github/workflows/       CI：分析 → 测试 → 打包 → 发版
```

## 开发

```bash
flutter pub get
flutter run                  # 连真机或模拟器
flutter test                 # 业务测试 + golden 截图
flutter analyze
flutter build apk --release  # 产物在 build/app/outputs/flutter-apk/
```

`test/shots_test.dart` 用 Windows 微软雅黑渲染截图基准，在 Linux CI 上会自动跳过（字体不同必然像素不一致）。

## 签名

签名文件不进仓库。本地构建正式包需要 `android/key.properties`：

```properties
storePassword=...
keyPassword=...
keyAlias=pennywise
storeFile=release-key.jks
```

没有这个文件时，`build.gradle.kts` 会回退到 debug 签名，方便直接跑起来。

## 发版

推 tag 即发版，CI 会自动跑测试、用 Secrets 里的 keystore 签名、校验 APK 不是 debug 签名，然后创建 GitHub Release：

```bash
# 1. 改 pubspec.yaml 的 version 与 CHANGELOG.md
# 2. 提交并推送
git tag v1.0.1 && git push origin v1.0.1
```

CI 需要四个 Secrets：`ANDROID_KEYSTORE_BASE64`、`ANDROID_KEYSTORE_PASSWORD`、`ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD`。

## 应用内更新

设置页「检查更新」会拉取本仓库的最新 Release，与当前版本做 semver 比较；有新版本时弹层显示更新说明，点击后：

1. 并行探测 5 条下载线路（GitHub 直连 + 4 个加速镜像），按实测速度排序；
2. 断点续传下载 APK，速度低于 64 KB/s 持续 5 秒自动换线；
3. 校验文件大小与 `sha256` digest，再检查包名、签名、versionCode；
4. 通过 FileProvider 调起系统安装器（首次需授予「安装未知应用」权限）。

启动时也会静默检查一次（30 分钟内不重复请求）。

## 隐私

所有数据存在本机 `shared_preferences`，没有账号、没有后端、没有埋点。唯一的网络请求是查询 GitHub Release 信息与下载更新包。

## 许可

未声明许可证，保留所有权利。
