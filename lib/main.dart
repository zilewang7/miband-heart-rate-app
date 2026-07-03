import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'core/app_controller.dart';
import 'core/heart_rate_hub.dart';
import 'core/log_buffer.dart';
import 'l10n/app_localizations.dart';
import 'services/foreground_service.dart';
import 'services/profile_store.dart';
import 'services/session_store.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterForegroundTask.initCommunicationPort();
  ForegroundServiceManager.init();

  final store = await ProfileStore.load();
  final documentsDir = await getApplicationDocumentsDirectory();
  final sessionStore = SessionStore(Directory('${documentsDir.path}/sessions'));
  final log = LogBuffer();
  final hub = HeartRateHub();
  final controller = AppController(hub, log, store, sessionStore);
  unawaited(controller.init());

  runApp(MiBandHeartRateApp(controller: controller, hub: hub, log: log));
}

class MiBandHeartRateApp extends StatelessWidget {
  final AppController controller;
  final HeartRateHub hub;
  final LogBuffer log;

  const MiBandHeartRateApp({
    super.key,
    required this.controller,
    required this.hub,
    required this.log,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: controller),
        ChangeNotifierProvider.value(value: hub),
        ChangeNotifierProvider.value(value: log),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF20044)),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
