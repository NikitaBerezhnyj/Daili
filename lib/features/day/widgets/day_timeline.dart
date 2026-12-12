import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../core/widgets/text_scale.dart';
import '../../events/domain/event.dart';
import '../../events/domain/occurrences.dart';
import '../../events/screens/event_form_screen.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/providers/tasks_provider.dart';
import '../../tasks/widgets/task_sheet.dart';

const _defaultStartHour = 7;

/// The part of an [Occurrence] or a timed [Task] that falls on the shown day.
class _Placed {
  _Placed(this.item, this.start, this.end);

  final Object item;
  final DateTime start;
  final DateTime end;
  int column = 0;
  int columns = 1;
}

// Greedy column packing: overlapping items share a cluster and split its width.
List<_Placed> _place(List<Occurrence> events, List<Task> tasks, DateTime day) {
  final dayStart = DateTime(day.year, day.month, day.day);
  final dayEnd = DateTime(day.year, day.month, day.day + 1);
  // A task has a time but no length.
  const short = Duration(minutes: 30);
  final placed = <_Placed>[];
  for (final o in events) {
    final start = o.start.isBefore(dayStart) ? dayStart : o.start;
    var end = o.end.isAfter(dayEnd) ? dayEnd : o.end;
    if (!end.isAfter(start)) end = start.add(short);
    placed.add(_Placed(o, start, end));
  }
  for (final t in tasks) {
    final start = DateTime(day.year, day.month, day.day, 0, t.minute!);
    placed.add(_Placed(t, start, start.add(short)));
  }
  placed.sort((a, b) => a.start.compareTo(b.start));

  var cluster = <_Placed>[];
  var columnEnds = <DateTime>[];
  DateTime? clusterEnd;

  void close() {
    for (final p in cluster) {
      p.columns = columnEnds.length;
    }
    cluster = [];
    columnEnds = [];
  }

  for (final p in placed) {
    if (clusterEnd != null && !p.start.isBefore(clusterEnd)) {
      close();
      clusterEnd = null;
    }
    var column = columnEnds.indexWhere((c) => !c.isAfter(p.start));
    if (column == -1) {
      column = columnEnds.length;
      columnEnds.add(p.end);
    } else {
      columnEnds[column] = p.end;
    }
    p.column = column;
    cluster.add(p);
    if (clusterEnd == null || p.end.isAfter(clusterEnd)) clusterEnd = p.end;
  }
  close();
  return placed;
}

class DayTimeline extends StatelessWidget {
  const DayTimeline({
    super.key,
    required this.day,
    required this.events,
    required this.tasks,
    required this.colorOf,
    required this.now,
    required this.onEmptyTap,
  });

  final DateTime day;
  final List<Occurrence> events;

  /// The day's tasks that have a time.
  final List<Task> tasks;
  final Color? Function(Event) colorOf;
  final DateTime? now;
  final ValueChanged<TimeOfDay> onEmptyTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hourHeight = scaled(context, 64);
    final placed = _place(events, tasks, day);
    final startHour = placed.fold(
      _defaultStartHour,
      (h, p) => min(h, p.start.hour),
    );
    final hours = 24 - startHour;
    final lead = timeWidth(context) + 8;
    double y(DateTime t) =>
        (t
                .difference(DateTime(day.year, day.month, day.day, startHour))
                .inMinutes /
            60) *
        hourHeight;
    final now = this.now;

    return Padding(
      padding: const EdgeInsets.only(top: KoloSpace.sm),
      child: SizedBox(
        height: hours * hourHeight,
        child: LayoutBuilder(
          builder: (context, box) {
            final area = box.maxWidth - lead;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // A shortcut to what the bottom action does, so no semantics of its own.
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTapUp: (d) => onEmptyTap(
                      TimeOfDay(
                        hour: min(
                          23,
                          startHour + d.localPosition.dy ~/ hourHeight,
                        ),
                        minute: 0,
                      ),
                    ),
                  ),
                ),
                for (var h = 0; h < hours; h++) ...[
                  Positioned(
                    top: h * hourHeight - 8,
                    left: 0,
                    width: timeWidth(context),
                    child: Text(
                      timeLabel(
                        context,
                        TimeOfDay(hour: startHour + h, minute: 0),
                      ),
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: koloTabularFigures,
                      ),
                    ),
                  ),
                  Positioned(
                    top: h * hourHeight,
                    left: lead,
                    right: 0,
                    child: Container(
                      height: 1,
                      color: scheme.outlineVariant.withValues(alpha: .6),
                    ),
                  ),
                ],
                for (final p in placed)
                  Positioned(
                    top: y(p.start) + 1,
                    height: max(scaled(context, 28), y(p.end) - y(p.start) - 2),
                    left: lead + area / p.columns * p.column,
                    width: area / p.columns - 4,
                    child: switch (p.item) {
                      Occurrence o => _Block(
                        occurrence: o,
                        start: p.start,
                        end: p.end,
                        color: colorOf(o.event),
                      ),
                      Task t => _TaskBlock(t),
                      _ => const SizedBox.shrink(),
                    },
                  ),
                if (now != null)
                  Positioned(
                    top: y(now) - 1,
                    left: lead - 4,
                    right: 0,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Container(height: 2, color: scheme.primary),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.occurrence,
    required this.start,
    required this.end,
    required this.color,
  });

  final Occurrence occurrence;
  final DateTime start;
  final DateTime end;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final event = occurrence.event;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final range =
        '${timeLabel(context, TimeOfDay.fromDateTime(start))}\u2013'
        '${timeLabel(context, TimeOfDay.fromDateTime(end))}';

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: KoloRadius.mark,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openEventForm(context, occurrence: occurrence),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: stripeColor(context, color)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: KoloSpace.sm),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final details = Text(
                      [
                        range,
                        if (event.place.isNotEmpty) event.place,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: koloTabularFigures,
                      ),
                    );
                    final titleLines = max(
                      1,
                      ((box.maxHeight - scaled(context, 28)) /
                              scaled(context, 20))
                          .floor(),
                    );
                    final title = Text(
                      event.title,
                      maxLines: titleLines,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    );
                    if (box.maxHeight < scaled(context, 44)) {
                      return Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: title,
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: KoloSpace.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [title, details],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined, unlike an event, and ticked off in place.
class _TaskBlock extends ConsumerWidget {
  const _TaskBlock(this.task);

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: KoloRadius.mark,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openTaskSheet(context, day: task.date, task: task),
        child: Row(
          children: [
            Checkbox(
              shape: const CircleBorder(),
              semanticLabel: task.title,
              value: task.done,
              onChanged: (_) => ref
                  .read(tasksRepositoryProvider)
                  .save(task.copyWith(done: !task.done)),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(
                  color: task.done ? scheme.onSurfaceVariant : null,
                  decoration: task.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
