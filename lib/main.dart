import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/data/app_repository.dart';
import 'app/state/app_controller.dart';
import 'app/state/app_scope.dart';
import 'app/ui/app_shell.dart';
import 'app/ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting('ko_KR');

  final repo = await AppRepository.create();
  final controller = AppController(repository: repo);
  await controller.init();

  runApp(TimoApp(controller: controller));
}

class TimoApp extends StatefulWidget {
  const TimoApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<TimoApp> createState() => _TimoAppState();
}

class _TimoAppState extends State<TimoApp> {
  @override
  void dispose() {
    widget.controller.disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Timo',
        theme: buildTimoTheme(),
        locale: const Locale('ko', 'KR'),
        supportedLocales: const [Locale('ko', 'KR'), Locale('en', 'US')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AppShell(),
      ),
    );
  }
}
