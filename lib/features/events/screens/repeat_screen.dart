import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/event.dart';
import '../widgets/rule_label.dart';

enum _End { never, date, count }

/// Returns the rule made for a series starting on [start].
class RepeatScreen extends StatefulWidget {
  const RepeatScreen({
    super.key,
    required this.rule,
    required this.start,
    this.firstDay,
  });

  final RecurrenceRule? rule;
  final DateTime start;

  /// 0 for Sunday; null follows the language.
  final int? firstDay;

  @override
  State<RepeatScreen> createState() => _RepeatScreenState();
}

class _RepeatScreenState extends State<RepeatScreen> {
  late var _frequency = widget.rule?.frequency ?? Frequency.weekly;
  late var _interval = widget.rule?.interval ?? 1;
  late final _weekdays = {
    ...?widget.rule?.weekdays,
    if (widget.rule?.weekdays.isEmpty ?? true) widget.start.weekday,
  };
  late var _position = widget.rule?.position;
  late var _end = widget.rule?.until != null
      ? _End.date
      : widget.rule?.count != null
      ? _End.count
      : _End.never;
  late var _until = widget.rule?.until ?? addDays(widget.start, 90);
  late var _count = widget.rule?.count ?? 10;

  /// The ways to name the start day inside its month.
  List<MonthPosition> get _positions {
    final start = widget.start;
    final counted = monthPosition(start);
    final inLastWeek = addDays(start, 7).month != start.month;
    return [
      counted,
      if (inLastWeek && counted.week != -1) (week: -1, weekday: start.weekday),
    ];
  }

  RecurrenceRule get _rule => RecurrenceRule(
    _frequency,
    interval: _interval,
    // The weekday of the start alone needs no list.
    weekdays:
        _frequency != Frequency.weekly ||
            (_weekdays.length == 1 && _weekdays.first == widget.start.weekday)
        ? const {}
        : {..._weekdays},
    position: _frequency == Frequency.monthly ? _position : null,
    count: _end == _End.count ? _count : null,
    until: _end == _End.date ? _until : null,
  );

  Future<void> _pickUntil() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _until.isBefore(widget.start) ? widget.start : _until,
      firstDate: widget.start,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _until = picked;
        _end = _End.date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final firstDay =
        widget.firstDay ??
        MaterialLocalizations.of(context).firstDayOfWeekIndex;
    const gap = SizedBox(height: KoloSpace.md);

    return Scaffold(
      appBar: KoloAppBar(title: l.repeatTitle),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
          vertical: KoloSpace.sm,
        ),
        children: [
          KoloSection(
            children: [
              _Stepper(
                label: intervalLabel(context, _frequency, _interval),
                value: _interval,
                onChanged: (v) => setState(() => _interval = v),
              ),
              Padding(
                padding: const EdgeInsets.all(KoloSpace.md),
                child: Wrap(
                  spacing: KoloSpace.sm,
                  runSpacing: KoloSpace.sm,
                  children: [
                    for (final (f, label) in [
                      (Frequency.daily, l.unitDays),
                      (Frequency.weekly, l.unitWeeks),
                      (Frequency.monthly, l.unitMonths),
                      (Frequency.yearly, l.unitYears),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _frequency == f,
                        onSelected: (_) => setState(() => _frequency = f),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_frequency == Frequency.weekly) ...[
            gap,
            KoloSection(
              children: [
                Padding(
                  padding: const EdgeInsets.all(KoloSpace.md),
                  child: Wrap(
                    spacing: KoloSpace.sm,
                    runSpacing: KoloSpace.sm,
                    children: [
                      for (var i = 0; i < 7; i++)
                        _weekdayChip(context, (firstDay + i + 6) % 7 + 1),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (_frequency == Frequency.monthly) ...[
            gap,
            RadioGroup<MonthPosition?>(
              groupValue: _position,
              onChanged: (v) => setState(() => _position = v),
              child: KoloSection(
                children: [
                  RadioListTile<MonthPosition?>(
                    value: null,
                    title: Text(l.repeatMonthly(widget.start.day)),
                  ),
                  for (final p in _positions)
                    RadioListTile<MonthPosition?>(
                      value: p,
                      title: Text(positionLabel(context, p)),
                    ),
                ],
              ),
            ),
          ],
          gap,
          RadioGroup<_End>(
            groupValue: _end,
            onChanged: (v) => setState(() => _end = v!),
            child: KoloSection(
              title: l.ends,
              children: [
                RadioListTile(value: _End.never, title: Text(l.endsNever)),
                RadioListTile(
                  value: _End.date,
                  title: Text(l.endsOn),
                  subtitle: Text(
                    DateFormat.yMMMMd(localeTag(context)).format(_until),
                  ),
                  secondary: IconButton(
                    tooltip: l.pickDate,
                    onPressed: _pickUntil,
                    icon: const Icon(Icons.edit_calendar_rounded),
                  ),
                ),
                RadioListTile(
                  value: _End.count,
                  title: Text(l.endsAfter(_count)),
                ),
                if (_end == _End.count)
                  _Stepper(
                    label: l.timesCount(_count),
                    value: _count,
                    onChanged: (v) => setState(() => _count = v),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: KoloBottomAction(
        label: l.done,
        onPressed: () => Navigator.pop(context, _rule),
      ),
    );
  }

  Widget _weekdayChip(BuildContext context, int day) => FilterChip(
    label: Text(weekdayName(context, day, pattern: 'E')),
    tooltip: weekdayName(context, day),
    selected: _weekdays.contains(day),
    onSelected: (on) => setState(() {
      if (on) {
        _weekdays.add(day);
      } else if (_weekdays.length > 1) {
        _weekdays.remove(day);
      }
    }),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      title: Text(
        label,
        style: const TextStyle(fontFeatures: koloTabularFigures),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            tooltip: l.less,
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          const SizedBox(width: KoloSpace.sm),
          IconButton.filledTonal(
            tooltip: l.more,
            onPressed: value < 999 ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
