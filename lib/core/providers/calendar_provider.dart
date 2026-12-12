import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/categories/domain/category.dart';
import '../../features/categories/providers/categories_provider.dart';
import '../../features/events/domain/event.dart';
import '../../features/events/providers/events_provider.dart';
import '../../features/tasks/domain/task.dart';
import '../../features/tasks/providers/tasks_provider.dart';
import '../utils/dates.dart';

/// Everything the calendar screens show.
class CalendarData {
  CalendarData(this.events, this.tasks, this.categories);

  final List<Event> events;
  final List<Task> tasks;
  final List<Category> categories;

  List<Task> tasksOn(DateTime day) => [
    for (final t in tasks)
      if (daysBetween(t.date, day) == 0) t,
  ];

  /// Undone tasks of the days before [today].
  List<Task> overdue(DateTime today) => [
    for (final t in tasks)
      if (!t.done && daysBetween(t.date, today) > 0) t,
  ];

  Color? colorOf(Event event) {
    for (final c in categories) {
      if (c.id == event.categoryId) return Color(c.color);
    }
    return null;
  }
}

final calendarProvider = Provider<AsyncValue<CalendarData>>((ref) {
  final events = ref.watch(eventsProvider);
  final tasks = ref.watch(tasksProvider);
  final categories = ref.watch(categoriesProvider);
  for (final value in [events, tasks, categories]) {
    if (value.hasError) return AsyncError(value.error!, value.stackTrace!);
    if (!value.hasValue) return const AsyncLoading();
  }
  return AsyncData(
    CalendarData(
      events.requireValue,
      tasks.requireValue,
      categories.requireValue,
    ),
  );
});
