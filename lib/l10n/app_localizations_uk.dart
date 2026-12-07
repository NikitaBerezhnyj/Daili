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
}
