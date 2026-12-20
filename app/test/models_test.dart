import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:income_cap_tracker/domain/format.dart';
import 'package:income_cap_tracker/domain/models.dart';
import 'package:income_cap_tracker/domain/presets.dart';

void main() {
  test('保存して読み戻すと同じ内容になる', () {
    const data = AppData(
      profile: Profile(
        name: 'わたし',
        category: MemberCategory.highSchool,
        targetLimit: 1030000,
        subLimit: 0,
        recipient: 'お母さん',
      ),
      records: {
        '2026-04': MonthRecord(
            amount: 61000, transport: 3200, status: RecordStatus.confirmed, memo: '春休み'),
      },
    );
    final back = AppData.fromJson(
        jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>);
    expect(back.profile.name, 'わたし');
    expect(back.profile.category, MemberCategory.highSchool);
    expect(back.profile.targetLimit, 1030000);
    expect(back.profile.recipient, 'お母さん');
    final r = back.recordOf(2026, 4)!;
    expect(r.amount, 61000);
    expect(r.transport, 3200);
    expect(r.isConfirmed, isTrue);
    expect(r.memo, '春休み');
  });

  test('withRecord で月を入れ替え、null で消す', () {
    const base = AppData(
        profile: Profile(name: '', category: MemberCategory.other, targetLimit: 1));
    final a = base.withRecord(2026, 1, const MonthRecord(amount: 10));
    expect(a.recordOf(2026, 1)!.amount, 10);
    expect(base.recordOf(2026, 1), isNull);
    expect(a.withRecord(2026, 1, null).recordOf(2026, 1), isNull);
  });

  test('古いデータは交通費を目標に含める設定として読む', () {
    final p = Profile.fromJson({'name': 'a', 'targetLimit': 1});
    expect(p.targetIncludesTransport, isTrue);
  });

  test('区分ごとの初期値', () {
    expect(defaultLimitsFor(MemberCategory.university), (1500000, 1360000));
    expect(defaultLimitsFor(MemberCategory.highSchool), (1300000, 1190000));
  });

  test('知らない区分は大学生などとして読む', () {
    expect(MemberCategory.parse('unknown'), MemberCategory.university);
  });

  test('金額の表示', () {
    expect(yen(1234567), '1,234,567円');
    expect(yen(0), '0円');
    expect(digits(-1000), '-1,000');
    expect(man(1300000), '130万円');
    expect(man(1235000), '123.5万円');
  });
}
