// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get navHome => 'Головна';

  @override
  String get navMonth => 'Місяць';

  @override
  String get navDay => 'День';

  @override
  String get add => 'Додати';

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
  String showMore(int count) {
    return 'Ще $count';
  }

  @override
  String get showLess => 'Згорнути';

  @override
  String get today => 'Сьогодні';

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
  String get repeatCustom => 'Свій повтор…';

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
  String get scopeTitle => 'Змінити повторювану подію';

  @override
  String get scopeThis => 'Тільки цю';

  @override
  String get scopeFollowing => 'Це й наступні';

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

  @override
  String get categoryPersonal => 'Особисте';

  @override
  String get categoryWork => 'Робота';

  @override
  String get categoryBirthdays => 'Дні народження';

  @override
  String get categoryHolidays => 'Свята';

  @override
  String get delete => 'Видалити';

  @override
  String get deleteEventTitle => 'Видалити подію?';

  @override
  String get deleteTaskTitle => 'Видалити завдання?';

  @override
  String get discardTitle => 'Відкинути зміни?';

  @override
  String get discard => 'Відкинути';

  @override
  String get endBeforeStart => 'Кінець раніше за початок';

  @override
  String get editTask => 'Редагувати завдання';

  @override
  String get repeatTitle => 'Повтор';

  @override
  String get done => 'Готово';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Кожні $n дня',
      many: 'Кожні $n днів',
      few: 'Кожні $n дні',
      one: 'Кожен $n день',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Кожні $n тижня',
      many: 'Кожні $n тижнів',
      few: 'Кожні $n тижні',
      one: 'Кожен $n тиждень',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Кожні $n місяця',
      many: 'Кожні $n місяців',
      few: 'Кожні $n місяці',
      one: 'Кожен $n місяць',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Кожні $n року',
      many: 'Кожні $n років',
      few: 'Кожні $n роки',
      one: 'Кожен $n рік',
    );
    return '$_temp0';
  }

  @override
  String get unitDays => 'Дні';

  @override
  String get unitWeeks => 'Тижні';

  @override
  String get unitMonths => 'Місяці';

  @override
  String get unitYears => 'Роки';

  @override
  String repeatOnPosition(String week, String day, String name) {
    String _temp0 = intl.Intl.selectLogic(week, {
      'w1': 'Щомісяця, перша $name',
      'w2': 'Щомісяця, друга $name',
      'w3': 'Щомісяця, третя $name',
      'w4': 'Щомісяця, четверта $name',
      'other': 'Щомісяця, остання $name',
    });
    String _temp1 = intl.Intl.selectLogic(week, {
      'w1': 'Щомісяця, перша $name',
      'w2': 'Щомісяця, друга $name',
      'w3': 'Щомісяця, третя $name',
      'w4': 'Щомісяця, четверта $name',
      'other': 'Щомісяця, остання $name',
    });
    String _temp2 = intl.Intl.selectLogic(week, {
      'w1': 'Щомісяця, перша $name',
      'w2': 'Щомісяця, друга $name',
      'w3': 'Щомісяця, третя $name',
      'w4': 'Щомісяця, четверта $name',
      'other': 'Щомісяця, остання $name',
    });
    String _temp3 = intl.Intl.selectLogic(week, {
      'w1': 'Щомісяця, перша $name',
      'w2': 'Щомісяця, друга $name',
      'w3': 'Щомісяця, третя $name',
      'w4': 'Щомісяця, четверта $name',
      'other': 'Щомісяця, остання $name',
    });
    String _temp4 = intl.Intl.selectLogic(week, {
      'w1': 'Щомісяця, перший $name',
      'w2': 'Щомісяця, другий $name',
      'w3': 'Щомісяця, третій $name',
      'w4': 'Щомісяця, четвертий $name',
      'other': 'Щомісяця, останній $name',
    });
    String _temp5 = intl.Intl.selectLogic(day, {
      'd3': '$_temp0',
      'd5': '$_temp1',
      'd6': '$_temp2',
      'd7': '$_temp3',
      'other': '$_temp4',
    });
    return '$_temp5';
  }

  @override
  String get endsNever => 'Ніколи';

  @override
  String get endsOn => 'У певну дату';

  @override
  String endsAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Після $n разу',
      many: 'Після $n разів',
      few: 'Після $n разів',
      one: 'Після $n разу',
    );
    return '$_temp0';
  }

  @override
  String untilDate(String date) {
    return 'до $date';
  }

  @override
  String timesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n раза',
      many: '$n разів',
      few: '$n рази',
      one: '$n раз',
    );
    return '$_temp0';
  }

  @override
  String get pickDate => 'Вибрати дату';

  @override
  String get less => 'Менше';

  @override
  String get more => 'Більше';

  @override
  String get changeSeriesTitle => 'Змінити повторювану подію';

  @override
  String get deleteSeriesTitle => 'Видалити повторювану подію';

  @override
  String get scopeOne => 'Тільки це';

  @override
  String get everyWeek => 'Щотижня';

  @override
  String get everyMonth => 'Щомісяця';

  @override
  String get everyYear => 'Щороку';

  @override
  String get reminderCustom => 'Своє…';

  @override
  String get editReminder => 'Нагадування';

  @override
  String get reminderAmount => 'Скільки';

  @override
  String get unitMinutes => 'Хвилини';

  @override
  String get unitHours => 'Години';

  @override
  String remindHoursMinutes(int hours, int minutes) {
    return 'За $hours год $minutes хв';
  }

  @override
  String get channelEvents => 'Події';

  @override
  String get channelTasks => 'Завдання';

  @override
  String get notificationsMissing => 'Сповіщення не приходять?';

  @override
  String get notificationsMissingHint =>
      'У системних налаштуваннях дозвольте сповіщення та зніміть обмеження батареї';

  @override
  String get notifications => 'Сповіщення';

  @override
  String get sendNotifications => 'Надсилати сповіщення';

  @override
  String get notificationTypes => 'Типи сповіщень';

  @override
  String get noNotificationTypes => 'Усі вимкнені';

  @override
  String get kindAnniversaries => 'Річниці';

  @override
  String get categories => 'Категорії';

  @override
  String get newCategory => 'Нова категорія';

  @override
  String get editCategory => 'Редагувати категорію';

  @override
  String get categoryName => 'Назва';

  @override
  String get addCategory => 'Додати категорію';

  @override
  String get noCategories => 'Категорій ще немає';

  @override
  String colorNumber(int n) {
    return 'Колір $n';
  }

  @override
  String get deleteCategoryTitle => 'Видалити категорію?';

  @override
  String deleteCategoryMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count події залишаться без категорії',
      many: '$count подій залишаться без категорії',
      few: '$count події залишаться без категорії',
      one: '$count подія залишиться без категорії',
    );
    return '$_temp0';
  }

  @override
  String get calendarSettings => 'Календар';

  @override
  String get firstDayOfWeek => 'Перший день тижня';

  @override
  String get firstDayAuto => 'Як у мові застосунку';

  @override
  String get defaultReminderTimed => 'Нагадування для нових подій';

  @override
  String get defaultReminderAllDay => 'Для подій на весь день і річниць';

  @override
  String get noReminder => 'Без нагадування';

  @override
  String get search => 'Пошук';

  @override
  String get searchHint => 'Назва події';

  @override
  String get searchStart => 'Знайдіть подію за назвою';

  @override
  String get searchNothing => 'Подій з такою назвою немає';

  @override
  String get data => 'Дані';

  @override
  String get exportBackup => 'Зберегти резервну копію';

  @override
  String get exportBackupHint =>
      'Файл з усіма подіями, завданнями й категоріями';

  @override
  String get importBackup => 'Відновити з копії';

  @override
  String get restoreTitle => 'Замінити все?';

  @override
  String get restoreMessage =>
      'Усе, що зараз є в Daili, буде замінено вмістом файлу.';

  @override
  String get restoreAction => 'Вибрати файл';

  @override
  String get restoreDone => 'Відновлено з копії';

  @override
  String get restoreInvalid => 'Це не резервна копія Daili';

  @override
  String get backupFailed => 'Не вдалося. Спробуйте ще раз.';
}
