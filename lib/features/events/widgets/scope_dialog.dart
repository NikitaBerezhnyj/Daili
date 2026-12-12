import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/series_change.dart';

/// How much of a series an action applies to; null when cancelled.
Future<SeriesScope?> askSeriesScope(
  BuildContext context, {
  required String title,
  required bool allowOne,
}) {
  final l = AppLocalizations.of(context);
  return showDialog<SeriesScope>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final (scope, label) in [
          if (allowOne) (SeriesScope.one, l.scopeOne),
          (SeriesScope.following, l.scopeFollowing),
          (SeriesScope.all, l.scopeAll),
        ])
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(
              horizontal: KoloSpace.lg,
              vertical: KoloSpace.md,
            ),
            onPressed: () => Navigator.pop(context, scope),
            child: Text(label),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: KoloSpace.md),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(KoloLocalizations.of(context).cancel),
            ),
          ),
        ),
      ],
    ),
  );
}
