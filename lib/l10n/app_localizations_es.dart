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
  String get search => 'Buscar';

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
  String reminderBefore(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Te aviso $days días antes a las $time',
      one: 'Te aviso $days día antes a las $time',
      zero: 'Te aviso ese día a las $time',
    );
    return '$_temp0';
  }

  @override
  String showAll(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String get showLess => 'Ver menos';

  @override
  String get today => 'Hoy';

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '$count evento',
      zero: 'sin eventos',
    );
    return '$_temp0';
  }

  @override
  String tasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '$count tarea',
      zero: 'sin tareas',
    );
    return '$_temp0';
  }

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
  String get addFirstDate => 'Añadir una fecha';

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
  String get repeatCustom => 'Personalizado…';

  @override
  String get repeatCustomSoon =>
      'Las repeticiones personalizadas llegarán pronto';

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
  String get demoNotSaved => 'Es una demo: todavía no se guarda nada';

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
}
