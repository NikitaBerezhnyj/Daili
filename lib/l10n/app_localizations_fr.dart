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
  String showMore(int count) {
    return '$count de plus';
  }

  @override
  String get showLess => 'Réduire';

  @override
  String get today => 'Aujourd’hui';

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
  String get repeatCustom => 'Personnalisée…';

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

  @override
  String get categoryPersonal => 'Personnel';

  @override
  String get categoryWork => 'Travail';

  @override
  String get categoryBirthdays => 'Anniversaires';

  @override
  String get categoryHolidays => 'Fêtes';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteEventTitle => 'Supprimer cet événement ?';

  @override
  String get deleteTaskTitle => 'Supprimer cette tâche ?';

  @override
  String get discardTitle => 'Abandonner les modifications ?';

  @override
  String get discard => 'Abandonner';

  @override
  String get endBeforeStart => 'La fin précède le début';

  @override
  String get editTask => 'Modifier la tâche';

  @override
  String get repeatTitle => 'Répétition';

  @override
  String get done => 'OK';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tous les $n jours',
      one: 'Chaque jour',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Toutes les $n semaines',
      one: 'Chaque semaine',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tous les $n mois',
      one: 'Chaque mois',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tous les $n ans',
      one: 'Chaque année',
    );
    return '$_temp0';
  }

  @override
  String get unitDays => 'Jours';

  @override
  String get unitWeeks => 'Semaines';

  @override
  String get unitMonths => 'Mois';

  @override
  String get unitYears => 'Ans';

  @override
  String repeatOnPosition(String week, String day, String name) {
    String _temp0 = intl.Intl.selectLogic(week, {
      'w1': 'Chaque mois, le premier $name',
      'w2': 'Chaque mois, le deuxième $name',
      'w3': 'Chaque mois, le troisième $name',
      'w4': 'Chaque mois, le quatrième $name',
      'other': 'Chaque mois, le dernier $name',
    });
    return '$_temp0';
  }

  @override
  String get endsNever => 'Jamais';

  @override
  String get endsOn => 'À une date';

  @override
  String endsAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Après $n fois',
      one: 'Après 1 fois',
    );
    return '$_temp0';
  }

  @override
  String untilDate(String date) {
    return 'jusqu\'au $date';
  }

  @override
  String timesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fois',
      one: '1 fois',
    );
    return '$_temp0';
  }

  @override
  String get pickDate => 'Choisir la date';

  @override
  String get less => 'Moins';

  @override
  String get more => 'Plus';

  @override
  String get changeSeriesTitle => 'Modifier l\'événement répété';

  @override
  String get deleteSeriesTitle => 'Supprimer l\'événement répété';

  @override
  String get scopeOne => 'Celui-ci seulement';

  @override
  String get everyWeek => 'Chaque semaine';

  @override
  String get everyMonth => 'Chaque mois';

  @override
  String get everyYear => 'Chaque année';

  @override
  String get reminderCustom => 'Personnalisé…';

  @override
  String get editReminder => 'Rappel';

  @override
  String get reminderAmount => 'Combien';

  @override
  String get unitMinutes => 'Minutes';

  @override
  String get unitHours => 'Heures';

  @override
  String remindHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min avant';
  }

  @override
  String get channelEvents => 'Événements';

  @override
  String get channelTasks => 'Tâches';

  @override
  String get notificationsMissing => 'Les notifications n’arrivent pas ?';

  @override
  String get notificationsMissingHint =>
      'Dans les paramètres système, autorisez les notifications et levez les restrictions de batterie';

  @override
  String get notifications => 'Notifications';

  @override
  String get sendNotifications => 'Envoyer des notifications';

  @override
  String get notificationTypes => 'Types de notifications';

  @override
  String get noNotificationTypes => 'Toutes désactivées';

  @override
  String get kindAnniversaries => 'Anniversaires';

  @override
  String get categories => 'Catégories';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get categoryName => 'Nom';

  @override
  String get addCategory => 'Ajouter une catégorie';

  @override
  String get noCategories => 'Pas encore de catégories';

  @override
  String colorNumber(int n) {
    return 'Couleur $n';
  }

  @override
  String get deleteCategoryTitle => 'Supprimer la catégorie ?';

  @override
  String deleteCategoryMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements resteront sans catégorie',
      one: '$count événement restera sans catégorie',
    );
    return '$_temp0';
  }

  @override
  String get calendarSettings => 'Calendrier';

  @override
  String get firstDayOfWeek => 'Premier jour de la semaine';

  @override
  String get firstDayAuto => 'Selon la langue';

  @override
  String get defaultReminderTimed => 'Pour les événements à heure fixe';

  @override
  String get defaultReminderAllDay =>
      'Pour les journées entières et anniversaires';

  @override
  String get noReminder => 'Aucun rappel';

  @override
  String get search => 'Rechercher';

  @override
  String get searchHint => 'Titre de l\'événement';

  @override
  String get searchStart => 'Trouvez un événement par son titre';

  @override
  String get searchNothing => 'Aucun événement avec ce titre';

  @override
  String get data => 'Données';

  @override
  String get exportBackup => 'Enregistrer une sauvegarde';

  @override
  String get exportBackupHint =>
      'Un fichier avec tous les événements, tâches et catégories';

  @override
  String get importBackup => 'Restaurer depuis une sauvegarde';

  @override
  String get restoreTitle => 'Tout remplacer ?';

  @override
  String get restoreMessage =>
      'Tout le contenu actuel de Daili sera remplacé par celui du fichier.';

  @override
  String get restoreAction => 'Choisir un fichier';

  @override
  String get restoreDone => 'Restauré depuis la sauvegarde';

  @override
  String get restoreInvalid => 'Ce fichier n\'est pas une sauvegarde Daili';

  @override
  String get backupFailed => 'Échec. Réessayez.';
}
