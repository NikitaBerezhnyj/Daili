// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Daili';

  @override
  String get navHome => 'Home';

  @override
  String get navMonth => 'Month';

  @override
  String get navDay => 'Day';

  @override
  String get search => 'Search';

  @override
  String get settings => 'Settings';

  @override
  String get add => 'Add';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In $count day',
    );
    return '$_temp0';
  }

  @override
  String daysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '$count year',
    );
    return '$_temp0';
  }

  @override
  String turns(String years) {
    return 'Turns $years';
  }

  @override
  String reminderBefore(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reminder $days days before at $time',
      one: 'Reminder $days day before at $time',
      zero: 'Reminder on the day at $time',
    );
    return '$_temp0';
  }

  @override
  String showAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get showLess => 'Show less';

  @override
  String get today => 'Today';

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '$count event',
      zero: 'no events',
    );
    return '$_temp0';
  }

  @override
  String tasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '$count task',
      zero: 'no tasks',
    );
    return '$_temp0';
  }

  @override
  String get dayPlan => 'Day plan';

  @override
  String get overdue => 'Not done earlier';

  @override
  String get freeDay => 'Nothing planned for today';

  @override
  String get emptyTitle => 'Your important dates will live here';

  @override
  String get emptyBody =>
      'Add a birthday, an anniversary or a deadline, and Daili will remind you ahead of time.';

  @override
  String get addFirstDate => 'Add a date';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get tomorrowShort => 'tomorrow';

  @override
  String get todayShort => 'today';

  @override
  String get newEvent => 'New event';

  @override
  String get newAnniversary => 'New anniversary';

  @override
  String get editEvent => 'Edit event';

  @override
  String get newTask => 'New task';

  @override
  String get kindEvent => 'Event';

  @override
  String get kindAnniversary => 'Anniversary';

  @override
  String get kindTask => 'Task';

  @override
  String get kindEventHint => 'A meeting, a deadline, a trip';

  @override
  String get kindAnniversaryHint => 'A birthday or any date that counts years';

  @override
  String get kindTaskHint => 'Something to do on a given day';

  @override
  String get save => 'Save';

  @override
  String get titleHint => 'Title';

  @override
  String get taskHint => 'What needs doing?';

  @override
  String get allDay => 'All day';

  @override
  String get starts => 'Starts';

  @override
  String get ends => 'Ends';

  @override
  String get date => 'Date';

  @override
  String get yearKnown => 'I know the year';

  @override
  String willTurn(String years) {
    return 'Turns $years this time';
  }

  @override
  String get repeatNone => 'Does not repeat';

  @override
  String get repeatDaily => 'Every day';

  @override
  String repeatWeekly(String weekday) {
    return 'Every week ($weekday)';
  }

  @override
  String repeatMonthly(int day) {
    return 'Every month on day $day';
  }

  @override
  String repeatYearly(String date) {
    return 'Every year on $date';
  }

  @override
  String get repeatCustom => 'Custom…';

  @override
  String get repeatCustomSoon => 'Custom repeats are coming soon';

  @override
  String get reminders => 'Reminders';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get removeReminder => 'Remove reminder';

  @override
  String get remindAtStart => 'When it starts';

  @override
  String remindMinutes(int count) {
    return '$count min before';
  }

  @override
  String remindHours(int count) {
    return '$count h before';
  }

  @override
  String remindDayOf(String time) {
    return 'On the day at $time';
  }

  @override
  String remindDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before at $time',
      one: '$days day before at $time',
    );
    return '$_temp0';
  }

  @override
  String get category => 'Category';

  @override
  String get noCategory => 'No category';

  @override
  String get track => 'Show in Upcoming';

  @override
  String get trackHint => 'Day countdown on the home screen';

  @override
  String get place => 'Place';

  @override
  String get notes => 'Notes';

  @override
  String get demoNotSaved => 'This is a demo, nothing is saved yet';

  @override
  String get scopeTitle => 'Change a repeating event';

  @override
  String get scopeThis => 'This event';

  @override
  String get scopeFollowing => 'This and following events';

  @override
  String get scopeAll => 'All events';

  @override
  String get openDay => 'Open day';

  @override
  String get nothingPlanned => 'Nothing planned';

  @override
  String get schedule => 'Schedule';

  @override
  String get addTask => 'Add task';

  @override
  String get addTime => 'Add time';

  @override
  String get removeTime => 'Remove time';

  @override
  String get remind => 'Remind me';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String tripDay(int n, int total) {
    return 'Day $n of $total';
  }
}
