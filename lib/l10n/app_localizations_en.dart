// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navMonth => 'Month';

  @override
  String get navDay => 'Day';

  @override
  String get add => 'Add';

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
  String showMore(int count) {
    return '$count more';
  }

  @override
  String get showLess => 'Show less';

  @override
  String get today => 'Today';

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
  String get scopeTitle => 'Change a repeating event';

  @override
  String get scopeThis => 'This event';

  @override
  String get scopeFollowing => 'This and following';

  @override
  String get scopeAll => 'All';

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

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryBirthdays => 'Birthdays';

  @override
  String get categoryHolidays => 'Holidays';

  @override
  String get delete => 'Delete';

  @override
  String get deleteEventTitle => 'Delete this event?';

  @override
  String get deleteTaskTitle => 'Delete this task?';

  @override
  String get discardTitle => 'Discard the changes?';

  @override
  String get discard => 'Discard';

  @override
  String get endBeforeStart => 'The end is before the start';

  @override
  String get editTask => 'Edit task';

  @override
  String get repeatTitle => 'Repeat';

  @override
  String get done => 'Done';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String get unitDays => 'Days';

  @override
  String get unitWeeks => 'Weeks';

  @override
  String get unitMonths => 'Months';

  @override
  String get unitYears => 'Years';

  @override
  String repeatOnPosition(String week, String day, String name) {
    String _temp0 = intl.Intl.selectLogic(week, {
      'w1': 'Monthly on the first $name',
      'w2': 'Monthly on the second $name',
      'w3': 'Monthly on the third $name',
      'w4': 'Monthly on the fourth $name',
      'other': 'Monthly on the last $name',
    });
    return '$_temp0';
  }

  @override
  String get endsNever => 'Never';

  @override
  String get endsOn => 'On a date';

  @override
  String endsAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'After $n times',
      one: 'After 1 time',
    );
    return '$_temp0';
  }

  @override
  String untilDate(String date) {
    return 'until $date';
  }

  @override
  String timesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String get pickDate => 'Pick a date';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get changeSeriesTitle => 'Change repeating event';

  @override
  String get deleteSeriesTitle => 'Delete repeating event';

  @override
  String get scopeOne => 'Only this one';

  @override
  String get everyWeek => 'Every week';

  @override
  String get everyMonth => 'Every month';

  @override
  String get everyYear => 'Every year';

  @override
  String get reminderCustom => 'Custom…';

  @override
  String get editReminder => 'Reminder';

  @override
  String get reminderAmount => 'How many';

  @override
  String get unitMinutes => 'Minutes';

  @override
  String get unitHours => 'Hours';

  @override
  String remindHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min before';
  }

  @override
  String get channelEvents => 'Events';

  @override
  String get channelTasks => 'Tasks';

  @override
  String get notificationsMissing => 'Notifications not arriving?';

  @override
  String get notificationsMissingHint =>
      'In the system settings, allow notifications and lift the battery restrictions';

  @override
  String get notifications => 'Notifications';

  @override
  String get sendNotifications => 'Send notifications';

  @override
  String get notificationTypes => 'Notification types';

  @override
  String get noNotificationTypes => 'All switched off';

  @override
  String get kindAnniversaries => 'Anniversaries';

  @override
  String get categories => 'Categories';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryName => 'Name';

  @override
  String get addCategory => 'Add category';

  @override
  String get noCategories => 'No categories yet';

  @override
  String colorNumber(int n) {
    return 'Color $n';
  }

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String deleteCategoryMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events will be left without a category',
      one: '$count event will be left without a category',
    );
    return '$_temp0';
  }

  @override
  String get calendarSettings => 'Calendar';

  @override
  String get firstDayOfWeek => 'First day of the week';

  @override
  String get firstDayAuto => 'From the language';

  @override
  String get defaultReminderTimed => 'Reminder: events with a time';

  @override
  String get defaultReminderAllDay => 'Reminder: all-day and anniversaries';

  @override
  String get noReminder => 'No reminder';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Event title';

  @override
  String get searchStart => 'Find an event by its title';

  @override
  String get searchNothing => 'No events with this title';

  @override
  String get data => 'Data';

  @override
  String get exportBackup => 'Save a backup';

  @override
  String get exportBackupHint => 'A file with all events, tasks and categories';

  @override
  String get importBackup => 'Restore from a backup';

  @override
  String get restoreTitle => 'Replace everything?';

  @override
  String get restoreMessage =>
      'Everything in Daili now will be replaced with what the file holds.';

  @override
  String get restoreAction => 'Choose a file';

  @override
  String get restoreDone => 'Restored from the backup';

  @override
  String get restoreInvalid => 'This is not a Daili backup';

  @override
  String get backupFailed => 'That didn\'t work. Try again.';
}
