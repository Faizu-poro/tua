import 'dart:io';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

part 'database.g.dart';

class JournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get moodId => text()();
  TextColumn get bodyText => text().withDefault(const Constant(''))();
  TextColumn get oneLineWin => text().withDefault(const Constant(''))();
  TextColumn get tagsCsv => text().withDefault(const Constant(''))();
  TextColumn get buddyReply => text().nullable()();
}

class CycleLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get logDate => dateTime()();
  BoolColumn get isPeriodStart => boolean().withDefault(const Constant(false))();
  TextColumn get flowLevel => text().withDefault(const Constant('none'))();
  IntColumn get painLevel => integer().withDefault(const Constant(0))();
  TextColumn get symptomsCsv => text().withDefault(const Constant(''))();
}

class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [JournalEntries, CycleLogs, AppPreferences])
class TuaDatabase extends _$TuaDatabase {
  TuaDatabase(super.e);

  @override
  int get schemaVersion => 1;

  static Future<TuaDatabase> openEncrypted() async {
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'tua_vault.db'));
    final key = await _getOrCreateDbKey();

    final executor = NativeDatabase.createInBackground(
      file,
      setup: (db) {
        db.execute("PRAGMA key = '$key';");
      },
    );
    return TuaDatabase(executor);
  }

  static Future<String> _getOrCreateDbKey() async {
    const storage = FlutterSecureStorage();
    const keyName = 'tua_sqlcipher_key_v1';
    final existing = await storage.read(key: keyName);
    if (existing != null && existing.isNotEmpty) return existing;

    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await storage.write(key: keyName, value: hex);
    return hex;
  }
}
