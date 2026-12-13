// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navMonth => 'Mes';

  @override
  String get navDay => 'Día';

  @override
  String get add => 'Añadir';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'En $count día',
    );
    return '$_temp0';
  }

  @override
  String daysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '$count año',
    );
    return '$_temp0';
  }

  @override
  String turns(String years) {
    return 'Cumple $years';
  }

  @override
  String showMore(int count) {
    return '$count más';
  }

  @override
  String get showLess => 'Ver menos';

  @override
  String get today => 'Hoy';

  @override
  String get dayPlan => 'Plan del día';

  @override
  String get overdue => 'Pendiente de antes';

  @override
  String get freeDay => 'No hay nada planeado para hoy';

  @override
  String get emptyTitle => 'Aquí verás tus fechas importantes';

  @override
  String get emptyBody =>
      'Añade un cumpleaños, un aniversario o una fecha límite y Daili te avisará con antelación.';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get tomorrowShort => 'mañana';

  @override
  String get todayShort => 'hoy';

  @override
  String get newEvent => 'Nuevo evento';

  @override
  String get newAnniversary => 'Nuevo aniversario';

  @override
  String get editEvent => 'Editar evento';

  @override
  String get newTask => 'Nueva tarea';

  @override
  String get kindEvent => 'Evento';

  @override
  String get kindAnniversary => 'Aniversario';

  @override
  String get kindTask => 'Tarea';

  @override
  String get kindEventHint => 'Una reunión, una cita, un viaje';

  @override
  String get kindAnniversaryHint =>
      'Un cumpleaños u otra fecha que cuenta años';

  @override
  String get kindTaskHint => 'Algo que hacer un día concreto';

  @override
  String get save => 'Guardar';

  @override
  String get titleHint => 'Título';

  @override
  String get taskHint => '¿Qué hay que hacer?';

  @override
  String get allDay => 'Todo el día';

  @override
  String get starts => 'Empieza';

  @override
  String get ends => 'Termina';

  @override
  String get date => 'Fecha';

  @override
  String get yearKnown => 'Sé el año';

  @override
  String willTurn(String years) {
    return 'Esta vez cumple $years';
  }

  @override
  String get repeatNone => 'No se repite';

  @override
  String get repeatDaily => 'Cada día';

  @override
  String repeatWeekly(String weekday) {
    return 'Cada semana ($weekday)';
  }

  @override
  String repeatMonthly(int day) {
    return 'Cada mes, el día $day';
  }

  @override
  String repeatYearly(String date) {
    return 'Cada año, el $date';
  }

  @override
  String get repeatCustom => 'Personalizada…';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get addReminder => 'Añadir recordatorio';

  @override
  String get removeReminder => 'Quitar recordatorio';

  @override
  String get remindAtStart => 'Al empezar';

  @override
  String remindMinutes(int count) {
    return '$count min antes';
  }

  @override
  String remindHours(int count) {
    return '$count h antes';
  }

  @override
  String remindDayOf(String time) {
    return 'El mismo día a las $time';
  }

  @override
  String remindDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días antes a las $time',
      one: '$days día antes a las $time',
    );
    return '$_temp0';
  }

  @override
  String get category => 'Categoría';

  @override
  String get noCategory => 'Sin categoría';

  @override
  String get track => 'Mostrar en Próximas';

  @override
  String get trackHint => 'Cuenta atrás de días en el inicio';

  @override
  String get place => 'Lugar';

  @override
  String get notes => 'Notas';

  @override
  String get scopeTitle => 'Cambiar un evento repetido';

  @override
  String get scopeThis => 'Solo este';

  @override
  String get scopeFollowing => 'Este y los siguientes';

  @override
  String get scopeAll => 'Todos';

  @override
  String get openDay => 'Abrir el día';

  @override
  String get nothingPlanned => 'Nada planeado';

  @override
  String get schedule => 'Horario';

  @override
  String get addTask => 'Añadir tarea';

  @override
  String get addTime => 'Añadir hora';

  @override
  String get removeTime => 'Quitar hora';

  @override
  String get remind => 'Recordar';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String tripDay(int n, int total) {
    return 'Día $n de $total';
  }

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryWork => 'Trabajo';

  @override
  String get categoryBirthdays => 'Cumpleaños';

  @override
  String get categoryHolidays => 'Festivos';

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteEventTitle => '¿Eliminar este evento?';

  @override
  String get deleteTaskTitle => '¿Eliminar esta tarea?';

  @override
  String get discardTitle => '¿Descartar los cambios?';

  @override
  String get discard => 'Descartar';

  @override
  String get endBeforeStart => 'El fin es anterior al inicio';

  @override
  String get editTask => 'Editar tarea';

  @override
  String get repeatTitle => 'Repetición';

  @override
  String get done => 'Listo';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n semanas',
      one: 'Cada semana',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n meses',
      one: 'Cada mes',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n años',
      one: 'Cada año',
    );
    return '$_temp0';
  }

  @override
  String get unitDays => 'Días';

  @override
  String get unitWeeks => 'Semanas';

  @override
  String get unitMonths => 'Meses';

  @override
  String get unitYears => 'Años';

  @override
  String repeatOnPosition(String week, String day, String name) {
    String _temp0 = intl.Intl.selectLogic(week, {
      'w1': 'Cada mes, el primer $name',
      'w2': 'Cada mes, el segundo $name',
      'w3': 'Cada mes, el tercer $name',
      'w4': 'Cada mes, el cuarto $name',
      'other': 'Cada mes, el último $name',
    });
    return '$_temp0';
  }

  @override
  String get endsNever => 'Nunca';

  @override
  String get endsOn => 'En una fecha';

  @override
  String endsAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Después de $n veces',
      one: 'Después de 1 vez',
    );
    return '$_temp0';
  }

  @override
  String untilDate(String date) {
    return 'hasta el $date';
  }

  @override
  String timesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n veces',
      one: '1 vez',
    );
    return '$_temp0';
  }

  @override
  String get pickDate => 'Elegir fecha';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get changeSeriesTitle => 'Cambiar evento periódico';

  @override
  String get deleteSeriesTitle => 'Eliminar evento periódico';

  @override
  String get scopeOne => 'Solo este';

  @override
  String get everyWeek => 'Cada semana';

  @override
  String get everyMonth => 'Cada mes';

  @override
  String get everyYear => 'Cada año';

  @override
  String get reminderCustom => 'Personalizado…';

  @override
  String get editReminder => 'Recordatorio';

  @override
  String get reminderAmount => 'Cuánto';

  @override
  String get unitMinutes => 'Minutos';

  @override
  String get unitHours => 'Horas';

  @override
  String remindHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min antes';
  }

  @override
  String get channelEvents => 'Eventos';

  @override
  String get channelTasks => 'Tareas';

  @override
  String get notificationsMissing => '¿No llegan las notificaciones?';

  @override
  String get notificationsMissingHint =>
      'En los ajustes del sistema, permite las notificaciones y quita las restricciones de batería';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get sendNotifications => 'Enviar notificaciones';

  @override
  String get notificationTypes => 'Tipos de notificaciones';

  @override
  String get noNotificationTypes => 'Todas desactivadas';

  @override
  String get kindAnniversaries => 'Aniversarios';

  @override
  String get categories => 'Categorías';

  @override
  String get newCategory => 'Nueva categoría';

  @override
  String get editCategory => 'Editar categoría';

  @override
  String get categoryName => 'Nombre';

  @override
  String get addCategory => 'Añadir categoría';

  @override
  String get noCategories => 'Aún no hay categorías';

  @override
  String colorNumber(int n) {
    return 'Color $n';
  }

  @override
  String get deleteCategoryTitle => '¿Eliminar la categoría?';

  @override
  String deleteCategoryMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos quedarán sin categoría',
      one: '$count evento quedará sin categoría',
    );
    return '$_temp0';
  }

  @override
  String get calendarSettings => 'Calendario';

  @override
  String get firstDayOfWeek => 'Primer día de la semana';

  @override
  String get firstDayAuto => 'Según el idioma';

  @override
  String get defaultReminderTimed => 'Recordatorio para eventos nuevos';

  @override
  String get defaultReminderAllDay =>
      'Para eventos de todo el día y aniversarios';

  @override
  String get noReminder => 'Sin recordatorio';

  @override
  String get search => 'Buscar';

  @override
  String get searchHint => 'Título del evento';

  @override
  String get searchStart => 'Busca un evento por su título';

  @override
  String get searchNothing => 'No hay eventos con este título';

  @override
  String get data => 'Datos';

  @override
  String get exportBackup => 'Guardar una copia de seguridad';

  @override
  String get exportBackupHint =>
      'Un archivo con todos los eventos, tareas y categorías';

  @override
  String get importBackup => 'Restaurar desde una copia';

  @override
  String get restoreTitle => '¿Reemplazar todo?';

  @override
  String get restoreMessage =>
      'Todo lo que hay en Daili se reemplazará por el contenido del archivo.';

  @override
  String get restoreAction => 'Elegir un archivo';

  @override
  String get restoreDone => 'Restaurado desde la copia';

  @override
  String get restoreInvalid => 'Este archivo no es una copia de Daili';

  @override
  String get backupFailed => 'No funcionó. Inténtalo de nuevo.';
}
