import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../demo/demo_calendar.dart';
import '../../../l10n/app_localizations.dart';

enum EventKind { event, anniversary }

enum _Scope { thisOne, following, all }

class _Reminder {
  const _Reminder.minutes(this.minutes) : days = 0, time = null;
  const _Reminder.days(this.days, this.time) : minutes = 0;

  final int minutes;
  final int days;
  final TimeOfDay? time;

  static const _nine = TimeOfDay(hour: 9, minute: 0);
  static const allDayPresets = [_Reminder.days(0, _nine), _Reminder.days(1, _nine), _Reminder.days(3, _nine), _Reminder.days(7, _nine)];
  static const timedPresets = [_Reminder.minutes(0), _Reminder.minutes(15), _Reminder.minutes(60), _Reminder.days(1, _nine)];

  String label(BuildContext context) {
    final l = AppLocalizations.of(context);
    final time = this.time;
    if (time != null) {
      final t = timeLabel(context, time);
      return days == 0 ? l.remindDayOf(t) : l.remindDays(days, t);
    }
    if (minutes == 0) return l.remindAtStart;
    if (minutes % 60 == 0) return l.remindHours(minutes ~/ 60);
    return l.remindMinutes(minutes);
  }

  @override
  bool operator ==(Object other) => other is _Reminder && other.minutes == minutes && other.days == days && other.time == time;

  @override
  int get hashCode => Object.hash(minutes, days, time);
}

Future<void> openEventForm(BuildContext context, {EventKind kind = EventKind.event, DemoEvent? event, DateTime? day}) {
  return Navigator.of(context).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => EventFormScreen(kind: kind, event: event, day: day),
  ));
}

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, required this.kind, this.event, this.day});

  final EventKind kind;
  final DemoEvent? event;
  final DateTime? day;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  late EventKind _kind = widget.event?.isAnniversary == true ? EventKind.anniversary : widget.kind;
  late final _title = TextEditingController(text: widget.event?.title);
  late final _place = TextEditingController(text: widget.event?.place);
  final _notes = TextEditingController();

  late bool _allDay = widget.event?.allDay ?? false;
  late final DateTime _initialStart = widget.event?.start ?? _nextHourOn(widget.day);
  late final DateTime _initialEnd = widget.event?.end ?? _initialStart.add(const Duration(hours: 1));
  late DateTime _startDate = DateUtils.dateOnly(_initialStart);
  late DateTime _endDate = DateUtils.dateOnly(_initialEnd);
  late TimeOfDay _startTime = TimeOfDay.fromDateTime(_initialStart);
  late TimeOfDay _endTime = TimeOfDay.fromDateTime(_initialEnd);
  late Repeat _repeat = widget.event?.repeat ?? Repeat.none;
  late DemoCategory? _category = widget.event?.category;
  late bool _tracked = widget.event?.tracked ?? false;
  late bool _yearKnown = widget.event?.years != null;
  late int _birthYear = widget.event?.years == null ? DateTime.now().year - 30 : _startDate.year - widget.event!.years!;
  late List<_Reminder> _reminders = [_defaultReminder];

  bool get _isAnniversary => _kind == EventKind.anniversary;
  bool get _effectiveAllDay => _isAnniversary || _allDay;
  _Reminder get _defaultReminder => _effectiveAllDay ? _Reminder.allDayPresets[1] : _Reminder.timedPresets[1];

  static DateTime _nextHourOn(DateTime? day) {
    final now = DateTime.now();
    final d = day ?? now;
    return DateTime(d.year, d.month, d.day, now.hour + 1);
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
        _repeat = kind == EventKind.anniversary ? Repeat.yearly : Repeat.none;
        _reminders = [_defaultReminder];
      });

  void _setAllDay(bool value) => setState(() {
        _allDay = value;
        _reminders = [_defaultReminder];
      });

  Future<void> _pickDate({required bool end}) async {
    final initial = end ? _endDate : (_isAnniversary && _yearKnown ? DateTime(_birthYear, _startDate.month, _startDate.day) : _startDate);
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
        _birthYear = picked.year;
        _startDate = picked;
      } else {
        final length = daysBetween(_startDate, _endDate);
        _startDate = picked;
        _endDate = addDays(picked, length);
      }
    });
  }

  Future<void> _pickTime({required bool end}) async {
    final picked = await showTimePicker(context: context, initialTime: end ? _endTime : _startTime);
    if (picked == null) return;
    setState(() => end ? _endTime = picked : _startTime = picked);
  }

  Future<void> _pickRepeat() async {
    final l = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<Repeat>(
      context: context,
      builder: (context) => SafeArea(
        child: RadioGroup<Repeat>(
          groupValue: _repeat,
          onChanged: (v) => Navigator.pop(context, v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final r in Repeat.values) RadioListTile<Repeat>(value: r, title: Text(_repeatLabel(context, r))),
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: Text(l.repeatCustom),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text(l.repeatCustomSoon)));
                },
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _repeat = picked);
  }

  Future<void> _addReminder() async {
    final presets = (_effectiveAllDay ? _Reminder.allDayPresets : _Reminder.timedPresets).where((r) => !_reminders.contains(r));
    final picked = await showModalBottomSheet<_Reminder>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in presets)
              ListTile(
                leading: const Icon(Icons.notifications_none_rounded),
                title: Text(r.label(context)),
                onTap: () => Navigator.pop(context, r),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _reminders = [..._reminders, picked]);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (widget.event != null && widget.event!.repeat != Repeat.none && !_isAnniversary) {
      final scope = await showDialog<_Scope>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(l.scopeTitle),
          children: [
            for (final (scope, label) in [(_Scope.thisOne, l.scopeThis), (_Scope.following, l.scopeFollowing), (_Scope.all, l.scopeAll)])
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, scope),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
              ),
          ],
        ),
      );
      if (scope == null) return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(l.demoNotSaved)));
  }

  String _repeatLabel(BuildContext context, Repeat repeat) {
    final l = AppLocalizations.of(context);
    final tag = localeTag(context);
    return switch (repeat) {
      Repeat.none => l.repeatNone,
      Repeat.daily => l.repeatDaily,
      Repeat.weekly => l.repeatWeekly(DateFormat('EEEE', tag).format(_startDate)),
      Repeat.monthly => l.repeatMonthly(_startDate.day),
      Repeat.yearly => l.repeatYearly(DateFormat('d MMMM', tag).format(_startDate)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tag = localeTag(context);
    final isNew = widget.event == null;
    final title = !isNew ? l.editEvent : (_isAnniversary ? l.newAnniversary : l.newEvent);

    const gap = SizedBox(height: KoloSpace.md);
    final accent = context.koloColors.accent;

    return Scaffold(
      appBar: KoloAppBar(title: title),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
          vertical: KoloSpace.sm,
        ),
        children: [
          if (isNew) ...[
            SegmentedButton<EventKind>(
              segments: [
                ButtonSegment(value: EventKind.event, label: Text(l.kindEvent), icon: const Icon(Icons.event_rounded)),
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
                    DateFormat(_yearKnown ? 'd MMMM y' : 'd MMMM', tag).format(
                      _yearKnown ? DateTime(_birthYear, _startDate.month, _startDate.day) : _startDate,
                    ),
                  ),
                  subtitle: _yearKnown ? Text(l.willTurn(l.yearsCount(_upcomingAge()))) : null,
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
                  title: Text(r.label(context)),
                  trailing: IconButton(
                    tooltip: l.removeReminder,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => _reminders = [..._reminders]..remove(r)),
                  ),
                ),
              ListTile(
                leading: Icon(Icons.add_rounded, color: accent),
                title: Text(l.addReminder, style: text.labelLarge?.copyWith(color: accent)),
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
                    for (final c in [null, ...demoCategories])
                      ChoiceChip(
                        avatar: c == null
                            ? null
                            : CircleAvatar(backgroundColor: categoryScheme(context, c.color).primary),
                        label: Text(c?.name ?? l.noCategory),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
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
              decoration: InputDecoration(labelText: l.place, prefixIcon: const Icon(Icons.place_rounded)),
            ),
          ],
          gap,
          TextField(
            controller: _notes,
            minLines: 1,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l.notes, prefixIcon: const Icon(Icons.notes_rounded)),
          ),
        ],
      ),
      bottomNavigationBar: KoloBottomAction(label: l.save, onPressed: _save),
    );
  }

  int _upcomingAge() {
    final now = DateUtils.dateOnly(DateTime.now());
    final thisYear = DateTime(now.year, _startDate.month, _startDate.day);
    final next = thisYear.isBefore(now) ? DateTime(now.year + 1, _startDate.month, _startDate.day) : thisYear;
    return next.year - _birthYear;
  }
}

class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({required this.label, required this.date, required this.time, required this.onDate, required this.onTime});

  final String label;
  final String date;
  final String? time;
  final VoidCallback onDate;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(fontFeatures: koloTabularFigures);
    return ListTile(
      leading: const SizedBox(width: 24),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      subtitle: Row(
        children: [
          Expanded(child: _Target(onTap: onDate, child: Text(date, style: style))),
          if (time != null) _Target(onTap: onTime, padding: const EdgeInsets.symmetric(horizontal: KoloSpace.md), child: Text(time!, style: style)),
        ],
      ),
    );
  }
}

class _Target extends StatelessWidget {
  const _Target({required this.onTap, required this.child, this.padding = EdgeInsets.zero});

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
        child: Padding(padding: padding, child: Align(alignment: AlignmentDirectional.centerStart, widthFactor: 1, child: child)),
      ),
    );
  }
}
