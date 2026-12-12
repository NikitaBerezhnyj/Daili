import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../features/categories/providers/categories_provider.dart';
import '../../features/events/providers/events_provider.dart';
import '../../features/tasks/providers/tasks_provider.dart';
import '../providers/calendar_provider.dart';

/// Loading and failure of the calendar, then [builder] with its data.
class CalendarView extends ConsumerWidget {
  const CalendarView({super.key, required this.builder});

  final Widget Function(CalendarData data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => KoloAsyncView(
    value: ref.watch(calendarProvider),
    loading: const KoloListSkeleton(),
    onRetry: () => ref
      ..invalidate(eventsProvider)
      ..invalidate(tasksProvider)
      ..invalidate(categoriesProvider),
    data: builder,
  );
}
