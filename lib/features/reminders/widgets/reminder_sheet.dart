import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/text_scale.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reminder.dart';
import 'reminder_label.dart';

enum _Unit {
  minutes(step: 5, usual: 30),
  hours(step: 1, usual: 1),
  days(step: 1, usual: 1);

  const _Unit({required this.step, required this.usual});

  final int step;
  final int usual;
}

const _max = 999;

/// A reminder of the user's own, starting from [initial]. Returns null when
/// dismissed, and a record without a reminder when [initial] is to be removed.
/// An all-day event has no moment to count minutes from, so it gets days only.
Future<(Reminder?,)?> openReminderSheet(
  BuildContext context, {
  required bool allDay,
  Reminder? initial,
}) {
  return showModalBottomSheet<(Reminder?,)>(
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
          null => _unit.usual,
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

  int? get _count => int.tryParse(_amount.text);

  Reminder? get _reminder {
    final n = _count;
    if (n == null) return null;
    return switch (_unit) {
      _Unit.minutes => Reminder.before(n),
      _Unit.hours => Reminder.before(n * 60),
      _Unit.days => Reminder.onDay(n, _time.hour * 60 + _time.minute),
    };
  }

  /// To the next multiple of the unit's step, so 1 goes to 5 and not to 6.
  void _step(int direction) {
    final n = _count ?? 0;
    final step = _unit.step;
    final next = direction > 0
        ? (n ~/ step + 1) * step
        : ((n + step - 1) ~/ step - 1) * step;
    _amount.text = '${next.clamp(0, _max)}';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final reminder = _reminder;
    final count = _count;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        KoloSpace.md,
        0,
        KoloSpace.md,
        KoloSpace.md +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.editReminder, style: text.titleLarge),
            const SizedBox(height: KoloSpace.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RoundStep(
                  icon: Icons.remove_rounded,
                  tooltip: l.less,
                  onPressed: (count ?? 0) > 0 ? () => _step(-1) : null,
                ),
                const SizedBox(width: KoloSpace.md),
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: scaled(context, 128)),
                    child: Semantics(
                      label: l.reminderAmount,
                      child: TextField(
                        controller: _amount,
                        onTap: () => _amount.selection = TextSelection(
                          baseOffset: 0,
                          extentOffset: _amount.text.length,
                        ),
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: koloTabularFigures,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: KoloSpace.md),
                _RoundStep(
                  icon: Icons.add_rounded,
                  tooltip: l.more,
                  onPressed: (count ?? 0) < _max ? () => _step(1) : null,
                ),
              ],
            ),
            if (widget.allDay)
              // No unit buttons here to say what the number counts.
              Text(
                l.unitDays,
                textAlign: TextAlign.center,
                style: text.labelLarge?.copyWith(color: muted),
              )
            else ...[
              const SizedBox(height: KoloSpace.md),
              SegmentedButton<_Unit>(
                showSelectedIcon: false,
                segments: [
                  for (final (unit, label) in [
                    (_Unit.minutes, l.unitMinutes),
                    (_Unit.hours, l.unitHours),
                    (_Unit.days, l.unitDays),
                  ])
                    ButtonSegment(value: unit, label: Text(label)),
                ],
                selected: {_unit},
                onSelectionChanged: (s) => setState(() {
                  _unit = s.first;
                  _amount.text = '${_unit.usual}';
                }),
              ),
            ],
            if (_unit == _Unit.days) ...[
              const SizedBox(height: KoloSpace.sm),
              Center(
                child: ActionChip(
                  avatar: const Icon(Icons.schedule_rounded),
                  label: Text(
                    timeLabel(context, _time),
                    style: const TextStyle(fontFeatures: koloTabularFigures),
                  ),
                  onPressed: _pickTime,
                ),
              ),
            ],
            const SizedBox(height: KoloSpace.md),
            // What the controls add up to.
            Text(
              reminder == null ? '' : reminderLabel(context, reminder),
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: KoloSpace.lg),
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                widget.initial == null
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: l.removeReminder,
                        icon: const Icon(Icons.delete_rounded),
                        onPressed: () => Navigator.pop(context, (null,)),
                      ),
                OverflowBar(
                  spacing: KoloSpace.sm,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(KoloLocalizations.of(context).cancel),
                    ),
                    FilledButton(
                      onPressed: reminder == null
                          ? null
                          : () => Navigator.pop(context, (reminder,)),
                      child: Text(l.done),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundStep extends StatelessWidget {
  const _RoundStep({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: tooltip,
    onPressed: onPressed,
    iconSize: 28,
    constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
    icon: Icon(icon),
  );
}
