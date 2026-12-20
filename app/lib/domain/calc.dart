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
///
/// 目標上限額と比べる額（目標の基準）は、設定に応じて交通費を含む。
/// 参考ラインと比べる額（税金の基準）は、交通費を含まない。
class YearSummary {
  const YearSummary({
    required this.year,
    required this.confirmed,
    required this.estimated,
    required this.transport,
    required this.includesTransport,
    required this.targetLimit,
    required this.subLimit,
    required this.openMonths,
    required this.settled,
    required this.last12Months,
  });

  final int year;

  /// 確定分の合計（目標の基準）。円。
  final int confirmed;

  /// 見込み分の合計（目標の基準）。円。
  final int estimated;

  /// 交通費の合計。円。
  final int transport;

  /// 目標の基準に交通費を含んでいるか。
  final bool includesTransport;

  final int targetLimit;
  final int subLimit;

  /// 今月以降で、まだ確定していない月の数。
  final int openMonths;

  /// 確定した月と、過ぎた月（見込みのまま）の合計（目標の基準）。円。
  final int settled;

  /// 今月までの直近 12 か月の合計（目標の基準）。社会保険は今後 1 年の見込みで
  /// 判定されるので、年をまたいだ目安として出す。円。
  final int last12Months;

  /// 年間累計（目標の基準。確定＋見込み）。
  int get total => confirmed + estimated;

  /// 年間累計（税金の基準。交通費を含まない）。
  int get taxTotal => includesTransport ? total - transport : total;

  /// あといくら稼げるか（目標上限額 − 年間累計）。マイナスなら超過。
  int get remaining => targetLimit - total;

  /// 参考ラインまでの残り（税金の基準）。参考ラインを使わないときは null。
  int? get subRemaining => subLimit > 0 ? subLimit - taxTotal : null;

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

/// 目標の基準での、ひと月の額。
int targetAmountOf(MonthRecord r, Profile p) =>
    r.amount + (p.targetIncludesTransport ? r.transport : 0);

/// [data] の [year] 年分を、[today] を基準に集計する。
YearSummary summarize(AppData data, int year, DateTime today) {
  final p = data.profile;
  var confirmed = 0, estimated = 0, transport = 0, open = 0, settled = 0;
  for (var m = 1; m <= 12; m++) {
    final r = data.recordOf(year, m);
    final amount = r == null ? 0 : targetAmountOf(r, p);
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
  var last12 = 0;
  for (var back = 0; back < 12; back++) {
    final d = DateTime(today.year, today.month - back, 1);
    final r = data.recordOf(d.year, d.month);
    if (r != null) last12 += targetAmountOf(r, p);
  }
  return YearSummary(
    year: year,
    confirmed: confirmed,
    estimated: estimated,
    transport: transport,
    includesTransport: p.targetIncludesTransport,
    targetLimit: p.targetLimit,
    subLimit: p.subLimit,
    openMonths: open,
    settled: settled,
    last12Months: last12,
  );
}
