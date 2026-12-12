// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navMonth => 'Mois';

  @override
  String get navDay => 'Jour';

  @override
  String get search => 'Rechercher';

  @override
  String get add => 'Ajouter';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String daysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '$count an',
    );
    return '$_temp0';
  }

  @override
  String turns(String years) {
    return 'Fête ses $years';
  }

  @override
  String reminderBefore(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Rappel $days jours avant à $time',
      one: 'Rappel $days jour avant à $time',
      zero: 'Rappel le jour même à $time',
    );
    return '$_temp0';
  }

  @override
  String showAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get showLess => 'Réduire';

  @override
  String get today => 'Aujourd’hui';

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '$count événement',
      zero: 'aucun événement',
    );
    return '$_temp0';
  }

  @override
  String tasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '$count tâche',
      zero: 'aucune tâche',
    );
    return '$_temp0';
  }

  @override
  String get dayPlan => 'Plan du jour';

  @override
  String get overdue => 'Restées à faire';

  @override
  String get freeDay => 'Rien de prévu aujourd’hui';

  @override
  String get emptyTitle => 'Tes dates importantes apparaîtront ici';

  @override
  String get emptyBody =>
      'Ajoute un anniversaire ou une échéance, et Daili te préviendra à l’avance.';

  @override
  String get addFirstDate => 'Ajouter une date';

  @override
  String get tomorrow => 'Demain';

  @override
  String get tomorrowShort => 'demain';

  @override
  String get todayShort => 'aujourd’hui';

  @override
  String get newEvent => 'Nouvel événement';

  @override
  String get newAnniversary => 'Nouvel anniversaire';

  @override
  String get editEvent => 'Modifier l’événement';

  @override
  String get newTask => 'Nouvelle tâche';

  @override
  String get kindEvent => 'Événement';

  @override
  String get kindAnniversary => 'Anniversaire';

  @override
  String get kindTask => 'Tâche';

  @override
  String get kindEventHint => 'Une réunion, un rendez-vous, un voyage';

  @override
  String get kindAnniversaryHint =>
      'Un anniversaire ou une date qui compte les années';

  @override
  String get kindTaskHint => 'Quelque chose à faire un jour donné';

  @override
  String get save => 'Enregistrer';

  @override
  String get titleHint => 'Titre';

  @override
  String get taskHint => 'Qu’y a-t-il à faire ?';

  @override
  String get allDay => 'Toute la journée';

  @override
  String get starts => 'Début';

  @override
  String get ends => 'Fin';

  @override
  String get date => 'Date';

  @override
  String get yearKnown => 'Je connais l’année';

  @override
  String willTurn(String years) {
    return 'Cette fois : $years';
  }

  @override
  String get repeatNone => 'Ne se répète pas';

  @override
  String get repeatDaily => 'Chaque jour';

  @override
  String repeatWeekly(String weekday) {
    return 'Chaque semaine ($weekday)';
  }

  @override
  String repeatMonthly(int day) {
    return 'Chaque mois, le $day';
  }

  @override
  String repeatYearly(String date) {
    return 'Chaque année, le $date';
  }

  @override
  String get repeatCustom => 'Personnalisé…';

  @override
  String get repeatCustomSoon =>
      'Les répétitions personnalisées arrivent bientôt';

  @override
  String get reminders => 'Rappels';

  @override
  String get addReminder => 'Ajouter un rappel';

  @override
  String get removeReminder => 'Retirer le rappel';

  @override
  String get remindAtStart => 'Au début';

  @override
  String remindMinutes(int count) {
    return '$count min avant';
  }

  @override
  String remindHours(int count) {
    return '$count h avant';
  }

  @override
  String remindDayOf(String time) {
    return 'Le jour même à $time';
  }

  @override
  String remindDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours avant à $time',
      one: '$days jour avant à $time',
    );
    return '$_temp0';
  }

  @override
  String get category => 'Catégorie';

  @override
  String get noCategory => 'Sans catégorie';

  @override
  String get track => 'Afficher dans À venir';

  @override
  String get trackHint => 'Compte à rebours sur l’accueil';

  @override
  String get place => 'Lieu';

  @override
  String get notes => 'Notes';

  @override
  String get demoNotSaved => 'Ceci est une démo : rien n’est encore enregistré';

  @override
  String get scopeTitle => 'Modifier un événement répété';

  @override
  String get scopeThis => 'Celui-ci';

  @override
  String get scopeFollowing => 'Celui-ci et les suivants';

  @override
  String get scopeAll => 'Tous';

  @override
  String get openDay => 'Ouvrir le jour';

  @override
  String get nothingPlanned => 'Rien de prévu';

  @override
  String get schedule => 'Horaire';

  @override
  String get addTask => 'Ajouter une tâche';

  @override
  String get addTime => 'Ajouter une heure';

  @override
  String get removeTime => 'Retirer l’heure';

  @override
  String get remind => 'Me rappeler';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String tripDay(int n, int total) {
    return 'Jour $n sur $total';
  }
}
