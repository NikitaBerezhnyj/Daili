import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/rows.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/task.dart';
import '../providers/tasks_provider.dart';
import 'task_sheet.dart';

class TaskTile extends ConsumerWidget {
  const TaskTile(
    this.task, {
    super.key,
    this.showDate = false,
    this.inAgenda = false,
  });

  final Task task;
  final bool showDate;
  final bool inAgenda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minute = task.minute;
    final time = minute == null
        ? null
        : TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
    final parts = [
      if (showDate) dayLabel(context, task.date),
      if (time != null && !inAgenda) timeLabel(context, time),
    ];
    return TaskRow(
      title: task.title,
      start: inAgenda ? time : null,
      done: task.done,
      subtitle: parts.isEmpty ? null : parts.join(' \u00b7 '),
      onToggle: () => ref
          .read(tasksRepositoryProvider)
          .save(task.copyWith(done: !task.done)),
      editLabel: AppLocalizations.of(context).editTask,
      onEdit: () => openTaskSheet(context, day: task.date, task: task),
    );
  }
}
