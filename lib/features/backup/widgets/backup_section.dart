import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/providers/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/backup_repository.dart';

class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repository = BackupRepository(ref.watch(databaseProvider));

    return KoloSection(
      title: l.data,
      children: [
        ListTile(
          title: Text(l.exportBackup),
          subtitle: Text(l.exportBackupHint),
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await dailiBackup.share(await repository.export());
            } catch (_) {
              messenger.showSnackBar(SnackBar(content: Text(l.backupFailed)));
            }
          },
        ),
        ListTile(
          title: Text(l.importBackup),
          onTap: () => _restore(context, repository),
        ),
      ],
    );
  }

  Future<void> _restore(
    BuildContext context,
    BackupRepository repository,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));

    final confirmed = await showKoloConfirm(
      context,
      title: l.restoreTitle,
      message: l.restoreMessage,
      confirmLabel: l.restoreAction,
      destructive: true,
    );
    if (!confirmed) return;

    try {
      final data = await dailiBackup.pick();
      if (data == null) return;
      await repository.restore(data);
      say(l.restoreDone);
    } on FormatException {
      say(l.restoreInvalid);
    } catch (_) {
      say(l.backupFailed);
    }
  }
}
