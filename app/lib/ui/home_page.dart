import 'package:flutter/material.dart';

import '../data/store.dart';
import '../domain/calc.dart';
import '../domain/format.dart';
import '../domain/models.dart';
import '../domain/presets.dart';
import '../domain/share_text.dart';
import '../domain/sharer.dart';
import 'month_sheet.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, required this.sharer, required this.clock});

  final DataStore store;
  final Sharer sharer;
  final DateTime Function() clock;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  AppData? _data;
  late int _year = widget.clock().year;

  @override
  void initState() {
    super.initState();
    widget.store.load().then((d) {
      if (mounted) setState(() => _data = d);
    });
  }

  Future<void> _update(AppData next) async {
    setState(() => _data = next);
    await widget.store.save(next);
  }

  Future<void> _editMonth(int month) async {
    final data = _data!;
    final today = widget.clock();
    final isPast = _year < today.year || (_year == today.year && month < today.month);
    final result = await showModalBottomSheet<MonthSheetResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => MonthSheet(
        year: _year,
        month: month,
        initial: data.recordOf(_year, month),
        defaultStatus: isPast ? RecordStatus.confirmed : RecordStatus.estimated,
      ),
    );
    if (result == null) return;
    await _update(data.withRecord(_year, month, result.record));
  }

  Future<void> _openSettings() async {
    final next = await Navigator.of(context).push<Profile>(MaterialPageRoute(
      builder: (_) => SettingsPage(initial: _data!.profile),
    ));
    if (next != null) await _update(_data!.copyWith(profile: next));
  }

  Future<void> _share() async {
    final text = buildShareText(_data!, _year, widget.clock());
    await widget.sharer.share(text, subject: '扶養チェック $_year年');
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(
        title: const Text('扶養チェック'),
        actions: [
          IconButton(
            tooltip: '設定',
            icon: const Icon(Icons.settings_outlined),
            onPressed: data == null ? null : _openSettings,
          ),
        ],
      ),
      floatingActionButton: data == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _share,
              icon: const Icon(Icons.send),
              label: const Text('集計を送る'),
            ),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : _body(context, data),
    );
  }

  Widget _body(BuildContext context, AppData data) {
    final today = widget.clock();
    final s = summarize(data, _year, today);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: '前の年',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _year--),
            ),
            Text('$_year年', style: Theme.of(context).textTheme.titleMedium),
            IconButton(
              tooltip: '次の年',
              icon: const Icon(Icons.chevron_right),
              onPressed: () => setState(() => _year++),
            ),
          ],
        ),
        _SummaryCard(summary: s),
        const SizedBox(height: 12),
        _PaceCard(summary: s, today: today),
        const SizedBox(height: 12),
        Text('月ごとの収入', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        for (var m = 1; m <= 12; m++)
          _MonthTile(
            month: m,
            record: data.recordOf(_year, m),
            isCurrent: _year == today.year && m == today.month,
            onTap: () => _editMonth(m),
          ),
        const SizedBox(height: 12),
        Text(
          '金額は額面（課税支給額）で、交通費は別に入れます。'
          '入力はこのスマホの中だけに保存されます。$presetCaution',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

Color _levelColor(AlertLevel level) => switch (level) {
      AlertLevel.safe => const Color(0xFF1F9D55),
      AlertLevel.caution => const Color(0xFFD69E00),
      AlertLevel.danger => const Color(0xFFE02E3D),
      AlertLevel.over => const Color(0xFFB0102A),
    };

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});
  final YearSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final theme = Theme.of(context);
    final color = _levelColor(s.level);
    final over = s.remaining < 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(over
                ? '目標上限 ${yen(s.targetLimit)} を'
                : '目標上限 ${yen(s.targetLimit)} まで、あと'),
            Text(
              over ? '${digits(-s.remaining)}円 超過' : '${digits(s.remaining)}円',
              key: const Key('remaining'),
              style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${s.level.message}（${(s.ratio * 100).floor()}%）',
                key: const Key('level'),
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            _ProgressBar(summary: s, color: color),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              children: [
                Text('確定 ${yen(s.confirmed)}'),
                Text('見込み ${yen(s.estimated)}'),
              ],
            ),
            if (s.transport > 0)
              Text(s.includesTransport
                  ? '交通費 ${yen(s.transport)} を含みます'
                  : '交通費 ${yen(s.transport)} は含みません',
                  style: theme.textTheme.bodySmall),
            if (s.subRemaining != null) ...[
              const SizedBox(height: 8),
              Text(s.subRemaining! >= 0
                  ? '参考ライン ${yen(s.subLimit)} まで、あと ${yen(s.subRemaining!)}'
                  : '参考ライン ${yen(s.subLimit)} を ${yen(-s.subRemaining!)} 超過'),
              if (s.includesTransport && s.transport > 0)
                Text('参考ラインは交通費を除いて比べます', style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// 確定分（濃い色）と見込み分（薄い色）を並べた棒。目標と参考ラインに印を付ける。
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.summary, required this.color});
  final YearSummary summary;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final scale = [s.targetLimit, s.total, 1].reduce((a, b) => a > b ? a : b).toDouble();
    double f(int v) => (v / scale).clamp(0.0, 1.0);
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    final marks = <(int, String)>[
      (s.targetLimit, '目標'),
      if (s.subLimit > 0) (s.subLimit, '参考'),
    ];
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      return SizedBox(
        height: 40,
        child: Stack(
          children: [
            Positioned(
              left: 0, right: 0, top: 16, height: 18,
              child: DecoratedBox(
                decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(6)),
              ),
            ),
            Positioned(
              left: 0, top: 16, height: 18, width: w * f(s.confirmed),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
              ),
            ),
            Positioned(
              left: w * f(s.confirmed), top: 16, height: 18,
              width: w * (f(s.total) - f(s.confirmed)),
              child: ColoredBox(color: color.withValues(alpha: 0.35)),
            ),
            for (final (v, label) in marks) ...[
              Positioned(
                left: (w * f(v) - 1).clamp(0.0, w - 2), top: 12, width: 2, height: 26,
                child: const ColoredBox(color: Color(0xFFFF5C8A)),
              ),
              Positioned(
                left: (w * f(v) - 14).clamp(0.0, w - 28), top: 0,
                child: Text(label, style: const TextStyle(fontSize: 11)),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _PaceCard extends StatelessWidget {
  const _PaceCard({required this.summary, required this.today});
  final YearSummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final theme = Theme.of(context);
    final pace = s.monthlyPace;
    final Widget child;
    if (s.year < today.year) {
      child = Text('${s.year}年は終わった年です。合計は ${yen(s.total)} でした。');
    } else if (pace == null) {
      child = const Text('この年はすべての月が確定しています。');
    } else if (pace < 0) {
      child = const Text('確定分などで、もう目標上限を超えています。これ以上は稼げません。');
    } else {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('まだ確定していない今後 ${s.openMonths}ヶ月は、平均'),
          Text('${yen(pace)} 以内',
              key: const Key('pace'),
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const Text('に抑えれば、目標上限に収まります。'),
        ],
      );
    }
    final showLast12 = s.year == today.year;
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              child,
              if (showLast12) ...[
                const Divider(height: 24),
                Text('直近12か月の合計 ${yen(s.last12Months)}'),
                Text(socialInsuranceCaution, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({
    required this.month,
    required this.record,
    required this.isCurrent,
    required this.onTap,
  });

  final int month;
  final MonthRecord? record;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final theme = Theme.of(context);
    final status = r == null ? '未入力' : (r.isConfirmed ? '確定' : '見込み');
    final sub = [
      status,
      if (r != null && r.memo.isNotEmpty) r.memo,
      if (r != null && r.transport > 0) '交通費 ${yen(r.transport)}',
    ].join('・');
    return ListTile(
      key: Key('month-$month'),
      selected: isCurrent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: SizedBox(
        width: 40,
        child: Text('$month月', style: theme.textTheme.titleMedium),
      ),
      title: Text(r == null ? '—' : yen(r.amount),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontStyle: r != null && !r.isConfirmed ? FontStyle.italic : null,
          )),
      subtitle: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.edit_outlined),
      onTap: onTap,
    );
  }
}
