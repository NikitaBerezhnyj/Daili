import 'dart:math';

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
import '../domain/event.dart';
import '../providers/events_provider.dart';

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
  Event? event,
  DateTime? day,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => EventFormScreen(kind: kind, event: event, day: day),
    ),
  );
}

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, required this.kind, this.event, this.day});

  final EventKind kind;
  final Event? event;
  final DateTime? day;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  late EventKind _kind = widget.event?.isAnniversary == true
      ? EventKind.anniversary
      : widget.kind;
  late final _title = TextEditingController(text: widget.event?.title);
  late final _place = TextEditingController(text: widget.event?.place);
  late final _notes = TextEditingController(text: widget.event?.notes);

  late bool _allDay = widget.event?.allDay ?? false;
  late final DateTime _initialStart =
      widget.event?.start ?? _nextHourOn(widget.day);
  late final DateTime _initialEnd =
      widget.event?.end ?? _initialStart.add(const Duration(hours: 1));
  late DateTime _startDate = _dateOf(_initialStart);
  late DateTime _endDate = _dateOf(_initialEnd);
  late TimeOfDay _startTime = TimeOfDay.fromDateTime(_initialStart);
  late TimeOfDay _endTime = TimeOfDay.fromDateTime(_initialEnd);
  late Frequency? _repeat = widget.event?.rule?.frequency;
  late int? _categoryId = widget.event?.categoryId;
  late bool _tracked = widget.event?.isTracked ?? _isAnniversary;
  late bool _yearKnown = widget.event?.countsYears ?? false;
  late int _firstYear = _yearKnown ? _startDate.year : DateTime.now().year - 30;
  late List<Reminder> _reminders =
      widget.event?.reminders ?? [_defaultReminder];
  late final _initial = _fields;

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
    (_repeat, _categoryId, _tracked, _yearKnown, _firstYear),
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
    _repeat = null;
    _tracked = _isAnniversary;
    _reminders = [_defaultReminder];
  });

  void _setAllDay(bool value) => setState(() {
    _allDay = value;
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
    final picked = await showModalBottomSheet<(Frequency?,)>(
      context: context,
      builder: (context) => SafeArea(
        child: RadioGroup<Frequency?>(
          groupValue: _repeat,
          onChanged: (v) => Navigator.pop(context, (v,)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final f in [null, ...Frequency.values])
                RadioListTile<Frequency?>(
                  value: f,
                  title: Text(_repeatLabel(context, f)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _repeat = picked.$1);
  }

  Future<void> _addReminder() async {
    final presets = (_effectiveAllDay ? _allDayReminders : _timedReminders)
        .where((r) => !_reminders.contains(r));
    final picked = await showModalBottomSheet<Reminder>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in presets)
              ListTile(
                leading: const Icon(Icons.notifications_none_rounded),
                title: Text(reminderLabel(context, r)),
                onTap: () => Navigator.pop(context, r),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _reminders = [..._reminders, picked]);
  }

  Event _event() {
    final date = _isAnniversary
        ? DateTime(
            _yearKnown ? _firstYear : _unknownYear,
            _startDate.month,
            _startDate.day,
          )
        : _startDate;
    final repeat = _isAnniversary ? Frequency.yearly : _repeat;
    return Event(
      id: widget.event?.id,
      title: _title.text.trim(),
      start: _effectiveAllDay ? date : _at(date, _startTime),
      end: _isAnniversary
          ? date
          : (_allDay ? _endDate : _at(_endDate, _endTime)),
      allDay: _effectiveAllDay,
      categoryId: _categoryId,
      place: _isAnniversary ? '' : _place.text.trim(),
      notes: _notes.text.trim(),
      rule: repeat == null ? null : RecurrenceRule(repeat),
      isAnniversary: _isAnniversary,
      countsYears: _isAnniversary && _yearKnown,
      isTracked: _tracked,
      reminders: _reminders,
    );
  }

  Future<void> _save() async {
    final event = _event();
    if (event.end.isBefore(event.start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).endBeforeStart)),
      );
      return;
    }
    await ref.read(eventsRepositoryProvider).save(event);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final event = widget.event!;
    final confirmed = await showKoloConfirm(
      context,
      title: l.deleteEventTitle,
      message: event.rule == null ? null : l.deleteSeriesMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(eventsRepositoryProvider).delete(event.id!);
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

  String _repeatLabel(BuildContext context, Frequency? repeat) {
    final l = AppLocalizations.of(context);
    final tag = localeTag(context);
    return switch (repeat) {
      null => l.repeatNone,
      Frequency.daily => l.repeatDaily,
      Frequency.weekly => l.repeatWeekly(
        DateFormat('EEEE', tag).format(_startDate),
      ),
      Frequency.monthly => l.repeatMonthly(_startDate.day),
      Frequency.yearly => l.repeatYearly(
        DateFormat('d MMMM', tag).format(_startDate),
      ),
    };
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
    final isNew = widget.event == null;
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
                    title: Text(_repeatLabel(context, _repeat)),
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
                    trailing: IconButton(
                      tooltip: l.removeReminder,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(
                        () => _reminders = [..._reminders]..remove(r),
                      ),
                    ),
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
