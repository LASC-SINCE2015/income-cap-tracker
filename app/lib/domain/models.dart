/// アプリが扱うデータ。端末の中だけに保存し、サーバーには送らない。
library;

/// 月の収入が確定しているか、見込みか。
enum RecordStatus {
  /// 給与明細で確定した額。
  confirmed,

  /// シフト予定などから見込んだ額。
  estimated,
}

/// 本人の区分。上限額の候補を出すときの目安に使う。
enum MemberCategory {
  highSchool('高校生'),
  university('大学生など（19〜22歳）'),
  other('その他');

  const MemberCategory(this.label);
  final String label;

  static MemberCategory parse(String? value) => MemberCategory.values
      .firstWhere((c) => c.name == value, orElse: () => MemberCategory.university);
}

/// ひと月分の収入。
class MonthRecord {
  const MonthRecord({
    required this.amount,
    this.transport = 0,
    this.status = RecordStatus.estimated,
    this.memo = '',
  });

  /// 額面（課税支給額）。円。
  final int amount;

  /// 交通費。円。目標上限額の累計に含めるかは設定で決まり、参考ラインの累計には含めない（0005）。
  final int transport;

  final RecordStatus status;
  final String memo;

  bool get isConfirmed => status == RecordStatus.confirmed;

  Map<String, Object> toJson() => {
        'amount': amount,
        'transport': transport,
        'status': status.name,
        'memo': memo,
      };

  factory MonthRecord.fromJson(Map<String, dynamic> json) => MonthRecord(
        amount: _toInt(json['amount']),
        transport: _toInt(json['transport']),
        status: json['status'] == RecordStatus.confirmed.name
            ? RecordStatus.confirmed
            : RecordStatus.estimated,
        memo: (json['memo'] as String?) ?? '',
      );
}

/// 本人の設定。
class Profile {
  const Profile({
    required this.name,
    required this.category,
    required this.targetLimit,
    this.subLimit = 0,
    this.recipient = '',
    this.targetIncludesTransport = true,
  });

  /// 表示名（共有する文面にも入る）。
  final String name;
  final MemberCategory category;

  /// 絶対に超えたくない目標上限額（メイン）。円。
  final int targetLimit;

  /// 参考ライン（サブ）。0 なら使わない。円。
  final int subLimit;

  /// 共有するときの宛名（例: お父さん）。空なら宛名を付けない。
  final String recipient;

  /// 目標上限額の累計に交通費を含めるか。
  /// 社会保険（健康保険）の扶養の判定は交通費を含むので、初期値は含める。
  /// 参考ライン（税金）の累計には、交通費を含めない。
  final bool targetIncludesTransport;

  Profile copyWith({
    String? name,
    MemberCategory? category,
    int? targetLimit,
    int? subLimit,
    String? recipient,
    bool? targetIncludesTransport,
  }) =>
      Profile(
        name: name ?? this.name,
        category: category ?? this.category,
        targetLimit: targetLimit ?? this.targetLimit,
        subLimit: subLimit ?? this.subLimit,
        recipient: recipient ?? this.recipient,
        targetIncludesTransport:
            targetIncludesTransport ?? this.targetIncludesTransport,
      );

  Map<String, Object> toJson() => {
        'name': name,
        'category': category.name,
        'targetLimit': targetLimit,
        'subLimit': subLimit,
        'recipient': recipient,
        'targetIncludesTransport': targetIncludesTransport,
      };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        name: (json['name'] as String?) ?? '',
        category: MemberCategory.parse(json['category'] as String?),
        targetLimit: _toInt(json['targetLimit']),
        subLimit: _toInt(json['subLimit']),
        recipient: (json['recipient'] as String?) ?? '',
        targetIncludesTransport:
            (json['targetIncludesTransport'] as bool?) ?? true,
      );
}

/// 保存するデータ全体。
class AppData {
  const AppData({required this.profile, this.records = const {}});

  final Profile profile;

  /// キーは "YYYY-MM"。
  final Map<String, MonthRecord> records;

  static String keyOf(int year, int month) =>
      '$year-${month.toString().padLeft(2, '0')}';

  MonthRecord? recordOf(int year, int month) => records[keyOf(year, month)];

  AppData copyWith({Profile? profile, Map<String, MonthRecord>? records}) =>
      AppData(profile: profile ?? this.profile, records: records ?? this.records);

  /// 月の記録を入れ替える。record が null ならその月を消す。
  AppData withRecord(int year, int month, MonthRecord? record) {
    final next = Map<String, MonthRecord>.of(records);
    final key = keyOf(year, month);
    if (record == null) {
      next.remove(key);
    } else {
      next[key] = record;
    }
    return copyWith(records: next);
  }

  Map<String, Object> toJson() => {
        'version': 1,
        'profile': profile.toJson(),
        'records': records.map((k, v) => MapEntry(k, v.toJson())),
      };

  factory AppData.fromJson(Map<String, dynamic> json) {
    final raw = (json['records'] as Map<String, dynamic>?) ?? const {};
    return AppData(
      profile: Profile.fromJson(
          (json['profile'] as Map<String, dynamic>?) ?? const {}),
      records: raw.map((k, v) =>
          MapEntry(k, MonthRecord.fromJson(v as Map<String, dynamic>))),
    );
  }
}

int _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
