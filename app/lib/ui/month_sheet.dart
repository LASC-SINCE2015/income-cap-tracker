import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/format.dart';
import '../domain/models.dart';

/// 月の入力の結果。record が null なら、その月を消す。
class MonthSheetResult {
  const MonthSheetResult(this.record);
  final MonthRecord? record;
}

class MonthSheet extends StatefulWidget {
  const MonthSheet({
    super.key,
    required this.year,
    required this.month,
    required this.initial,
    required this.defaultStatus,
  });

  final int year;
  final int month;
  final MonthRecord? initial;
  final RecordStatus defaultStatus;

  @override
  State<MonthSheet> createState() => _MonthSheetState();
}

class _MonthSheetState extends State<MonthSheet> {
  late RecordStatus _status = widget.initial?.status ?? widget.defaultStatus;
  late final _amount = TextEditingController(
      text: widget.initial == null ? '' : widget.initial!.amount.toString());
  late final _transport = TextEditingController(
      text: (widget.initial?.transport ?? 0) > 0 ? widget.initial!.transport.toString() : '');
  late final _memo = TextEditingController(text: widget.initial?.memo ?? '');
  final _wage = TextEditingController();
  final _hours = TextEditingController();
  String _calcNote = '時給 × 予定時間で、見込み額を計算できます';

  @override
  void dispose() {
    for (final c in [_amount, _transport, _memo, _wage, _hours]) {
      c.dispose();
    }
    super.dispose();
  }

  void _calc() {
    final wage = int.tryParse(_wage.text) ?? 0;
    final hours = double.tryParse(_hours.text) ?? 0;
    setState(() {
      if (wage > 0 && hours > 0) {
        final v = (wage * hours).round();
        _amount.text = v.toString();
        _calcNote = '${digits(wage)}円 × $hours時間 = ${yen(v)} を入れました';
      } else {
        _calcNote = '時給と時間を入れてください';
      }
    });
  }

  void _save() {
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null && _memo.text.trim().isEmpty) {
      Navigator.of(context).pop(const MonthSheetResult(null));
      return;
    }
    Navigator.of(context).pop(MonthSheetResult(MonthRecord(
      amount: amount ?? 0,
      transport: int.tryParse(_transport.text.trim()) ?? 0,
      status: _status,
      memo: _memo.text.trim(),
    )));
  }

  @override
  Widget build(BuildContext context) {
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${widget.year}年${widget.month}月',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SegmentedButton<RecordStatus>(
              segments: const [
                ButtonSegment(value: RecordStatus.confirmed, label: Text('確定（給与明細）')),
                ButtonSegment(value: RecordStatus.estimated, label: Text('見込み（シフト）')),
              ],
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('amount'),
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              decoration: const InputDecoration(
                labelText: '額面（課税支給額）',
                suffixText: '円',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _wage,
                            keyboardType: TextInputType.number,
                            inputFormatters: digitsOnly,
                            decoration: const InputDecoration(labelText: '時給', suffixText: '円'),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('×'),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _hours,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: '時間', suffixText: '時間'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(onPressed: _calc, child: const Text('反映')),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(_calcNote, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _transport,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              decoration: const InputDecoration(
                labelText: '交通費（別枠・合計に含めない）',
                suffixText: '円',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _memo,
              decoration: const InputDecoration(
                labelText: 'メモ',
                hintText: '例：春休みでシフト多め',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (widget.initial != null)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(const MonthSheetResult(null)),
                    child: const Text('この月を消す'),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('やめる'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('save-month'),
                  onPressed: _save,
                  child: const Text('保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
