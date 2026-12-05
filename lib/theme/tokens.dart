import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// Pennywise 设计变量 —— 与 design-app/assets/tokens.css 一一对应。
/// 颜色由 oklch 精确转换为 sRGB，勿随意改动。
class C {
  C._();

  // 颜色
  static const bg = Color(0xFFF7EFE0); // 米黄纸底
  static const paper = Color(0xFFFEF9EF); // 纸张卡片
  static const surface = Color(0xFFFFFCF6);
  static const surface2 = Color(0xFFF1E7D6); // 分组底
  static const text = Color(0xFF302318); // 墨色
  static const muted = Color(0xFF6E6054);
  static const faint = Color(0xFF948A7F);
  static const line = Color(0xFFDAD0BE);
  static const lineStrong = Color(0xFFBCAF9C);

  static const primary = Color(0xFFAF5A1A); // 赭石橙
  static const primaryDeep = Color(0xFF863E07);
  static const primaryInk = Color(0xFFFFFBF4);
  static const primarySoft = Color(0xFFFBDFC7);

  static const accent = Color(0xFF396955); // 墨绿
  static const accentSoft = Color(0xFFD1E8DD);
  static const danger = Color(0xFFB9473D);
  static const dangerSoft = Color(0xFFFFDFD8);
  static const success = Color(0xFF307A4F);

  // 派生色（设计稿里的 oklch 直转）
  static const inkSoft = Color(0xFF615246); // tabbar 未选中
  static const icoBg = Color(0xFFEFE3CF); // 图标底
  static const icoInk = Color(0xFF785D46); // 图标色
  static const dash = Color(0xFFE2D6C2); // 虚线分隔
  static const cardBorder = Color(0xFFE5D9C5);
  static const barTrack = Color(0xFFE2D6C2);
  static const tipInk = Color(0xFF2D493D);
  static const tipBg = Color(0x12396955);
  static const tipBorder = Color(0x29396955);
  static const over = Color(0xFFA8372A); // 超支
  static const overBar = Color(0xFFB2392B);
  static const cat2 = Color(0xFFA0814C);
  static const cat3 = Color(0xFFC49A83);
  static const cat4 = Color(0xFFD9CCB8);
  static const shadowInk = Color(0xFF4A3625);
  static const warn = Color(0xFFBD7221); // 标记圆点
  static const dangerDeep = Color(0xFFB2392B);

  // 字号阶梯
  static const tXs = 12.0;
  static const tSm = 13.0;
  static const tMd = 15.0;
  static const tBase = 16.0;
  static const tLg = 20.0;
  static const tXl = 24.0;
  static const t2xl = 30.0;
  static const t3xl = 38.0;
  static const t4xl = 46.0;

  // 间距
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 24.0;
  static const s6 = 32.0;
  static const s7 = 48.0;
  static const s8 = 64.0;

  // 圆角
  static const rSm = 8.0;
  static const rMd = 12.0;
  static const rLg = 16.0;
  static const rXl = 22.0;
  static const rFull = 999.0;

  // 布局
  static const tabbarH = 62.0;
  static const pageX = 20.0;

  // 阴影
  static const shadowSm = [
    BoxShadow(color: Color(0x124A3625), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0D4A3625), blurRadius: 6, offset: Offset(0, 2)),
  ];
  static const shadowMd = [
    BoxShadow(color: Color(0x124A3625), blurRadius: 12, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x1A4A3625), blurRadius: 30, offset: Offset(0, 14), spreadRadius: -8),
  ];
}

/// 字体族
class F {
  F._();
  static const sans = 'Inter';
  static const display = 'ZCOOLXiaoWei';
  static const num = 'Inter';
}

/// 全局主题
ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.primary,
      brightness: Brightness.light,
      surface: C.bg,
      primary: C.primary,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: C.text,
      displayColor: C.text,
      fontFamily: F.sans,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

/// 常用文字样式
class T {
  T._();

  static const num = TextStyle(
    fontFamily: F.num,
    fontFamilyFallback: ['PingFang SC', 'Microsoft YaHei', 'Noto Sans CJK SC', 'sans-serif'],
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static TextStyle numS(double size, {FontWeight w = FontWeight.w600, Color c = C.text}) =>
      TextStyle(
        fontFamily: F.num,
        fontFamilyFallback: const ['PingFang SC', 'Microsoft YaHei', 'Noto Sans CJK SC', 'sans-serif'],
        fontSize: size,
        fontWeight: w,
        color: c,
        fontFeatures: const [FontFeature.tabularFigures()],
        letterSpacing: -0.01 * size / 15,
      );

  static TextStyle display(double size, {Color c = C.text, FontWeight w = FontWeight.w400}) =>
      TextStyle(
        fontFamily: F.display,
        fontFamilyFallback: const ['PingFang SC', 'Microsoft YaHei', 'Noto Sans CJK SC', 'sans-serif'],
        fontSize: size,
        fontWeight: w,
        color: c,
        letterSpacing: 0.02 * size / 15,
      );

  static TextStyle sans(double size, {Color c = C.text, FontWeight w = FontWeight.w400, double? h}) => TextStyle(
        fontFamily: F.sans,
        fontFamilyFallback: const ['PingFang SC', 'Microsoft YaHei', 'Noto Sans CJK SC', 'sans-serif'],
        fontSize: size,
        fontWeight: w,
        color: c,
        height: h,
      );
}
