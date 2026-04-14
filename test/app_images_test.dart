import 'dart:io';

import 'package:feedback_to_vfd/resources/resources.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app_images assets test', () {
    expect(File(AppImages.icon).existsSync(), isTrue);
    expect(File(AppImages.splash).existsSync(), isTrue);
  });
}
