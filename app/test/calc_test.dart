import 'package:flutter_test/flutter_test.dart';
import 'package:income_cap_tracker/domain/calc.dart';
import 'package:income_cap_tracker/domain/models.dart';

const profile = Profile(
  name: 'テスト',
  category: MemberCategory.university,
  targetLimit: 1300000,
  subLimit: 1230000,
);

AppData withMonths(Map<int, MonthRecord> months, {int year = 2026}) => AppData(
      profile: profile,
      records: months.map((m, r) => MapEntry(AppData.keyOf(year, m), r)),
    );

void main() {
  group('AlertLevel.of', () {
    test('境目で段階が変わる', () {
      expect(AlertLevel.of(0.79), AlertLevel.safe);
      expect(AlertLevel.of(0.80), AlertLevel.caution);
      expect(AlertLevel.of(0.9499), AlertLevel.caution);
      expect(AlertLevel.of(0.95), AlertLevel.danger);
      expect(AlertLevel.of(0.999), AlertLevel.danger);
      expect(AlertLevel.of(1.0), AlertLevel.over);
    });
  });

  group('summarize', () {
    test('入力がなければ全額が残り、今月以降の月数で割る', () {
      final s = summarize(withMonths({}), 2026, DateTime(2026, 10, 5));
      expect(s.total, 0);
      expect(s.remaining, 1300000);
      expect(s.openMonths, 3); // 10, 11, 12月
      expect(s.monthlyPace, 433333);
      expect(s.level, AlertLevel.safe);
    });

    test('確定と見込みを分けて数え、残額は両方を引く', () {
      final d = withMonths({
        1: const MonthRecord(amount: 100000, status: RecordStatus.confirmed),
        2: const MonthRecord(amount: 50000, status: RecordStatus.estimated),
        11: const MonthRecord(amount: 80000, status: RecordStatus.estimated),
      });
      final s = summarize(d, 2026, DateTime(2026, 10, 1));
      expect(s.confirmed, 100000);
      expect(s.estimated, 130000);
      expect(s.remaining, 1300000 - 230000);
      expect(s.subRemaining, 1230000 - 230000);
      // 月あたりの目安は、確定分と過ぎた月の見込みを引き、今後の未確定の月で割る
      // (1,300,000 - 100,000 - 50,000) / 3
      expect(s.monthlyPace, 383333);
    });

    test('今月が確定していれば、未確定の月から外す', () {
      final d = withMonths({
        10: const MonthRecord(amount: 90000, status: RecordStatus.confirmed),
      });
      final s = summarize(d, 2026, DateTime(2026, 10, 20));
      expect(s.openMonths, 2);
      expect(s.monthlyPace, (1300000 - 90000) ~/ 2);
    });

    test('交通費は目標の累計に含め、参考ラインの累計からは除く', () {
      final d = withMonths({
        3: const MonthRecord(amount: 70000, transport: 5000, status: RecordStatus.confirmed),
      });
      final s = summarize(d, 2026, DateTime(2026, 12, 1));
      expect(s.total, 75000);
      expect(s.taxTotal, 70000);
      expect(s.transport, 5000);
      expect(s.remaining, 1300000 - 75000);
      expect(s.subRemaining, 1230000 - 70000);
    });

    test('交通費を含めない設定なら、目標の累計からも除く', () {
      final d = AppData(
        profile: profile.copyWith(targetIncludesTransport: false),
      ).withRecord(2026, 3,
          const MonthRecord(amount: 70000, transport: 5000, status: RecordStatus.confirmed));
      final s = summarize(d, 2026, DateTime(2026, 12, 1));
      expect(s.total, 70000);
      expect(s.taxTotal, 70000);
    });

    test('直近12か月は年をまたいで数える', () {
      final d = AppData(profile: profile)
          .withRecord(2025, 2, const MonthRecord(amount: 10000)) // 13か月前なので数えない
          .withRecord(2025, 3, const MonthRecord(amount: 20000))
          .withRecord(2026, 2, const MonthRecord(amount: 30000, transport: 1000));
      final s = summarize(d, 2026, DateTime(2026, 2, 15));
      expect(s.last12Months, 51000);
    });

    test('上限を超えると超過になり、目安はマイナスになる', () {
      final d = withMonths({
        1: const MonthRecord(amount: 1400000, status: RecordStatus.confirmed),
      });
      final s = summarize(d, 2026, DateTime(2026, 6, 1));
      expect(s.level, AlertLevel.over);
      expect(s.remaining, -100000);
      expect(s.monthlyPace! < 0, isTrue);
    });

    test('過ぎた年は未確定の月がない', () {
      final s = summarize(withMonths({}, year: 2025), 2025, DateTime(2026, 1, 1));
      expect(s.openMonths, 0);
      expect(s.monthlyPace, isNull);
    });

    test('先の年は12ヶ月すべてが未確定', () {
      final s = summarize(withMonths({}, year: 2027), 2027, DateTime(2026, 12, 1));
      expect(s.openMonths, 12);
    });

    test('参考ラインが0なら使わない', () {
      final d = AppData(profile: profile.copyWith(subLimit: 0));
      expect(summarize(d, 2026, DateTime(2026, 1, 1)).subRemaining, isNull);
    });
  });
}
