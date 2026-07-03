import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/core/app_controller.dart';
import 'package:miband_heart_rate/core/heart_rate_hub.dart';
import 'package:miband_heart_rate/core/log_buffer.dart';
import 'package:miband_heart_rate/main.dart';
import 'package:miband_heart_rate/services/profile_store.dart';
import 'package:miband_heart_rate/services/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home page renders with empty state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await ProfileStore.load();
    // Sync IO: real async IO futures never complete inside FakeAsync.
    final sessionDir = Directory.systemTemp.createTempSync('hr_sessions');
    addTearDown(() => sessionDir.deleteSync(recursive: true));
    final hub = HeartRateHub();
    final log = LogBuffer();
    final controller = AppController(hub, log, store, SessionStore(sessionDir));

    await tester.pumpWidget(MiBandHeartRateApp(controller: controller, hub: hub, log: log));

    // The test environment resolves to the English locale.
    expect(find.text('HR Forward'), findsOneWidget);
    expect(find.text('Create from template'), findsOneWidget);
  });
}
