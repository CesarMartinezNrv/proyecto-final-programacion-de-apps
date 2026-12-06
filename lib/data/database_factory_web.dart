import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'app_database.dart';

Future<AppDatabase> openAppDatabase() async {
  final database = AppDatabase(databaseFactoryFfiWeb);
  await database.connection;
  return database;
}
