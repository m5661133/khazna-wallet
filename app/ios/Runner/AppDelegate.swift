import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  // ستار خصوصية — يغطّي المحتوى في مبدّل التطبيقات وعند الخلفية،
  // فلا تتسرّب المفاتيح في لقطة النظام. (iOS لا يوفّر منع لقطة كامل،
  // لكن هذا يسدّ أهم منفذ تسرّب: صورة مبدّل التطبيقات.)
  private var privacyCover: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  override func applicationWillResignActive(_ application: UIApplication) {
    super.applicationWillResignActive(application)
    guard privacyCover == nil, let win = window else { return }
    let cover = UIView(frame: win.bounds)
    cover.backgroundColor = UIColor(red: 0.929, green: 0.906, blue: 0.859, alpha: 1) // كريمي حِرز
    let label = UILabel(frame: cover.bounds)
    label.text = "حِرز"
    label.textAlignment = .center
    label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
    label.textColor = UIColor(red: 0.65, green: 0.5, blue: 0.12, alpha: 1) // ذهبي داكن
    cover.addSubview(label)
    win.addSubview(cover)
    privacyCover = cover
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)
    privacyCover?.removeFromSuperview()
    privacyCover = nil
  }
}
