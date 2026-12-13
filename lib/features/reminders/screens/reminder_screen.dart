import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reminder.dart';
import '../widgets/reminder_label.dart';

enum _Unit {
  minutes(usual: 30),
  hours(usual: 1),
  days(usual: 1);

  const _Unit({required this.usual});

  final int usual;
}

/// A reminder of the user's own, starting from [initial]. Returns null when
/// left, and a record without a reminder when [initial] is to be removed.
/// An all-day event has no moment to count minutes from, so it gets days only.
Future<(Reminder?,)?> openReminderScreen(
  BuildContext context, {
  required bool allDay,
  Reminder? initial,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<(Reminder?,)>(
      builder: (_) => _ReminderScreen(allDay: allDay, initial: initial),
    ),
  );
}

class _ReminderScreen extends StatefulWidget {
  const _ReminderScreen({required this.allDay, required this.initial});

  final bool allDay;
  final Reminder? initial;

  @override
  State<_ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<_ReminderScreen> {
  late var _unit = switch (widget.initial) {
    _ when widget.allDay => _Unit.days,
    null => _Unit.minutes,
    Reminder(atMinute: != null) => _Unit.days,
    Reminder(:final minutes) when minutes > 0 && minutes % 60 == 0 =>
      _Unit.hours,
    _ => _Unit.minutes,
  };
  final _amount = TextEditingController();
  late var _time = switch (widget.initial?.atMinute) {
    final int m => TimeOfDay(hour: m ~/ 60, minute: m % 60),
    null => const TimeOfDay(hour: 9, minute: 0),
  };

  @override
  void initState() {
    super.initState();
    _setAmount(switch (widget.initial) {
      null => _unit.usual,
      Reminder(atMinute: != null, :final days) => days,
      Reminder(:final minutes) =>
        _unit == _Unit.hours ? minutes ~/ 60 : minutes,
    });
    _amount.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// Leaves the number selected, so that typing replaces it.
  void _setAmount(int n) => _amount.value = TextEditingValue(
    text: '$n',
    selection: TextSelection(baseOffset: 0, extentOffset: '$n'.length),
  );

  Reminder? get _reminder {
    final n = int.tryParse(_amount.text);
    if (n == null) return null;
    return switch (_unit) {
      _Unit.minutes => Reminder.before(n),
      _Unit.hours => Reminder.before(n * 60),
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

    return Scaffold(
      appBar: KoloAppBar(
        title: l.editReminder,
        actions: [
          if (widget.initial != null)
            IconButton(
              tooltip: l.removeReminder,
              icon: const Icon(Icons.delete_rounded),
              onPressed: () => Navigator.pop(context, (null,)),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
          vertical: KoloSpace.sm,
        ),
        children: [
          TextField(
            controller: _amount,
            autofocus: widget.initial == null,
            onTap: () => _amount.selection = TextSelection(
              baseOffset: 0,
              extentOffset: _amount.text.length,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontFeatures: koloTabularFigures),
            decoration: InputDecoration(
              labelText: widget.allDay ? l.unitDays : l.reminderAmount,
              // What the number, the unit and the time add up to.
              helperText: reminder == null
                  ? ' '
                  : reminderLabel(context, reminder),
              helperMaxLines: 2,
            ),
          ),
          const SizedBox(height: KoloSpace.md),
          if (!widget.allDay || _unit == _Unit.days)
            KoloSection(
              children: [
                if (!widget.allDay)
                  Padding(
                    padding: const EdgeInsets.all(KoloSpace.md),
                    child: Wrap(
                      spacing: KoloSpace.sm,
                      runSpacing: KoloSpace.sm,
                      children: [
                        for (final (unit, label) in [
                          (_Unit.minutes, l.unitMinutes),
                          (_Unit.hours, l.unitHours),
                          (_Unit.days, l.unitDays),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: _unit == unit,
                            onSelected: (_) => setState(() {
                              _unit = unit;
                              _setAmount(unit.usual);
                            }),
                          ),
                      ],
                    ),
                  ),
                if (_unit == _Unit.days)
                  ListTile(
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text(
                      timeLabel(context, _time),
                      style: const TextStyle(fontFeatures: koloTabularFigures),
                    ),
                    onTap: _pickTime,
                  ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: KoloBottomAction(
        label: l.done,
        onPressed: reminder == null
            ? null
            : () => Navigator.pop(context, (reminder,)),
      ),
    );
  }
}
