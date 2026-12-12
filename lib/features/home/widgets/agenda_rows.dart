import 'package:flutter/material.dart';

import '../../../core/providers/calendar_provider.dart';
import '../../events/domain/occurrences.dart';
import '../../events/widgets/occurrence_row.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/widgets/task_tile.dart';
import '../domain/agenda.dart';

/// The rows of [agenda] for [day].
List<Widget> agendaRows(CalendarData data, DateTime day) => [
  for (final item in agenda(
    occurrences(data.events, day, day),
    data.tasksOn(day),
    day,
  ))
    switch (item) {
      Occurrence o => OccurrenceRow(o, day: day, color: data.colorOf(o.event)),
      Task t => TaskTile(t, inAgenda: true),
      _ => throw StateError('$item is not on an agenda'),
    },
];
