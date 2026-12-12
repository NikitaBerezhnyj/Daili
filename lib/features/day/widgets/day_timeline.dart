import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/category_color.dart';
import '../../../core/widgets/text_scale.dart';
import '../../events/domain/event.dart';
import '../../events/domain/occurrences.dart';
import '../../events/screens/event_form_screen.dart';

const _defaultStartHour = 7;

/// The part of a timed occurrence that falls on the shown day.
class _Placed {
  _Placed(this.occurrence, this.start, this.end);

  final Occurrence occurrence;
  final DateTime start;
  final DateTime end;
  int column = 0;
  int columns = 1;
}

// Greedy column packing: overlapping events share a cluster and split its width.
List<_Placed> _place(List<Occurrence> events, DateTime day) {
  final dayStart = DateTime(day.year, day.month, day.day);
  final dayEnd = DateTime(day.year, day.month, day.day + 1);
  final placed = <_Placed>[];
  for (final o in events) {
    final start = o.start.isBefore(dayStart) ? dayStart : o.start;
    var end = o.end.isAfter(dayEnd) ? dayEnd : o.end;
    if (!end.isAfter(start)) end = start.add(const Duration(minutes: 30));
    placed.add(_Placed(o, start, end));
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
    required this.colorOf,
    required this.now,
  });

  final DateTime day;
  final List<Occurrence> events;
  final Color? Function(Event) colorOf;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hourHeight = scaled(context, 64);
    final placed = _place(events, day);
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
                    child: _Block(
                      occurrence: p.occurrence,
                      start: p.start,
                      end: p.end,
                      color: colorOf(p.occurrence.event),
                    ),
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
