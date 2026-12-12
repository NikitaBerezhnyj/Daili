import 'package:flutter/material.dart';

import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';

Future<void> openTaskSheet(BuildContext context, {required DateTime day}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _TaskSheet(day: day),
  );
}

class _TaskSheet extends StatefulWidget {
  const _TaskSheet({required this.day});

  final DateTime day;

  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  final _title = TextEditingController();
  late DateTime _day = widget.day;
  TimeOfDay? _time;
  var _remind = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(context: context, initialDate: _day, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0));
    if (picked != null) setState(() => _time = picked);
  }

  void _add() {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(l.demoNotSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final time = _time;

    return Padding(
      padding: EdgeInsets.fromLTRB(KoloSpace.md, 0, KoloSpace.md, KoloSpace.md + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.newTask, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: KoloSpace.sm),
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _title.text.trim().isEmpty ? null : _add(),
            decoration: InputDecoration(hintText: l.taskHint),
          ),
          const SizedBox(height: KoloSpace.sm),
          Wrap(
            spacing: KoloSpace.sm,
            runSpacing: KoloSpace.sm,
            children: [
              ActionChip(
                avatar: const Icon(Icons.calendar_today_rounded),
                label: Text(dayLabel(context, _day)),
                onPressed: _pickDay,
              ),
              if (time == null)
                ActionChip(avatar: const Icon(Icons.schedule_rounded), label: Text(l.addTime), onPressed: _pickTime)
              else ...[
                InputChip(
                  avatar: const Icon(Icons.schedule_rounded),
                  label: Text(timeLabel(context, time), style: const TextStyle(fontFeatures: koloTabularFigures)),
                  onPressed: _pickTime,
                  deleteButtonTooltipMessage: l.removeTime,
                  onDeleted: () => setState(() {
                    _time = null;
                    _remind = false;
                  }),
                ),
                FilterChip(
                  avatar: _remind ? null : const Icon(Icons.notifications_none_rounded),
                  label: Text(l.remind),
                  selected: _remind,
                  onSelected: (v) => setState(() => _remind = v),
                ),
              ],
            ],
          ),
          const SizedBox(height: KoloSpace.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
              const SizedBox(width: KoloSpace.sm),
              FilledButton(onPressed: _title.text.trim().isEmpty ? null : _add, child: Text(l.add)),
            ],
          ),
        ],
      ),
    );
  }
}
