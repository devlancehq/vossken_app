import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.contentMinSize = NSSize(width: 640, height: 480)

    RegisterGeneratedPlugins(registry: flutterViewController)

    FlutterMethodChannel(
      name: "vossken/window",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    ).setMethodCallHandler { [weak self] call, result in
      guard call.method == "setThemeMode" else {
        return result(FlutterMethodNotImplemented)
      }
      // Only this window, so that the app can still follow the system.
      switch call.arguments as? String {
      case "light": self?.appearance = NSAppearance(named: .aqua)
      case "dark": self?.appearance = NSAppearance(named: .darkAqua)
      default: self?.appearance = nil
      }
      result(nil)
    }

    super.awakeFromNib()
  }
}
