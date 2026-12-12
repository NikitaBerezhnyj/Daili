import 'package:flutter/material.dart';

// Android scales font sizes non-linearly, so widths follow the factor applied to body text, not scale(width).
double scaled(BuildContext context, double width) =>
    width * MediaQuery.textScalerOf(context).scale(14) / 14;

// Events and tasks share one text keyline: time column + gap + category stripe + gap.
double timeWidth(BuildContext context) {
  final format = MaterialLocalizations.of(context).timeOfDayFormat(
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  // "10:00 AM" needs more room than "10:00".
  return scaled(context, hourFormat(of: format) == HourFormat.h ? 64 : 44);
}

double leadWidth(BuildContext context) => timeWidth(context) + 24;
