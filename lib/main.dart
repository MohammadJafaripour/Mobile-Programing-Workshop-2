import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'task_list_page.dart';
import 'theme.dart';

void main() =>
    runApp(const RozmarreApp(showExamples: bool.fromEnvironment('DEMO_TASKS')));

class RozmarreApp extends StatelessWidget {
  const RozmarreApp({super.key, this.showExamples = false});

  final bool showExamples;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'روزمره',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: rozmarreTheme(),
      home: TaskListPage(showExamples: showExamples),
    );
  }
}
