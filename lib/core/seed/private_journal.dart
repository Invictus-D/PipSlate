import 'dart:convert';
import '../../features/data_io/services/data_io_service.dart';
import '../database/app_database.dart';

/// Optional local build input. Never commit the payload or attach it to CI.
abstract final class PrivateJournal {
  static const payload = String.fromEnvironment('PRIVATE_JOURNAL');
  static const enabled = payload != '';
  static const label = String.fromEnvironment('JOURNAL_TYPE');
  static const marker = 'local_preload_v1';

  static Future<void> install(AppDatabase db, String encoded) =>
      db.transaction(() async {
        final done = await (db.select(
          db.settings,
        )..where((s) => s.key.equals(marker))).getSingleOrNull();
        if (done != null) return;
        // Never merge bundled records into a populated installation.
        if ((await (db.select(db.accounts)..limit(1)).get()).isEmpty) {
          await DataIoService(db).restoreFromBackupBytes(
            bytes: base64Decode(encoded),
            fileName: 'journal.json',
          );
        }
        await db
            .into(db.settings)
            .insert(
              SettingsCompanion.insert(
                key: marker,
                value: '1',
                updatedAt: DateTime.now().toUtc(),
              ),
            );
      });
}
