import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Live Activities / Dynamic Island bridge
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "timo/live_activity",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "start":
          guard let args = call.arguments as? [String: Any],
                let goalId = args["goalId"] as? String,
                let goalName = args["goalName"] as? String,
                let startedAtIso = args["startedAt"] as? String
          else {
            result(FlutterError(code: "bad_args", message: "Invalid args", details: nil))
            return
          }
          LiveActivityManager.shared.start(goalId: goalId, goalName: goalName, startedAtIso: startedAtIso)
          result(nil)
        case "update":
          guard let args = call.arguments as? [String: Any],
                let goalName = args["goalName"] as? String
          else {
            result(FlutterError(code: "bad_args", message: "Invalid args", details: nil))
            return
          }
          LiveActivityManager.shared.update(goalName: goalName)
          result(nil)
        case "stop":
          LiveActivityManager.shared.stop()
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
