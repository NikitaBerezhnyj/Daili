import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

String dayLabel(BuildContext context, DateTime date) =>
    DateFormat('EEE, d MMMM', localeTag(context)).format(date);

String timeLabel(BuildContext context, TimeOfDay time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      time,
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

String capitalized(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
