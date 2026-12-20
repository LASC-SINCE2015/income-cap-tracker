/// 上限額の候補（年収の壁）と、区分ごとの初期値。
///
/// 金額と根拠は design/decisions/0005_default_limits.md。制度は変わるので、
/// 変えるときは公式資料で確かめ、0005 とこのファイルをそろえる。
library;

import 'models.dart';

class LimitPreset {
  const LimitPreset(this.amount, this.group, this.note);

  /// 円。
  final int amount;

  /// 何の壁か。
  final String group;

  /// 補足（根拠）。
  final String note;
}

/// 収入が給与だけのときの金額。2026・2027 年（令和 8・9 年）分。
const limitPresets = <LimitPreset>[
  LimitPreset(1500000, '社会保険（19〜22歳）',
      '健康保険の扶養は年収150万円未満（2025年10月から。日本年金機構）'),
  LimitPreset(1300000, '社会保険', '健康保険の扶養は年収130万円未満（19〜22歳以外）'),
  LimitPreset(1360000, '親の扶養控除',
      '親が扶養控除・特定扶養控除を受けられる上限（令和8・9年分。国税庁）'),
  LimitPreset(1590000, '親の特定親族特別控除',
      '19〜22歳で、親が満額（63万円）を受けられる上限（令和8・9年分。国税庁）'),
  LimitPreset(1780000, '本人の所得税', '本人に所得税がかからない上限（令和8・9年分。国税庁）'),
  LimitPreset(1190000, '本人の住民税', '本人に住民税がかからない目安（自治体で差がある）'),
];

/// 区分ごとの初期値（目標上限額, 参考ライン）。
(int, int) defaultLimitsFor(MemberCategory c) => switch (c) {
      MemberCategory.university => (1500000, 1360000),
      _ => (1300000, 1190000),
    };

const presetCaution =
    '制度は変わることがあります。国税庁や自治体、加入している健康保険の案内で確認してください。';

const socialInsuranceCaution =
    '社会保険の扶養は「今後1年の見込み」で判定されます。年間の合計が上限内でも、'
    '月の収入が目安（150万円なら月12.5万円）を超える月が続くと外れることがあります。';
