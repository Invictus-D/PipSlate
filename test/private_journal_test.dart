import 'dart:convert';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_journal/core/database/app_database.dart';
import 'package:trading_journal/core/seed/private_journal.dart';
import 'package:trading_journal/features/cloud/services/supabase_sync_service.dart';

void main() {
  test('Bundled journal imports once and stays removed after a wipe', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final source = base64Encode(
      utf8.encode(
        jsonEncode({
          'schema_version': 1,
          'data': {
            'accounts': [
              {'id': 'fixture', 'name': 'Offline'},
            ],
            'trades': [
              {
                'id': 'entry',
                'symbol': 'ABC',
                'accountId': 'fixture',
                'entryPrice': 1,
                'quantity': 1,
              },
            ],
          },
        }),
      ),
    );
    await PrivateJournal.install(db, source);
    await PrivateJournal.install(db, source);
    expect((await db.select(db.accounts).getSingle()).name, 'Offline');
    expect((await db.select(db.trades).getSingle()).symbol, 'ABC');
    await SupabaseSyncService(db).wipeLocalDatabase();
    await PrivateJournal.install(db, source);
    expect(await db.select(db.accounts).get(), isEmpty);
    expect(await db.select(db.trades).get(), isEmpty);
  });
}
