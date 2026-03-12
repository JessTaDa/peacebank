import Flutter
import UIKit

/// MethodChannel bridge between Flutter and native iOS Screen Time APIs.
/// Stub implementation — activate after Apple approves the
/// com.apple.developer.family-controls entitlement.
class ScreenTimeBridge {
    static let channelName = "com.peacebank/screentime"

    private let channel: FlutterMethodChannel
    private let screenTimeManager = ScreenTimeManager()

    init(messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(name: ScreenTimeBridge.channelName, binaryMessenger: messenger)
        channel.setMethodCallHandler(handle)
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "isAuthorized":
            result(screenTimeManager.isAuthorized)

        case "requestAuthorization":
            screenTimeManager.requestAuthorization { authorized in
                result(authorized)
            }

        case "getBlockedApps":
            result(screenTimeManager.getBlockedAppIdentifiers())

        case "setBlockedApps":
            guard let args = call.arguments as? [String: Any],
                  let appTokens = args["appTokens"] as? [String] else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing appTokens", details: nil))
                return
            }
            screenTimeManager.setBlockedApps(appTokens)
            result(true)

        case "removeAllBlocks":
            screenTimeManager.removeAllBlocks()
            result(true)

        case "getEntitlementStatus":
            // Returns status of the Family Controls entitlement
            result(screenTimeManager.entitlementStatus)

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
