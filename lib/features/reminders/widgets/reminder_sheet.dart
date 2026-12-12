import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reminder.dart';
import 'reminder_label.dart';

enum _Unit { minutes, hours, days }

/// A reminder of the user's own, starting from [initial]. An all-day event has
/// no moment to count minutes from, so it is offered days only.
Future<Reminder?> openReminderSheet(
  BuildContext context, {
  required bool allDay,
  Reminder? initial,
}) {
  return showModalBottomSheet<Reminder>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReminderSheet(allDay: allDay, initial: initial),
  );
}

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet({required this.allDay, required this.initial});

  final bool allDay;
  final Reminder? initial;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  late var _unit = switch (widget.initial) {
    _ when widget.allDay => _Unit.days,
    null => _Unit.minutes,
    Reminder(atMinute: != null) => _Unit.days,
    Reminder(:final minutes) when minutes > 0 && minutes % 60 == 0 =>
      _Unit.hours,
    _ => _Unit.minutes,
  };
  late final _amount = TextEditingController(
    text:
        '${switch (widget.initial) {
          null => widget.allDay ? 1 : 30,
          Reminder(atMinute: != null, :final days) => days,
          Reminder(:final minutes) => _unit == _Unit.hours ? minutes ~/ 60 : minutes,
        }}',
  );
  late var _time = switch (widget.initial?.atMinute) {
    final int m => TimeOfDay(hour: m ~/ 60, minute: m % 60),
    null => const TimeOfDay(hour: 9, minute: 0),
  };

  @override
  void initState() {
    super.initState();
    _amount.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Reminder? get _reminder {
    final n = int.tryParse(_amount.text);
    if (n == null) return null;
    return switch (_unit) {
      _Unit.minutes => Reminder.before(n),
      _Unit.hours => Reminder.before(n * 60),
      // The day itself would put the time after a timed event has begun.
      _Unit.days when n == 0 && !widget.allDay => null,
      _Unit.days => Reminder.onDay(n, _time.hour * 60 + _time.minute),
    };
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reminder = _reminder;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        KoloSpace.md,
        0,
        KoloSpace.md,
        KoloSpace.md +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The sentence the fields add up to.
          Text(
            reminder == null
                ? l.editReminder
                : reminderLabel(context, reminder),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: KoloSpace.sm),
          Row(
            children: [
              SizedBox(
                width: 96,
                child: TextField(
                  controller: _amount,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  decoration: InputDecoration(labelText: l.reminderAmount),
                ),
              ),
              const SizedBox(width: KoloSpace.md),
              Expanded(
                child: Wrap(
                  spacing: KoloSpace.sm,
                  children: [
                    for (final (unit, label) in [
                      if (!widget.allDay) ...[
                        (_Unit.minutes, l.unitMinutes),
                        (_Unit.hours, l.unitHours),
                      ],
                      (_Unit.days, l.unitDays),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _unit == unit,
                        onSelected: (_) => setState(() => _unit = unit),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_unit == _Unit.days) ...[
            const SizedBox(height: KoloSpace.sm),
            ActionChip(
              avatar: const Icon(Icons.schedule_rounded),
              label: Text(
                timeLabel(context, _time),
                style: const TextStyle(fontFeatures: koloTabularFigures),
              ),
              onPressed: _pickTime,
            ),
          ],
          const SizedBox(height: KoloSpace.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(KoloLocalizations.of(context).cancel),
              ),
              const SizedBox(width: KoloSpace.sm),
              FilledButton(
                onPressed: reminder == null
                    ? null
                    : () => Navigator.pop(context, reminder),
                child: Text(l.done),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
