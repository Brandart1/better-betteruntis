import 'package:better_betteruntis/core/absence_details.dart';
import 'package:better_betteruntis/data/db/database.dart';
import 'package:better_betteruntis/data/master_data_store.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/schemas.dart';

void main() {
  test('a v1 database upgrades to the current version without losing data', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final s in v1Schema) {
            raw.execute(s);
          }
          raw.execute(
            "INSERT INTO accounts (id, position, school_id, school_login_name, "
            "school_display_name, school_address, school_host, username, "
            "anonymous, display_name, element_type, element_id) VALUES "
            "('acc1', 0, 42, 'demo-school', 'Demo', '', 'demo.webuntis.com', "
            "'max', 0, 'Max Muster', 'STUDENT', 7)",
          );
          raw.execute(
            "INSERT INTO cached_weeks VALUES "
            "('acc1', 'STUDENT', 7, '2026-11-09', '[]', 1)",
          );
          raw.execute(
            "INSERT INTO app_state VALUES ('activeAccountId', 'acc1')",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);

    final accounts = await db.select(db.accounts).get();
    expect(accounts.single.displayName, 'Max Muster');
    expect(await db.select(db.cachedWeeks).get(), hasLength(1));
    expect((await db.select(db.appState).getSingle()).value, 'acc1');

    // New tables exist and work.
    await db
        .into(db.infoCache)
        .insert(
          InfoCacheCompanion.insert(
            accountId: 'acc1',
            key: 'inbox',
            json: '[]',
            fetchedAt: 1,
          ),
        );
    await MasterDataStore(db)
        .upsertLookups('acc1', const AbsenceLookups(reasons: {1: 'Illness'}));
    expect(await db.select(db.infoCache).get(), hasLength(1));
    expect((await MasterDataStore(db).loadLookups('acc1')).reasons, {
      1: 'Illness',
    });
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, db.schemaVersion);
  });

  test('fresh database creates every table at the current version', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((r) => r.read<String>('name'))
        .get();
    expect(tables, containsAll(['info_cache', 'absence_lookup_entries']));
    await db
        .into(db.infoCache)
        .insert(
          InfoCacheCompanion.insert(
            accountId: 'x',
            key: 'k',
            json: '{}',
            fetchedAt: 0,
          ),
          mode: InsertMode.insertOrReplace,
        );
  });
}
