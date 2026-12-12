// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Daili';

  @override
  String get navHome => 'Головна';

  @override
  String get navMonth => 'Місяць';

  @override
  String get navDay => 'День';

  @override
  String get search => 'Пошук';

  @override
  String get settings => 'Налаштування';

  @override
  String get add => 'Додати';

  @override
  String get comingSoon => 'Скоро';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через $count дня',
      many: 'Через $count днів',
      few: 'Через $count дні',
      one: 'Через $count день',
    );
    return '$_temp0';
  }

  @override
  String daysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'днів',
      few: 'дні',
      one: 'день',
    );
    return '$_temp0';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count року',
      many: '$count років',
      few: '$count роки',
      one: '$count рік',
    );
    return '$_temp0';
  }

  @override
  String turns(String years) {
    return 'Виповнюється $years';
  }

  @override
  String reminderBefore(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Нагадаю за $days дня о $time',
      many: 'Нагадаю за $days днів о $time',
      few: 'Нагадаю за $days дні о $time',
      one: 'Нагадаю за $days день о $time',
      zero: 'Нагадаю в цей день о $time',
    );
    return '$_temp0';
  }

  @override
  String showAll(int count) {
    return 'Показати всі ($count)';
  }

  @override
  String get showLess => 'Згорнути';

  @override
  String get today => 'Сьогодні';

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count події',
      many: '$count подій',
      few: '$count події',
      one: '$count подія',
      zero: 'без подій',
    );
    return '$_temp0';
  }

  @override
  String tasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count завдання',
      many: '$count завдань',
      few: '$count завдання',
      one: '$count завдання',
      zero: 'без завдань',
    );
    return '$_temp0';
  }

  @override
  String get dayPlan => 'План дня';

  @override
  String get overdue => 'Не виконано раніше';

  @override
  String get freeDay => 'На сьогодні нічого не заплановано';

  @override
  String get emptyTitle => 'Тут з\'являться твої важливі дати';

  @override
  String get emptyBody =>
      'Додай день народження, річницю чи дедлайн — і Daili нагадає заздалегідь.';

  @override
  String get addFirstDate => 'Додати дату';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get tomorrowShort => 'завтра';

  @override
  String get todayShort => 'сьогодні';

  @override
  String get newEvent => 'Нова подія';

  @override
  String get newAnniversary => 'Нова річниця';

  @override
  String get editEvent => 'Редагувати подію';

  @override
  String get newTask => 'Нове завдання';

  @override
  String get kindEvent => 'Подія';

  @override
  String get kindAnniversary => 'Річниця';

  @override
  String get kindTask => 'Завдання';

  @override
  String get kindEventHint => 'Зустріч, візит, поїздка';

  @override
  String get kindAnniversaryHint =>
      'День народження чи інша дата з підрахунком років';

  @override
  String get kindTaskHint => 'Що зробити цього дня';

  @override
  String get save => 'Зберегти';

  @override
  String get titleHint => 'Назва';

  @override
  String get taskHint => 'Що треба зробити?';

  @override
  String get allDay => 'Весь день';

  @override
  String get starts => 'Початок';

  @override
  String get ends => 'Кінець';

  @override
  String get date => 'Дата';

  @override
  String get yearKnown => 'Знаю рік';

  @override
  String willTurn(String years) {
    return 'Цього разу виповниться $years';
  }

  @override
  String get repeatNone => 'Не повторюється';

  @override
  String get repeatDaily => 'Щодня';

  @override
  String repeatWeekly(String weekday) {
    return 'Щотижня ($weekday)';
  }

  @override
  String repeatMonthly(int day) {
    return 'Щомісяця, $day-го';
  }

  @override
  String repeatYearly(String date) {
    return 'Щороку, $date';
  }

  @override
  String get repeatCustom => 'Власне…';

  @override
  String get repeatCustomSoon => 'Власні повтори — скоро';

  @override
  String get reminders => 'Нагадування';

  @override
  String get addReminder => 'Додати нагадування';

  @override
  String get removeReminder => 'Прибрати нагадування';

  @override
  String get remindAtStart => 'У момент початку';

  @override
  String remindMinutes(int count) {
    return 'За $count хв';
  }

  @override
  String remindHours(int count) {
    return 'За $count год';
  }

  @override
  String remindDayOf(String time) {
    return 'У день події о $time';
  }

  @override
  String remindDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'За $days дня о $time',
      many: 'За $days днів о $time',
      few: 'За $days дні о $time',
      one: 'За $days день о $time',
    );
    return '$_temp0';
  }

  @override
  String get category => 'Категорія';

  @override
  String get noCategory => 'Без категорії';

  @override
  String get track => 'Показувати в «Найближче»';

  @override
  String get trackHint => 'Відлік днів на головній';

  @override
  String get place => 'Місце';

  @override
  String get notes => 'Нотатки';

  @override
  String get demoNotSaved => 'Це демо — поки нічого не зберігається';

  @override
  String get scopeTitle => 'Змінити повторювану подію';

  @override
  String get scopeThis => 'Тільки цю';

  @override
  String get scopeFollowing => 'Цю й наступні';

  @override
  String get scopeAll => 'Усі';

  @override
  String get openDay => 'Відкрити день';

  @override
  String get nothingPlanned => 'Нічого не заплановано';

  @override
  String get schedule => 'Розклад';

  @override
  String get addTask => 'Додати завдання';

  @override
  String get addTime => 'Додати час';

  @override
  String get removeTime => 'Прибрати час';

  @override
  String get remind => 'Нагадати';

  @override
  String get previousDay => 'Попередній день';

  @override
  String get nextDay => 'Наступний день';

  @override
  String tripDay(int n, int total) {
    return 'День $n з $total';
  }
}
