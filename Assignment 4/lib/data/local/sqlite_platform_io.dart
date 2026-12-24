import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

bool _ffiReady = false;

void initSqlitePlatform({bool forceFfi = false}) {
  if (_ffiReady) return;
  if (forceFfi || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    _ffiReady = true;
  }
}

bool get isDesktopPlatform =>
    Platform.isWindows || Platform.isLinux || Platform.isMacOS;
