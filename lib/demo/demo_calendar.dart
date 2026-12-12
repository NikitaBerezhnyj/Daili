import 'package:flutter/material.dart';

class DemoCategory {
  const DemoCategory(this.name, this.color);

  final String name;
  final Color color;
}

const categoryPalette = [
  Color(0xFF6750A4),
  Color(0xFF47617A),
  Color(0xFF9C4A6B),
  Color(0xFF8B5000),
  Color(0xFF3B6939),
  Color(0xFF9A4530),
];

final demoCategories = [
  DemoCategory('Особисте', categoryPalette[0]),
  DemoCategory('Робота', categoryPalette[1]),
  DemoCategory('Дні народження', categoryPalette[2]),
  DemoCategory('Свята', categoryPalette[3]),
];

enum Repeat { none, daily, weekly, monthly, yearly }

class DemoEvent {
  const DemoEvent(
    this.title,
    this.start, {
    this.end,
    this.allDay = false,
    this.category,
    this.place,
    this.years,
    this.repeat = Repeat.none,
    this.tracked = false,
  });

  final String title;
  final DateTime start;
  final DateTime? end;
  final bool allDay;
  final DemoCategory? category;
  final String? place;
  final int? years;
  final Repeat repeat;
  final bool tracked;

  bool get isAnniversary => years != null;
  DateTime get firstDay => DateUtils.dateOnly(start);
  DateTime get lastDay => DateUtils.dateOnly(end ?? start);
  bool get isMultiDay => allDay && lastDay.isAfter(firstDay);

  bool occursOn(DateTime day) => !day.isBefore(firstDay) && !day.isAfter(lastDay);
}

class DemoTask {
  DemoTask(this.title, this.date, {this.done = false});

  final String title;
  final DateTime date;
  bool done;
}

class DemoCalendar {
  DemoCalendar(DateTime today) : events = _events(today), tasks = _tasks(today);

  final List<DemoEvent> events;
  final List<DemoTask> tasks;

  List<DemoEvent> eventsOn(DateTime day) {
    final list = events.where((e) => e.occursOn(day)).toList()
      ..sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.start.compareTo(b.start);
      });
    return list;
  }

  List<DemoTask> tasksOn(DateTime day) => tasks.where((t) => DateUtils.isSameDay(t.date, day)).toList();

  static List<DemoEvent> _events(DateTime today) {
    final [personal, work, birthdays, holidays] = demoCategories;
    DateTime at(int offset, [int hour = 0, int minute = 0]) =>
        DateTime(today.year, today.month, today.day + offset, hour, minute);

    return [
      DemoEvent('Стоматолог', at(0, 10), end: at(0, 10, 45), category: personal, place: 'вул. Січових Стрільців, 12'),
      DemoEvent('Дзвінок з командою', at(0, 14), end: at(0, 15, 30), category: work, repeat: Repeat.weekly),
      DemoEvent('Огляд дизайну', at(0, 14, 30), end: at(0, 15, 15), category: work),
      DemoEvent('Стендап', at(1, 9, 30), end: at(1, 9, 45), category: work, repeat: Repeat.daily),
      DemoEvent('Кіно з Андрієм', at(2, 19), end: at(2, 21, 30), category: personal, place: 'Планета Кіно'),
      DemoEvent('День народження Олі', at(3), allDay: true, category: birthdays, years: 30, repeat: Repeat.yearly, tracked: true),
      DemoEvent('Здача курсової', at(11), allDay: true, category: personal, tracked: true),
      DemoEvent('Відпустка в Карпатах', at(14), end: at(20), allDay: true, category: personal),
      DemoEvent('Новий рік', DateTime(today.year + 1), allDay: true, category: holidays, repeat: Repeat.yearly, tracked: true),
      DemoEvent('Зустріч з друзями', at(-3, 19), end: at(-3, 22), category: personal),
      for (var week = -4; week <= 8; week++)
        DemoEvent('Спортзал', at(week * 7 + 4, 18), end: at(week * 7 + 4, 19, 30), category: personal, repeat: Repeat.weekly),
    ];
  }

  static List<DemoTask> _tasks(DateTime today) {
    DateTime day(int offset) => DateTime(today.year, today.month, today.day + offset);
    return [
      DemoTask('Купити квитки на потяг', day(0), done: true),
      DemoTask('Подзвонити бабусі', day(0)),
      DemoTask('Відправити документи до 17:00', day(0)),
      DemoTask('Купити подарунок Олі', day(2)),
      DemoTask('Зібрати рюкзак', day(13)),
    ];
  }
}
