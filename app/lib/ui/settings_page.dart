import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/format.dart';
import '../domain/models.dart';
import '../domain/presets.dart';

/// 本人の設定。保存すると、新しい設定を返して閉じる。
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.initial});
  final Profile initial;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final _name = TextEditingController(text: widget.initial.name);
  late final _target = TextEditingController(text: widget.initial.targetLimit.toString());
  late final _sub = TextEditingController(
      text: widget.initial.subLimit > 0 ? widget.initial.subLimit.toString() : '');
  late final _recipient = TextEditingController(text: widget.initial.recipient);
  late MemberCategory _category = widget.initial.category;
  late bool _includeTransport = widget.initial.targetIncludesTransport;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _target, _sub, _recipient]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPreset(TextEditingController target) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final p in limitPresets)
            ListTile(
              title: Text('${man(p.amount)}　${p.group}'),
              subtitle: Text(p.note),
              onTap: () => Navigator.of(context).pop(p.amount),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Text(presetCaution),
          ),
        ],
      ),
    );
    if (picked != null) setState(() => target.text = picked.toString());
  }

  void _save() {
    final target = int.tryParse(_target.text.trim()) ?? 0;
    if (target <= 0) {
      setState(() => _error = '目標上限額を入れてください');
      return;
    }
    Navigator.of(context).pop(widget.initial.copyWith(
      name: _name.text.trim(),
      category: _category,
      targetLimit: target,
      subLimit: int.tryParse(_sub.text.trim()) ?? 0,
      recipient: _recipient.text.trim(),
      targetIncludesTransport: _includeTransport,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
        actions: [TextButton(onPressed: _save, child: const Text('保存'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: '表示名（送る文面に入ります）',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<MemberCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: '区分', border: OutlineInputBorder()),
            items: [
              for (final c in MemberCategory.values)
                DropdownMenuItem(value: c, child: Text(c.label)),
            ],
            onChanged: (c) => setState(() => _category = c ?? _category),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() {
                final (t, s) = defaultLimitsFor(_category);
                _target.text = t.toString();
                _sub.text = s.toString();
              }),
              child: const Text('上限額を区分の初期値にする'),
            ),
          ),
          const SizedBox(height: 8),
          _LimitField(
            controller: _target,
            label: '目標上限額（絶対に超えたくない額）',
            error: _error,
            formatters: digitsOnly,
            onPick: () => _pickPreset(_target),
          ),
          const SizedBox(height: 16),
          _LimitField(
            controller: _sub,
            label: '参考ライン（空なら使わない）',
            formatters: digitsOnly,
            onPick: () => _pickPreset(_sub),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('目標上限額は交通費を含めて比べる'),
            subtitle: const Text('健康保険の扶養は交通費を含めて判定されます。参考ラインは交通費を除いて比べます。'),
            value: _includeTransport,
            onChanged: (v) => setState(() => _includeTransport = v),
          ),
          Text(presetCaution, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          TextField(
            controller: _recipient,
            decoration: const InputDecoration(
              labelText: '送る相手の呼び方（例：お父さん。空でもよい）',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitField extends StatelessWidget {
  const _LimitField({
    required this.controller,
    required this.label,
    required this.formatters,
    required this.onPick,
    this.error,
  });

  final TextEditingController controller;
  final String label;
  final List<TextInputFormatter> formatters;
  final VoidCallback onPick;
  final String? error;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: formatters,
              decoration: InputDecoration(
                labelText: label,
                suffixText: '円',
                errorText: error,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: OutlinedButton(onPressed: onPick, child: const Text('候補')),
          ),
        ],
      );
}
