import Flutter
import UIKit
import UserNotifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Background check for changes (lib/app/notifications/background_check_io.dart,
  /// `iosBackgroundTaskId`). Also listed in Info.plist under
  /// BGTaskSchedulerPermittedIdentifiers.
  static let backgroundCheckTaskId = "io.github.brandart1.betterBetteruntis.change-check"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Change notifications (flutter_local_notifications): shown while the
    // app is open, and taps reach the app.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate

    // Background check (workmanager): the headless engine that runs the Dart
    // callback needs the plugins too (secure storage, sqlite, notifications).
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // BGTaskScheduler only delivers a task if its launch handler is
    // registered before didFinishLaunching returns. With the UIScene
    // lifecycle, plugins are registered later (scene connection), so this
    // can't be left to the plugin. 15 min = earliest start of the next run
    // after each run (iOS decides the actual time).
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: AppDelegate.backgroundCheckTaskId,
      earliestBeginInSeconds: NSNumber(value: 15 * 60)
    )
    WorkmanagerPlugin.registerLaunchHandlers()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
