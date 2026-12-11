import 'dart:io';

import 'package:better_betteruntis/app/notifications/background_check_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('platforms', () {
    test('Android and iOS check in the background, others not', () {
      expect(backgroundChecksSupportedOn(TargetPlatform.android), isTrue);
      expect(backgroundChecksSupportedOn(TargetPlatform.iOS), isTrue);
      expect(backgroundChecksSupportedOn(TargetPlatform.macOS), isFalse);
      expect(backgroundChecksSupportedOn(TargetPlatform.linux), isFalse);
      expect(backgroundChecksSupportedOn(TargetPlatform.windows), isFalse);
      expect(
        backgroundChecksSupportedOn(TargetPlatform.android, web: true),
        isFalse,
      );
      expect(
        backgroundChecksSupportedOn(TargetPlatform.iOS, web: true),
        isFalse,
      );
    });

    test('Android keeps its WorkManager name, iOS uses its BGTask id', () {
      expect(backgroundTaskIdFor(TargetPlatform.android), 'bbu-change-check');
      expect(backgroundTaskIdFor(TargetPlatform.iOS), iosBackgroundTaskId);
    });

    test('iOS stops within its ~30 s budget', () {
      expect(
        backgroundCheckTimeoutFor(TargetPlatform.iOS),
        lessThan(const Duration(seconds: 30)),
      );
      expect(
        backgroundCheckTimeoutFor(TargetPlatform.android),
        const Duration(minutes: 8),
      );
    });
  });

  group('iOS project config', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final delegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();

    String arrayAfter(String key) {
      final start = plist.indexOf('<key>$key</key>');
      expect(start, isNot(-1), reason: '$key missing in Info.plist');
      final from = plist.indexOf('<array>', start);
      return plist.substring(from, plist.indexOf('</array>', from));
    }

    test('Info.plist permits the task id and the fetch background mode', () {
      expect(
        arrayAfter('BGTaskSchedulerPermittedIdentifiers'),
        contains('<string>$iosBackgroundTaskId</string>'),
      );
      expect(
        arrayAfter('UIBackgroundModes'),
        contains('<string>fetch</string>'),
      );
    });

    test('AppDelegate registers the same id and the plugin registrant', () {
      expect(delegate, contains('"$iosBackgroundTaskId"'));
      expect(delegate, contains('WorkmanagerPlugin.registerPeriodicTask('));
      expect(delegate, contains('WorkmanagerPlugin.registerLaunchHandlers()'));
      expect(
        delegate,
        contains('WorkmanagerPlugin.setPluginRegistrantCallback'),
      );
      expect(
        delegate,
        contains(
          'earliestBeginInSeconds: NSNumber(value: '
          '${backgroundCheckInterval.inMinutes} * 60)',
        ),
      );
    });
  });
}
