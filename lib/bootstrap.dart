import 'dart:async';
import 'package:feedback_to_vfd/injection_container.dart';
import 'package:flutter/widgets.dart';

Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  await getDependencies();
  runApp(await builder());
}
