import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../../reminders/providers/notification_settings_provider.dart';
import '../../reminders/providers/notifications_provider.dart';
import '../domain/task.dart';
import '../providers/tasks_provider.dart';

Future<void> openTaskSheet(
  BuildContext context, {
  required DateTime day,
  TimeOfDay? time,
  Task? task,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _TaskSheet(day: day, time: time, task: task),
  );
}

class _TaskSheet extends ConsumerStatefulWidget {
  const _TaskSheet({required this.day, required this.time, required this.task});

  final DateTime day;
  final TimeOfDay? time;
  final Task? task;

  @override
  ConsumerState<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends ConsumerState<_TaskSheet> {
  late final _title = TextEditingController(text: widget.task?.title);
  late DateTime _day = widget.task?.date ?? widget.day;
  late TimeOfDay? _time = switch (widget.task?.minute) {
    final int m => TimeOfDay(hour: m ~/ 60, minute: m % 60),
    null => widget.time,
  };
  late var _remind = widget.task?.remind ?? false;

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
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final time = _time;
    await ref
        .read(tasksRepositoryProvider)
        .save(
          Task(
            id: widget.task?.id,
            title: title,
            date: _day,
            minute: time == null ? null : time.hour * 60 + time.minute,
            done: widget.task?.done ?? false,
            remind: _remind,
          ),
        );
    if (_remind && mounted && ref.read(notificationSettingsProvider).enabled) {
      await ref.read(notificationsProvider).requestPermission();
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showKoloConfirm(
      context,
      title: l.deleteTaskTitle,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(tasksRepositoryProvider).delete(widget.task!.id!);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final time = _time;
    final isNew = widget.task == null;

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
          Text(
            isNew ? l.newTask : l.editTask,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: KoloSpace.sm),
          TextField(
            controller: _title,
            autofocus: isNew,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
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
                ActionChip(
                  avatar: const Icon(Icons.schedule_rounded),
                  label: Text(l.addTime),
                  onPressed: _pickTime,
                )
              else ...[
                InputChip(
                  avatar: const Icon(Icons.schedule_rounded),
                  label: Text(
                    timeLabel(context, time),
                    style: const TextStyle(fontFeatures: koloTabularFigures),
                  ),
                  onPressed: _pickTime,
                  deleteButtonTooltipMessage: l.removeTime,
                  onDeleted: () => setState(() {
                    _time = null;
                    _remind = false;
                  }),
                ),
                FilterChip(
                  avatar: _remind
                      ? null
                      : const Icon(Icons.notifications_none_rounded),
                  label: Text(l.remind),
                  selected: _remind,
                  onSelected: (v) => setState(() => _remind = v),
                ),
              ],
            ],
          ),
          const SizedBox(height: KoloSpace.md),
          Row(
            children: [
              if (!isNew)
                IconButton(
                  tooltip: l.delete,
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_rounded),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(KoloLocalizations.of(context).cancel),
              ),
              const SizedBox(width: KoloSpace.sm),
              FilledButton(
                onPressed: _title.text.trim().isEmpty ? null : _save,
                child: Text(isNew ? l.add : l.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
