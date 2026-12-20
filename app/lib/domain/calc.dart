/// 年間の集計と、注意の段階を計算する。
library;

import 'models.dart';

/// 注意の段階。目標上限額に対する割合で決まる。
enum AlertLevel {
  /// 〜79%
  safe('安全圏です'),

  /// 80〜94%
  caution('ペースに注意しましょう'),

  /// 95〜99%
  danger('上限間近です！シフトを調整してください'),

  /// 100%〜
  over('上限を超えています。シフトの見直しが必要です');

  const AlertLevel(this.message);
  final String message;

  static AlertLevel of(double ratio) {
    if (ratio >= 1.0) return AlertLevel.over;
    if (ratio >= 0.95) return AlertLevel.danger;
    if (ratio >= 0.80) return AlertLevel.caution;
    return AlertLevel.safe;
  }
}

/// ある年の集計。
class YearSummary {
  const YearSummary({
    required this.year,
    required this.confirmed,
    required this.estimated,
    required this.transport,
    required this.targetLimit,
    required this.subLimit,
    required this.openMonths,
    required this.settled,
  });

  final int year;

  /// 確定分の合計。円。
  final int confirmed;

  /// 見込み分の合計。円。
  final int estimated;

  /// 交通費の合計（別枠）。円。
  final int transport;

  final int targetLimit;
  final int subLimit;

  /// 今月以降で、まだ確定していない月の数。
  final int openMonths;

  /// 確定した月と、過ぎた月（見込みのまま）の合計。円。
  final int settled;

  /// 年間累計（確定＋見込み）。
  int get total => confirmed + estimated;

  /// あといくら稼げるか（目標上限額 − 年間累計）。マイナスなら超過。
  int get remaining => targetLimit - total;

  /// 参考ラインまでの残り。参考ラインを使わないときは null。
  int? get subRemaining => subLimit > 0 ? subLimit - total : null;

  /// 目標上限額に対する割合。
  double get ratio => targetLimit > 0 ? total / targetLimit : 0;

  AlertLevel get level => AlertLevel.of(ratio);

  /// まだ確定していない今後の月を、平均いくら以内に抑えればよいか。
  ///
  /// （目標上限額 − 確定した月と過ぎた月の合計）÷ 今月以降の未確定の月数。
  /// 今後の月に入れた見込みは、この目安の中で調整するものとして数えない。
  /// 未確定の月がなければ null。
  int? get monthlyPace =>
      openMonths > 0 ? ((targetLimit - settled) / openMonths).floor() : null;
}

/// [data] の [year] 年分を、[today] を基準に集計する。
YearSummary summarize(AppData data, int year, DateTime today) {
  var confirmed = 0, estimated = 0, transport = 0, open = 0, settled = 0;
  for (var m = 1; m <= 12; m++) {
    final r = data.recordOf(year, m);
    final amount = r?.amount ?? 0;
    transport += r?.transport ?? 0;
    if (r != null && r.isConfirmed) {
      confirmed += amount;
    } else {
      estimated += amount;
    }
    final isFuture =
        year > today.year || (year == today.year && m >= today.month);
    final isOpen = isFuture && !(r?.isConfirmed ?? false);
    if (isOpen) {
      open++;
    } else {
      settled += amount;
    }
  }
  return YearSummary(
    year: year,
    confirmed: confirmed,
    estimated: estimated,
    transport: transport,
    targetLimit: data.profile.targetLimit,
    subLimit: data.profile.subLimit,
    openMonths: open,
    settled: settled,
  );
}
