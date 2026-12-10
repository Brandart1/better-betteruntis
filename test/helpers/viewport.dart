import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sets the test window to [physicalSize] (physical pixels) with
/// [devicePixelRatio] and restores the defaults when the test ends.
void setViewport(
  WidgetTester tester,
  Size physicalSize, {
  double devicePixelRatio = 1,
}) {
  tester.view.physicalSize = physicalSize;
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(tester.view.reset);
}
