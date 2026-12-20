import 'package:flutter_test/flutter_test.dart';
import 'package:income_cap_tracker/domain/models.dart';
import 'package:income_cap_tracker/domain/share_text.dart';

void main() {
  test('宛名・累計・残り・目安・月ごとの額が入る', () {
    final data = const AppData(
      profile: Profile(
        name: '長女',
        category: MemberCategory.university,
        targetLimit: 1300000,
        subLimit: 1230000,
        recipient: 'お父さん',
      ),
    )
        .withRecord(2026, 1,
            const MonthRecord(amount: 100000, status: RecordStatus.confirmed, memo: '冬休み'))
        .withRecord(2026, 12, const MonthRecord(amount: 80000, transport: 2000));
    final text = buildShareText(data, 2026, DateTime(2026, 12, 20));
    expect(text, startsWith('お父さんへ\n【扶養チェック】2026年のバイト収入（長女）'));
    expect(text, contains('年間累計（交通費込み）: 182,000円（確定 100,000円 / 見込み 82,000円）'));
    expect(text, contains('目標上限 130万円 まで: あと 1,118,000円（14%・安全圏です）'));
    expect(text, contains('参考ライン 123万円 まで（交通費を除く）: あと 1,050,000円'));
    expect(text, contains('今後1ヶ月の目安: 平均 1,200,000円 以内'));
    expect(text, contains('1月 100,000円（確定） 冬休み'));
    expect(text, contains('12月 80,000円（見込み・交通費 2,000円）'));
    expect(text, contains('直近12か月の合計: 182,000円'));
  });

  test('宛名がなければ付けず、超過を伝える', () {
    final data = const AppData(
      profile: Profile(name: '', category: MemberCategory.other, targetLimit: 1000000),
    ).withRecord(2026, 5, const MonthRecord(amount: 1100000, status: RecordStatus.confirmed));
    final text = buildShareText(data, 2026, DateTime(2026, 6, 1));
    expect(text, startsWith('【扶養チェック】2026年のバイト収入\n'));
    expect(text, contains('目標上限 100万円 を 100,000円 超過（110%）'));
    expect(text, contains('今後の月: これ以上は上限を超えます'));
  });
}
