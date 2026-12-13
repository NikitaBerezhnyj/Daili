import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('uk'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get navMonth;

  /// No description provided for @navDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get navDay;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{In {count} day} other{In {count} days}}'**
  String inDays(int count);

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{day} other{days}}'**
  String daysUnit(int count);

  /// No description provided for @yearsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} year} other{{count} years}}'**
  String yearsCount(int count);

  /// No description provided for @turns.
  ///
  /// In en, this message translates to:
  /// **'Turns {years}'**
  String turns(String years);

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String showMore(int count);

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @dayPlan.
  ///
  /// In en, this message translates to:
  /// **'Day plan'**
  String get dayPlan;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Not done earlier'**
  String get overdue;

  /// No description provided for @freeDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today'**
  String get freeDay;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your important dates will live here'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a birthday, an anniversary or a deadline, and Daili will remind you ahead of time.'**
  String get emptyBody;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @tomorrowShort.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get tomorrowShort;

  /// No description provided for @todayShort.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayShort;

  /// No description provided for @newEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get newEvent;

  /// No description provided for @newAnniversary.
  ///
  /// In en, this message translates to:
  /// **'New anniversary'**
  String get newAnniversary;

  /// No description provided for @editEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editEvent;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @kindEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get kindEvent;

  /// No description provided for @kindAnniversary.
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get kindAnniversary;

  /// No description provided for @kindTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get kindTask;

  /// No description provided for @kindEventHint.
  ///
  /// In en, this message translates to:
  /// **'A meeting, a deadline, a trip'**
  String get kindEventHint;

  /// No description provided for @kindAnniversaryHint.
  ///
  /// In en, this message translates to:
  /// **'A birthday or any date that counts years'**
  String get kindAnniversaryHint;

  /// No description provided for @kindTaskHint.
  ///
  /// In en, this message translates to:
  /// **'Something to do on a given day'**
  String get kindTaskHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleHint;

  /// No description provided for @taskHint.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get taskHint;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDay;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @yearKnown.
  ///
  /// In en, this message translates to:
  /// **'I know the year'**
  String get yearKnown;

  /// No description provided for @willTurn.
  ///
  /// In en, this message translates to:
  /// **'Turns {years} this time'**
  String willTurn(String years);

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get repeatNone;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week ({weekday})'**
  String repeatWeekly(String weekday);

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month on day {day}'**
  String repeatMonthly(int day);

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year on {date}'**
  String repeatYearly(String date);

  /// No description provided for @repeatCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get repeatCustom;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @removeReminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get removeReminder;

  /// No description provided for @remindAtStart.
  ///
  /// In en, this message translates to:
  /// **'When it starts'**
  String get remindAtStart;

  /// No description provided for @remindMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min before'**
  String remindMinutes(int count);

  /// No description provided for @remindHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h before'**
  String remindHours(int count);

  /// No description provided for @remindDayOf.
  ///
  /// In en, this message translates to:
  /// **'On the day at {time}'**
  String remindDayOf(String time);

  /// No description provided for @remindDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day before at {time}} other{{days} days before at {time}}}'**
  String remindDays(int days, String time);

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Show in Upcoming'**
  String get track;

  /// No description provided for @trackHint.
  ///
  /// In en, this message translates to:
  /// **'Day countdown on the home screen'**
  String get trackHint;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @scopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change a repeating event'**
  String get scopeTitle;

  /// No description provided for @scopeThis.
  ///
  /// In en, this message translates to:
  /// **'This event'**
  String get scopeThis;

  /// No description provided for @scopeFollowing.
  ///
  /// In en, this message translates to:
  /// **'This and following'**
  String get scopeFollowing;

  /// No description provided for @scopeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get scopeAll;

  /// No description provided for @openDay.
  ///
  /// In en, this message translates to:
  /// **'Open day'**
  String get openDay;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get nothingPlanned;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTask;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get addTime;

  /// No description provided for @removeTime.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get removeTime;

  /// No description provided for @remind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remind;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @tripDay.
  ///
  /// In en, this message translates to:
  /// **'Day {n} of {total}'**
  String tripDay(int n, int total);

  /// No description provided for @categoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// No description provided for @categoryBirthdays.
  ///
  /// In en, this message translates to:
  /// **'Birthdays'**
  String get categoryBirthdays;

  /// No description provided for @categoryHolidays.
  ///
  /// In en, this message translates to:
  /// **'Holidays'**
  String get categoryHolidays;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this event?'**
  String get deleteEventTitle;

  /// No description provided for @deleteTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get deleteTaskTitle;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the changes?'**
  String get discardTitle;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @endBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end is before the start'**
  String get endBeforeStart;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @repeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatTitle;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every day} other{Every {n} days}}'**
  String everyDays(int n);

  /// No description provided for @everyWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every week} other{Every {n} weeks}}'**
  String everyWeeks(int n);

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every month} other{Every {n} months}}'**
  String everyMonths(int n);

  /// No description provided for @everyYears.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every year} other{Every {n} years}}'**
  String everyYears(int n);

  /// No description provided for @unitDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get unitDays;

  /// No description provided for @unitWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get unitWeeks;

  /// No description provided for @unitMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get unitMonths;

  /// No description provided for @unitYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get unitYears;

  /// No description provided for @repeatOnPosition.
  ///
  /// In en, this message translates to:
  /// **'{week, select, w1{Monthly on the first {name}} w2{Monthly on the second {name}} w3{Monthly on the third {name}} w4{Monthly on the fourth {name}} other{Monthly on the last {name}}}'**
  String repeatOnPosition(String week, String day, String name);

  /// No description provided for @endsNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get endsNever;

  /// No description provided for @endsOn.
  ///
  /// In en, this message translates to:
  /// **'On a date'**
  String get endsOn;

  /// No description provided for @endsAfter.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{After 1 time} other{After {n} times}}'**
  String endsAfter(int n);

  /// No description provided for @untilDate.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String untilDate(String date);

  /// No description provided for @timesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 time} other{{n} times}}'**
  String timesCount(int n);

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @changeSeriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Change repeating event'**
  String get changeSeriesTitle;

  /// No description provided for @deleteSeriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete repeating event'**
  String get deleteSeriesTitle;

  /// No description provided for @scopeOne.
  ///
  /// In en, this message translates to:
  /// **'Only this one'**
  String get scopeOne;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @everyYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get everyYear;

  /// No description provided for @reminderCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get reminderCustom;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get editReminder;

  /// No description provided for @reminderAmount.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get reminderAmount;

  /// No description provided for @unitMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get unitMinutes;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get unitHours;

  /// No description provided for @remindHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min before'**
  String remindHoursMinutes(int hours, int minutes);

  /// No description provided for @channelEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get channelEvents;

  /// No description provided for @channelTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get channelTasks;

  /// No description provided for @notificationsMissing.
  ///
  /// In en, this message translates to:
  /// **'Notifications not arriving?'**
  String get notificationsMissing;

  /// No description provided for @notificationsMissingHint.
  ///
  /// In en, this message translates to:
  /// **'In the system settings, allow notifications and lift the battery restrictions'**
  String get notificationsMissingHint;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @sendNotifications.
  ///
  /// In en, this message translates to:
  /// **'Send notifications'**
  String get sendNotifications;

  /// No description provided for @notificationTypes.
  ///
  /// In en, this message translates to:
  /// **'Notification types'**
  String get notificationTypes;

  /// No description provided for @noNotificationTypes.
  ///
  /// In en, this message translates to:
  /// **'All switched off'**
  String get noNotificationTypes;

  /// No description provided for @kindAnniversaries.
  ///
  /// In en, this message translates to:
  /// **'Anniversaries'**
  String get kindAnniversaries;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryName;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get noCategories;

  /// No description provided for @colorNumber.
  ///
  /// In en, this message translates to:
  /// **'Color {n}'**
  String colorNumber(int n);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} event will be left without a category} other{{count} events will be left without a category}}'**
  String deleteCategoryMessage(int count);

  /// No description provided for @calendarSettings.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarSettings;

  /// No description provided for @firstDayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'First day of the week'**
  String get firstDayOfWeek;

  /// No description provided for @firstDayAuto.
  ///
  /// In en, this message translates to:
  /// **'From the language'**
  String get firstDayAuto;

  /// No description provided for @defaultReminderTimed.
  ///
  /// In en, this message translates to:
  /// **'Reminder: events with a time'**
  String get defaultReminderTimed;

  /// No description provided for @defaultReminderAllDay.
  ///
  /// In en, this message translates to:
  /// **'Reminder: all-day and anniversaries'**
  String get defaultReminderAllDay;

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get noReminder;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get searchHint;

  /// No description provided for @searchStart.
  ///
  /// In en, this message translates to:
  /// **'Find an event by its title'**
  String get searchStart;

  /// No description provided for @searchNothing.
  ///
  /// In en, this message translates to:
  /// **'No events with this title'**
  String get searchNothing;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get exportBackup;

  /// No description provided for @exportBackupHint.
  ///
  /// In en, this message translates to:
  /// **'A file with all events, tasks and categories'**
  String get exportBackupHint;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get importBackup;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace everything?'**
  String get restoreTitle;

  /// No description provided for @restoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Everything in Daili now will be replaced with what the file holds.'**
  String get restoreMessage;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get restoreAction;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restored from the backup'**
  String get restoreDone;

  /// No description provided for @restoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a Daili backup'**
  String get restoreInvalid;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get backupFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
