import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app_state.dart';
import 'shell/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // sqflite hanya Android/iOS/macOS; desktop lain lewat FFI (butuh libsqlite3).
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final state = MyAppState(await openCollectionDb());
  await state.load();
  runApp(MyApp(state: state));
}

class MyApp extends StatelessWidget {
  /// Null = state baru tanpa database (dipakai di widget test).
  final MyAppState? state;

  const MyApp({super.key, this.state});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => state ?? MyAppState(),
      child: MaterialApp(
        title: 'Sinelog',
        theme: ThemeData.dark(useMaterial3: true),
        home: const MyHomePage(),
      ),
    );
  }
}
