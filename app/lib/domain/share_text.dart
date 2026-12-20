/// 扶養してくれている人に送る文面を作る。
library;

import 'calc.dart';
import 'format.dart';
import 'models.dart';

String buildShareText(AppData data, int year, DateTime today) {
  final p = data.profile;
  final s = summarize(data, year, today);
  final withTransport = s.includesTransport && s.transport > 0;
  final b = StringBuffer();
  if (p.recipient.isNotEmpty) b.writeln('${p.recipient}へ');
  final who = p.name.isEmpty ? '' : '（${p.name}）';
  b.writeln('【扶養チェック】$year年のバイト収入$who');
  b.writeln('年間累計${withTransport ? '（交通費込み）' : ''}: ${yen(s.total)}'
      '（確定 ${yen(s.confirmed)} / 見込み ${yen(s.estimated)}）');
  if (s.remaining >= 0) {
    b.writeln('目標上限 ${man(p.targetLimit)} まで: あと ${yen(s.remaining)}'
        '（${(s.ratio * 100).floor()}%・${s.level.message}）');
  } else {
    b.writeln('目標上限 ${man(p.targetLimit)} を ${yen(-s.remaining)} 超過'
        '（${(s.ratio * 100).floor()}%）');
  }
  final sub = s.subRemaining;
  if (sub != null) {
    final note = withTransport ? '（交通費を除く）' : '';
    b.writeln(sub >= 0
        ? '参考ライン ${man(p.subLimit)} まで$note: あと ${yen(sub)}'
        : '参考ライン ${man(p.subLimit)} を$note ${yen(-sub)} 超過');
  }
  final pace = s.monthlyPace;
  if (pace != null) {
    b.writeln(pace >= 0
        ? '今後${s.openMonths}ヶ月の目安: 平均 ${yen(pace)} 以内'
        : '今後の月: これ以上は上限を超えます');
  }
  if (year == today.year) {
    b.writeln('直近12か月の合計: ${yen(s.last12Months)}');
  }
  b.writeln();
  for (var m = 1; m <= 12; m++) {
    final r = data.recordOf(year, m);
    if (r == null) continue;
    final st = r.isConfirmed ? '確定' : '見込み';
    final tr = r.transport > 0 ? '・交通費 ${yen(r.transport)}' : '';
    final memo = r.memo.isEmpty ? '' : ' ${r.memo}';
    b.writeln('$m月 ${yen(r.amount)}（$st$tr）$memo');
  }
  return b.toString().trimRight();
}
