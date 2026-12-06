import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

Future<AppDatabase> openAppDatabase() async {
  final database = AppDatabase(
    databaseFactory,
    path: '${await getDatabasesPath()}/airelibre.db',
  );
  await database.connection;
  return database;
}
