import 'package:flutter/material.dart';

class UpcomingDate {
  const UpcomingDate(this.title, this.date, {this.years, this.reminderDays, this.reminderTime});

  final String title;
  final DateTime date;
  final int? years;
  final int? reminderDays;
  final TimeOfDay? reminderTime;
}

class TodayEvent {
  const TodayEvent(this.title, this.start, this.end, {this.place, this.secondary = false});

  final String title;
  final TimeOfDay start;
  final TimeOfDay end;
  final String? place;
  final bool secondary;
}

class DayTask {
  DayTask(this.title, {this.done = false, this.from});

  final String title;
  bool done;
  final DateTime? from;
}

class HomeData {
  const HomeData({required this.upcoming, required this.events, required this.overdue, required this.tasks});

  final List<UpcomingDate> upcoming;
  final List<TodayEvent> events;
  final List<DayTask> overdue;
  final List<DayTask> tasks;
}

HomeData demoHome(DateTime today) {
  DateTime day(int offset) => DateTime(today.year, today.month, today.day + offset);
  return HomeData(
    upcoming: [
      UpcomingDate('День народження Олі', day(3), years: 30, reminderDays: 1, reminderTime: const TimeOfDay(hour: 9, minute: 0)),
      UpcomingDate('Здача курсової', day(11)),
      UpcomingDate('Новий рік', DateTime(today.year + 1)),
      UpcomingDate('Річниця дружби з Катею', day(38), years: 3),
      UpcomingDate('День народження мами', day(61), years: 48),
    ],
    events: const [
      TodayEvent('Стоматолог', TimeOfDay(hour: 10, minute: 0), TimeOfDay(hour: 10, minute: 45), place: 'вул. Січових Стрільців, 12'),
      TodayEvent('Дзвінок з командою', TimeOfDay(hour: 14, minute: 0), TimeOfDay(hour: 15, minute: 30), secondary: true),
    ],
    overdue: [DayTask('Оплатити інтернет', from: day(-2))],
    tasks: [
      DayTask('Купити квитки на потяг', done: true),
      DayTask('Подзвонити бабусі'),
      DayTask('Відправити документи до 17:00'),
    ],
  );
}
