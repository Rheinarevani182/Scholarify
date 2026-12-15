// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');
  await session.restore();
  runApp(const ScholarifyApp());
}

class ScholarifyApp extends StatelessWidget {
  const ScholarifyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Scholarify',
        theme: scholarTheme(),
        home: const HomeShell(),
      );
}
