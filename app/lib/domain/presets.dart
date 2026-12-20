/// 上限額の候補（年収の壁の例）。
///
/// 金額は仕様書に挙げた例と、公的機関の案内に基づく。制度は変わることがあるので、
/// アプリの画面でも「確認してください」と添える。
library;

class LimitPreset {
  const LimitPreset(this.amount, this.group, this.note);

  /// 円。
  final int amount;

  /// 何の壁か（税金・特定扶養・社会保険）。
  final String group;

  /// 補足。
  final String note;
}

const limitPresets = <LimitPreset>[
  LimitPreset(1000000, '税金の壁', '本人の住民税がかかり始める目安の例'),
  LimitPreset(1030000, '税金の壁', '以前の所得税のラインの例'),
  LimitPreset(1230000, '税金・特定扶養の壁', '本人の所得税・親の扶養控除のラインの例'),
  LimitPreset(1060000, '社会保険の壁', '勤め先で社会保険に入る条件の例'),
  LimitPreset(1300000, '社会保険の壁', '健康保険の扶養のラインの例'),
  LimitPreset(1500000, '社会保険の壁',
      '19〜22歳の健康保険の扶養のライン（2025年10月から。日本年金機構の案内）'),
  LimitPreset(1500000, '特定扶養の壁', '親の特定親族特別控除のラインの例'),
];

const presetCaution =
    '制度は変わることがあります。国税庁や、加入している健康保険の案内で確認してください。';
