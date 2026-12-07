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
}
