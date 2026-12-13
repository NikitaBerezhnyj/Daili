import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/providers/categories_provider.dart';
import '../../reminders/domain/reminder.dart';
import '../../reminders/widgets/reminder_label.dart';
import '../../reminders/widgets/reminder_sheet.dart';
import '../domain/event.dart';
import '../domain/occurrences.dart';
import '../domain/series_change.dart';
import '../providers/events_provider.dart';
import '../widgets/rule_label.dart';
import '../widgets/scope_dialog.dart';
import 'repeat_screen.dart';

enum EventKind { event, anniversary }

/// Stands for the year of an anniversary that has none. A leap year, so
/// 29 February fits.
const _unknownYear = 1904;

const _allDayReminders = [
  Reminder.onDay(0, 9 * 60),
  Reminder.onDay(1, 9 * 60),
  Reminder.onDay(3, 9 * 60),
  Reminder.onDay(7, 9 * 60),
];
const _timedReminders = [
  Reminder.before(0),
  Reminder.before(15),
  Reminder.before(60),
  Reminder.onDay(1, 9 * 60),
];

Future<void> openEventForm(
  BuildContext context, {
  EventKind kind = EventKind.event,
  Occurrence? occurrence,
  DateTime? day,
  TimeOfDay? time,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => EventFormScreen(
        kind: kind,
        occurrence: occurrence,
        day: day,
        time: time,
      ),
    ),
  );
}

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({
    super.key,
    required this.kind,
    this.occurrence,
    this.day,
    this.time,
  });

  final EventKind kind;

  /// The occurrence being edited, null for a new event.
  final Occurrence? occurrence;
  final DateTime? day;
  final TimeOfDay? time;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  late final Event? _series = widget.occurrence?.series;
  // An anniversary is edited as a whole, anything else as the opened date.
  late final Event? _shown = _series?.isAnniversary == true
      ? _series
      : widget.occurrence?.event;

  late EventKind _kind = _series?.isAnniversary == true
      ? EventKind.anniversary
      : widget.kind;
  late final _title = TextEditingController(text: _shown?.title);
  late final _place = TextEditingController(text: _shown?.place);
  late final _notes = TextEditingController(text: _shown?.notes);

  late bool _allDay = _shown?.allDay ?? false;
  late final DateTime _initialStart = _openedStart ?? _newStart();
  late final DateTime _initialEnd =
      _openedEnd ?? _initialStart.add(const Duration(hours: 1));
  late DateTime _startDate = _dateOf(_initialStart);
  late DateTime _endDate = _dateOf(_initialEnd);
  late TimeOfDay _startTime = TimeOfDay.fromDateTime(_initialStart);
  late TimeOfDay _endTime = TimeOfDay.fromDateTime(_initialEnd);
  late RecurrenceRule? _rule = _series?.rule;
  late int? _categoryId = _shown?.categoryId;
  late bool _tracked = _series?.isTracked ?? _isAnniversary;
  late bool _yearKnown = _series?.countsYears ?? false;
  late int _firstYear = _yearKnown ? _startDate.year : DateTime.now().year - 30;
  late List<Reminder> _reminders = _series?.reminders ?? [_defaultReminder];
  late final _initial = _fields;

  DateTime _newStart() {
    final time = widget.time;
    return time == null ? _nextHourOn(widget.day) : _at(widget.day!, time);
  }

  DateTime? get _openedStart => _series?.isAnniversary == true
      ? _series!.start
      : widget.occurrence?.start;

  DateTime? get _openedEnd {
    final occurrence = widget.occurrence;
    if (occurrence == null || _series?.isAnniversary == true) {
      return _series?.end;
    }
    return occurrence.event.allDay ? occurrence.lastDay : occurrence.end;
  }

  bool get _isAnniversary => _kind == EventKind.anniversary;
  bool get _effectiveAllDay => _isAnniversary || _allDay;
  Reminder get _defaultReminder =>
      _effectiveAllDay ? _allDayReminders[1] : _timedReminders[1];

  Object get _fields => (
    _kind,
    _title.text,
    _place.text,
    _notes.text,
    (_allDay, _startDate, _endDate, _startTime, _endTime),
    (_rule, _categoryId, _tracked, _yearKnown, _firstYear),
    _reminders.map((r) => (r.days, r.minutes, r.atMinute)).join(),
  );

  static DateTime _dateOf(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _nextHourOn(DateTime? day) {
    final now = DateTime.now();
    final d = day ?? now;
    // Hour 24 would roll over into the next day.
    return DateTime(d.year, d.month, d.day, min(now.hour + 1, 23));
  }

  static DateTime _at(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  @override
  void initState() {
    super.initState();
    _initial;
    for (final c in [_title, _place, _notes]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _setKind(EventKind kind) => setState(() {
    _kind = kind;
    _rule = null;
    _tracked = _isAnniversary;
    _reminders = [_defaultReminder];
  });

  void _setAllDay(bool value) => setState(() {
    _allDay = value;
    // A timed event that ends at midnight does not take that day.
    final endsAtMidnight = _endTime.hour == 0 && _endTime.minute == 0;
    if (value && endsAtMidnight && daysBetween(_startDate, _endDate) > 0) {
      _endDate = addDays(_endDate, -1);
    }
    _reminders = [_defaultReminder];
  });

  Future<void> _pickDate({required bool end}) async {
    // Without a known year the calendar opens in this one, so picking a day
    // does not take the placeholder year for the real one.
    final initial = end
        ? _endDate
        : _isAnniversary
        ? DateTime(
            _yearKnown ? _firstYear : DateTime.now().year,
            _startDate.month,
            _startDate.day,
          )
        : _startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (end) {
        _endDate = picked.isBefore(_startDate) ? _startDate : picked;
      } else if (_isAnniversary) {
        if (picked.year < DateTime.now().year) _yearKnown = true;
        _firstYear = picked.year;
        _startDate = picked;
      } else {
        final length = daysBetween(_startDate, _endDate);
        _rule = _rule?.movedWith(_startDate, picked);
        _startDate = picked;
        _endDate = addDays(picked, length);
      }
    });
  }

  Future<void> _pickTime({required bool end}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: end ? _endTime : _startTime,
    );
    if (picked == null) return;
    setState(() {
      if (end) {
        _endTime = picked;
        return;
      }
      // The event keeps its length.
      final length = _at(
        _endDate,
        _endTime,
      ).difference(_at(_startDate, _startTime));
      _startTime = picked;
      final newEnd = _at(_startDate, _startTime).add(length);
      _endDate = _dateOf(newEnd);
      _endTime = TimeOfDay.fromDateTime(newEnd);
    });
  }

  Future<void> _pickRepeat() async {
    final l = AppLocalizations.of(context);
    final presets = [null, for (final f in Frequency.values) RecurrenceRule(f)];
    // The record tells "no repeat" apart from a dismissed sheet.
    final picked = await showModalBottomSheet<(RecurrenceRule?, bool)>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: RadioGroup<RecurrenceRule?>(
            groupValue: _rule,
            onChanged: (v) => Navigator.pop(context, (v, false)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final rule in [
                  ...presets,
                  if (!presets.contains(_rule)) _rule,
                ])
                  RadioListTile<RecurrenceRule?>(
                    value: rule,
                    title: Text(ruleLabel(context, rule, _startDate)),
                  ),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: Text(l.repeatCustom),
                  onTap: () => Navigator.pop(context, (_rule, true)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    var (rule, custom) = picked;
    if (custom) {
      rule =
          await Navigator.of(context).push(
            MaterialPageRoute<RecurrenceRule>(
              builder: (_) => RepeatScreen(rule: _rule, start: _startDate),
            ),
          ) ??
          _rule;
    }
    setState(() => _rule = rule);
  }

  Future<void> _addReminder() async {
    final l = AppLocalizations.of(context);
    final presets = (_effectiveAllDay ? _allDayReminders : _timedReminders)
        .where((r) => !_reminders.contains(r));
    // The record tells "my own" apart from a dismissed sheet.
    final picked = await showModalBottomSheet<(Reminder?,)>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KoloSpace.md,
                  0,
                  KoloSpace.md,
                  KoloSpace.sm,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l.addReminder,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              for (final r in presets)
                ListTile(
                  leading: const Icon(Icons.notifications_none_rounded),
                  title: Text(reminderLabel(context, r)),
                  onTap: () => Navigator.pop(context, (r,)),
                ),
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: Text(l.reminderCustom),
                onTap: () => Navigator.pop(context, (null,)),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    final reminder =
        picked.$1 ??
        (await openReminderSheet(context, allDay: _effectiveAllDay))?.$1;
    if (reminder != null && !_reminders.contains(reminder)) {
      setState(() => _reminders = [..._reminders, reminder]);
    }
  }

  Future<void> _editReminder(Reminder old) async {
    final result = await openReminderSheet(
      context,
      allDay: _effectiveAllDay,
      initial: old,
    );
    if (result == null) return;
    final edited = result.$1;
    setState(() {
      // A set, as the edit may turn it into one that is already there.
      _reminders = {
        for (final r in _reminders)
          if (r != old) r else ?edited,
      }.toList();
    });
  }

  Event _event() {
    final date = _isAnniversary
        ? DateTime(
            _yearKnown ? _firstYear : _unknownYear,
            _startDate.month,
            _startDate.day,
          )
        : _startDate;
    return Event(
      id: _series?.id,
      title: _title.text.trim(),
      start: _effectiveAllDay ? date : _at(date, _startTime),
      end: _isAnniversary
          ? date
          : (_allDay ? _endDate : _at(_endDate, _endTime)),
      allDay: _effectiveAllDay,
      categoryId: _categoryId,
      place: _isAnniversary ? '' : _place.text.trim(),
      notes: _notes.text.trim(),
      rule: _isAnniversary ? const RecurrenceRule(Frequency.yearly) : _rule,
      isAnniversary: _isAnniversary,
      countsYears: _isAnniversary && _yearKnown,
      isTracked: _tracked,
      reminders: _reminders,
    );
  }

  bool get _isSeries => _series?.rule != null && !_series!.isAnniversary;

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final event = _event();
    final until = event.rule?.until;
    if (event.end.isBefore(event.start) ||
        (until != null && daysBetween(event.start, until) < 0)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.endBeforeStart)));
      return;
    }
    final repository = ref.read(eventsRepositoryProvider);
    if (!_isSeries) {
      await repository.save(startingOnRule(event));
    } else if (_fields != _initial) {
      final series = _series!;
      final scope = await askSeriesScope(
        context,
        title: l.changeSeriesTitle,
        // One date cannot have a rule, reminders or a star of its own.
        allowOne:
            (event.rule == series.rule ||
                event.rule ==
                    series.rule!.movedWith(
                      widget.occurrence!.date,
                      event.start,
                    )) &&
            event.isTracked == series.isTracked &&
            !event.isAnniversary &&
            listEquals(event.reminders, series.reminders),
      );
      if (scope == null) return;
      await repository.saveAll([
        for (final e in changeSeries(widget.occurrence!, event, scope))
          startingOnRule(e),
      ]);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final repository = ref.read(eventsRepositoryProvider);
    Event? left;
    if (_isSeries) {
      final scope = await askSeriesScope(
        context,
        title: l.deleteSeriesTitle,
        allowOne: true,
      );
      if (scope == null) return;
      left = deleteFromSeries(widget.occurrence!, scope);
    } else {
      final confirmed = await showKoloConfirm(
        context,
        title: l.deleteEventTitle,
        confirmLabel: l.delete,
        destructive: true,
      );
      if (!confirmed) return;
    }
    await (left == null
        ? repository.delete(_series!.id!)
        : repository.save(left));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _discard() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showKoloConfirm(
      context,
      title: l.discardTitle,
      confirmLabel: l.discard,
      destructive: true,
    );
    if (confirmed && mounted) Navigator.pop(context);
  }

  int _upcomingAge() {
    final now = _dateOf(DateTime.now());
    final thisYear = DateTime(now.year, _startDate.month, _startDate.day);
    return (thisYear.isBefore(now) ? now.year + 1 : now.year) - _firstYear;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tag = localeTag(context);
    final isNew = _series == null;
    final title = !isNew
        ? l.editEvent
        : (_isAnniversary ? l.newAnniversary : l.newEvent);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final accent = context.koloColors.accent;
    const gap = SizedBox(height: KoloSpace.md);

    return PopScope(
      canPop: _fields == _initial,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _discard();
      },
      child: Scaffold(
        appBar: KoloAppBar(
          title: title,
          actions: [
            if (!isNew)
              IconButton(
                tooltip: l.delete,
                onPressed: _delete,
                icon: const Icon(Icons.delete_rounded),
              ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
            vertical: KoloSpace.sm,
          ),
          children: [
            if (isNew) ...[
              SegmentedButton<EventKind>(
                segments: [
                  ButtonSegment(
                    value: EventKind.event,
                    label: Text(l.kindEvent),
                    icon: const Icon(Icons.event_rounded),
                  ),
                  ButtonSegment(
                    value: EventKind.anniversary,
                    label: Text(l.kindAnniversary),
                    icon: const Icon(Icons.cake_rounded),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (s) => _setKind(s.first),
              ),
              gap,
            ],
            TextField(
              controller: _title,
              autofocus: isNew,
              textCapitalization: TextCapitalization.sentences,
              style: text.titleLarge,
              decoration: InputDecoration(labelText: l.titleHint),
            ),
            gap,
            KoloSection(
              children: [
                if (_isAnniversary) ...[
                  ListTile(
                    leading: const Icon(Icons.calendar_today_rounded),
                    title: Text(
                      DateFormat(
                        _yearKnown ? 'd MMMM y' : 'd MMMM',
                        tag,
                      ).format(
                        DateTime(
                          _yearKnown ? _firstYear : _unknownYear,
                          _startDate.month,
                          _startDate.day,
                        ),
                      ),
                    ),
                    subtitle: _yearKnown
                        ? Text(l.willTurn(l.yearsCount(_upcomingAge())))
                        : null,
                    onTap: () => _pickDate(end: false),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.numbers_rounded),
                    title: Text(l.yearKnown),
                    value: _yearKnown,
                    onChanged: (v) => setState(() => _yearKnown = v),
                  ),
                ] else ...[
                  SwitchListTile(
                    secondary: const Icon(Icons.schedule_rounded),
                    title: Text(l.allDay),
                    value: _allDay,
                    onChanged: _setAllDay,
                  ),
                  _DateTimeRow(
                    label: l.starts,
                    date: dayLabel(context, _startDate),
                    time: _allDay ? null : timeLabel(context, _startTime),
                    onDate: () => _pickDate(end: false),
                    onTime: () => _pickTime(end: false),
                  ),
                  _DateTimeRow(
                    label: l.ends,
                    date: dayLabel(context, _endDate),
                    time: _allDay ? null : timeLabel(context, _endTime),
                    onDate: () => _pickDate(end: true),
                    onTime: () => _pickTime(end: true),
                  ),
                  ListTile(
                    leading: const Icon(Icons.repeat_rounded),
                    title: Text(ruleLabel(context, _rule, _startDate)),
                    onTap: _pickRepeat,
                  ),
                ],
              ],
            ),
            gap,
            KoloSection(
              title: l.reminders,
              children: [
                for (final r in _reminders)
                  ListTile(
                    leading: const Icon(Icons.notifications_none_rounded),
                    title: Text(reminderLabel(context, r)),
                    onTap: () => _editReminder(r),
                    trailing: const Icon(Icons.edit_rounded, size: 20),
                  ),
                ListTile(
                  leading: Icon(Icons.add_rounded, color: accent),
                  title: Text(
                    l.addReminder,
                    style: text.labelLarge?.copyWith(color: accent),
                  ),
                  onTap: _addReminder,
                ),
              ],
            ),
            gap,
            KoloSection(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    _tracked ? Icons.star_rounded : Icons.star_border_rounded,
                    color: _tracked ? accent : null,
                  ),
                  title: Text(l.track),
                  subtitle: Text(l.trackHint),
                  value: _tracked,
                  onChanged: (v) => setState(() => _tracked = v),
                ),
              ],
            ),
            gap,
            KoloSection(
              title: l.category,
              children: [
                Padding(
                  padding: const EdgeInsets.all(KoloSpace.md),
                  child: Wrap(
                    spacing: KoloSpace.sm,
                    runSpacing: KoloSpace.sm,
                    children: [
                      ChoiceChip(
                        label: Text(l.noCategory),
                        selected: _categoryId == null,
                        onSelected: (_) => setState(() => _categoryId = null),
                      ),
                      for (final c in categories)
                        ChoiceChip(
                          avatar: CircleAvatar(
                            backgroundColor: categoryScheme(
                              context,
                              Color(c.color),
                            ).primary,
                          ),
                          label: Text(c.name),
                          selected: _categoryId == c.id,
                          onSelected: (_) => setState(() => _categoryId = c.id),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (!_isAnniversary) ...[
              gap,
              TextField(
                controller: _place,
                decoration: InputDecoration(
                  labelText: l.place,
                  prefixIcon: const Icon(Icons.place_rounded),
                ),
              ),
            ],
            gap,
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.notes,
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
            ),
          ],
        ),
        bottomNavigationBar: KoloBottomAction(
          label: l.save,
          onPressed: _title.text.trim().isEmpty ? null : _save,
        ),
      ),
    );
  }
}

class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({
    required this.label,
    required this.date,
    required this.time,
    required this.onDate,
    required this.onTime,
  });

  final String label;
  final String date;
  final String? time;
  final VoidCallback onDate;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontFeatures: koloTabularFigures);
    return ListTile(
      leading: const SizedBox(width: 24),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: _Target(
              onTap: onDate,
              child: Text(date, style: style),
            ),
          ),
          if (time != null)
            _Target(
              onTap: onTime,
              padding: const EdgeInsets.symmetric(horizontal: KoloSpace.md),
              child: Text(time!, style: style),
            ),
        ],
      ),
    );
  }
}

class _Target extends StatelessWidget {
  const _Target({
    required this.onTap,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: KoloRadius.mark,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: padding,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: child,
          ),
        ),
      ),
    );
  }
}
