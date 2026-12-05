import 'dart:math' as math;

/// 金额格式化：¥1,624.00 / 1,624 / +1,200.00
class Fmt {
  Fmt._();

  /// 千分位 + 固定两位小数
  static String money(double v, {bool sign = false, bool symbol = true}) {
    final neg = v < 0;
    final a = v.abs();
    final s = a.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = _group(parts[0]);
    final body = '$intPart.${parts[1]}';
    final pre = symbol ? '¥' : '';
    if (neg) return '-$pre$body';
    if (sign && v > 0) return '$pre+$body';
    return '$pre$body';
  }

  /// 不带小数（用于排行/概览）
  static String moneyShort(double v, {bool symbol = true}) {
    final neg = v < 0;
    final a = v.abs();
    final rounded = a.roundToDouble();
    final body = _group(rounded.toStringAsFixed(0));
    final pre = symbol ? '¥' : '';
    return neg ? '-$pre$body' : '$pre$body';
  }

  /// 拆分整数 / 小数（首页大数字用）
  static (String, String) split(double v) {
    final s = v.abs().toStringAsFixed(2).split('.');
    return (_group(s[0]), s[1]);
  }

  /// 整数千分位（1,842）
  static String thousands(int v) => _group(v.toString());

  static String _group(String s) {
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  static const weekdays = ['一', '二', '三', '四', '五', '六', '日'];

  static String monthLabel(DateTime d) => '${d.year} 年 ${d.month} 月';

  static String monthShort(DateTime d) => '${d.month} 月';

  /// 日期分组主标签：今天 / 昨天 / 12 月 3 日
  static String dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final t = DateTime(d.year, d.month, d.day);
    final diff = today.difference(t).inDays;
    if (diff == 0) return '今天';
    if (diff == 1) return '昨天';
    return dayShort(d);
  }

  /// 日期分组副标签：今天/昨天 → 12 月 5 日；更早 → 周三
  static String daySub(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final t = DateTime(d.year, d.month, d.day);
    final diff = today.difference(t).inDays;
    if (diff <= 1) return dayShort(d);
    return '周${weekdays[(d.weekday - 1) % 7]}';
  }

  static String dayShort(DateTime d) => '${d.month} 月 ${d.day} 日';

  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String full(DateTime d) =>
      '${d.year} 年 ${d.month} 月 ${d.day} 日 ${time(d)}';

  static String iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 百分比（四舍五入到整数）
  static String pct(double v) => '${(v * 100).round()}%';

  static double daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day.toDouble();

  static int daysLeft(DateTime d) {
    final last = DateTime(d.year, d.month + 1, 0).day;
    return math.max(0, last - d.day);
  }
}
