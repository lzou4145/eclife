import Flutter
import UIKit
import GoogleMaps
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var apnsChannel: FlutterMethodChannel?
  private var latestDeviceToken: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
   GMSServices.provideAPIKey("AIzaSyCkFIR3zy9ON1AQlHk4F1nlY7yZL_v9ISI")
    UNUserNotificationCenter.current().delegate = self
//   GeneratedPluginRegistrant.register(with: self)
//    return true
     return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ApnsBridge") else {
      print("APNs channel registrar not found.")
      return
    }
    let channel = FlutterMethodChannel(
      name: "eclife/apns",
      binaryMessenger: registrar.messenger()
    )
    apnsChannel = channel

    channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard let self = self else {
        result(FlutterError(code: "deallocated", message: "AppDelegate released", details: nil))
        return
      }
      switch call.method {
      case "initPush":
        self.requestAndRegisterPush(result: result)
      case "getToken":
        result(self.latestDeviceToken)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    if let token = latestDeviceToken {
      channel.invokeMethod("onToken", arguments: ["token": token])
    }
  }

  private func requestAndRegisterPush(result: @escaping FlutterResult) {
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
      DispatchQueue.main.async {
        if let error = error {
          result(["granted": false, "error": error.localizedDescription])
          return
        }
        UIApplication.shared.registerForRemoteNotifications()
        result(["granted": granted])
      }
    }
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
    latestDeviceToken = token
    print("APNs token: \(token)")
    apnsChannel?.invokeMethod("onToken", arguments: ["token": token])
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    print("APNs register failed: \(error.localizedDescription)")
    apnsChannel?.invokeMethod("onRegisterError", arguments: ["error": error.localizedDescription])
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    let payload = normalizeUserInfo(notification.request.content.userInfo)
    print("APNs foreground payload: \(payload)")
    apnsChannel?.invokeMethod("onForegroundMessage", arguments: payload)
    completionHandler([.banner, .badge, .sound])
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let payload = normalizeUserInfo(response.notification.request.content.userInfo)
    print("APNs opened payload: \(payload)")
    apnsChannel?.invokeMethod("onOpenedApp", arguments: payload)
    completionHandler()
  }

  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable : Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    let payload = normalizeUserInfo(userInfo)
    print("APNs background payload: \(payload)")
    apnsChannel?.invokeMethod("onBackgroundMessage", arguments: payload)
    completionHandler(.newData)
  }

  private func normalizeUserInfo(_ userInfo: [AnyHashable: Any]) -> [String: Any] {
    var map: [String: Any] = [:]
    for (key, value) in userInfo {
      map[String(describing: key)] = value
    }
    return map
  }
}
