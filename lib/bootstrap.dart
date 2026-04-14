import 'dart:async';

import 'package:feedback_to_vfd/core/services/notification_service.dart';
import 'package:feedback_to_vfd/firebase_options.dart';
import 'package:feedback_to_vfd/injection_container.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  await getDependencies();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.instance.initializeNotifications(isDev: kDebugMode);
  runApp(await builder());
}
