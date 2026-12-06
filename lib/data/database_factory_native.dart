import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

Future<AppDatabase> openAppDatabase() async => AppDatabase.open(
  databaseFactory,
  '${await getDatabasesPath()}/airelibre.db',
);
